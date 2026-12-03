import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/features/sync/data/sync_engine.dart';
import 'package:kharcha/features/sync/domain/sync_gateway.dart';

import '../../support/fake_sync_gateway.dart';
import '../../support/sync_device.dart';
import '../../support/sync_rows.dart';

void main() {
  late FakeSyncGateway gateway;
  late SyncDevice phone;
  final t0 = DateTime.utc(2026, 12, 3, 10);

  setUp(() async {
    gateway = FakeSyncGateway();
    phone = SyncDevice(gateway);
    await phone.init();
  });
  tearDown(() => phone.close());

  Future<EntryRow?> entry(String id) => (phone.db.select(
    phone.db.entries,
  )..where((e) => e.id.equals(id))).getSingleOrNull();

  Future<DateTime?> cursor(String table) async =>
      (await (phone.db.select(
            phone.db.syncState,
          )..where((s) => s.targetTable.equals(table))).getSingleOrNull())
          ?.lastPulledServerTime;

  Future<void> local(String id, {int amount = 1000, DateTime? at}) => phone.at(
    at ?? t0,
    () =>
        phone.writer.upsert(phone.db.entries, entryRow(id, amount: amount), id),
  );

  test(
    'tables are pulled in order; pulled rows never enter the outbox',
    () async {
      gateway.seed(
        'entries',
        remoteEntry('e1', modified: '2026-12-03T10:00:00Z'),
      );

      expect(await phone.engine.pull(), SyncOutcome.ok);

      expect(gateway.pulls.map((p) => p.$1), [
        'categories',
        'recurring_rules',
        'entries',
      ]);
      expect((await entry('e1'))!.amountPaise, 1000);
      expect(await phone.outbox(), isEmpty);
    },
  );

  group('last write wins on client_modified_at as an instant', () {
    test('remote newer overwrites, however the zone is written', () async {
      await local('e1');
      gateway.seed(
        'entries',
        // 10:00:00.000001 UTC written with a +05:30 offset.
        remoteEntry(
          'e1',
          modified: '2026-12-03T15:30:00.000001+05:30',
          amount: 2000,
        ),
      );
      await phone.db.delete(phone.db.outbox).go();

      await phone.engine.pull();

      expect((await entry('e1'))!.amountPaise, 2000);
    });

    test('remote older keeps the local row', () async {
      await local('e1');
      await phone.db.delete(phone.db.outbox).go();
      gateway.seed(
        'entries',
        remoteEntry(
          'e1',
          modified: '2026-12-03T09:59:59.999999+00:00',
          amount: 2000,
        ),
      );

      await phone.engine.pull();

      expect((await entry('e1'))!.amountPaise, 1000);
    });

    test('equal instants: the remote row wins, and Z equals +00:00', () async {
      await local('e1');
      await phone.db.delete(phone.db.outbox).go();
      gateway.seed(
        'entries',
        remoteEntry(
          'e1',
          modified: '2026-12-03T10:00:00.000+00:00',
          amount: 2000,
        ),
      );

      await phone.engine.pull();

      expect((await entry('e1'))!.amountPaise, 2000);
    });

    test('a remote delete is an edit like any other', () async {
      await local('e1');
      await phone.db.delete(phone.db.outbox).go();
      gateway.seed(
        'entries',
        remoteEntry(
          'e1',
          modified: '2026-12-03T11:00:00+00:00',
          deletedAt: '2026-12-03T11:00:00+00:00',
        ),
      );

      await phone.engine.pull();

      expect((await entry('e1'))!.deletedAt, DateTime.utc(2026, 12, 3, 11));
    });
  });

  test('a pending local edit strictly newer than the remote is kept', () async {
    await local('e1');
    gateway.seed(
      'entries',
      remoteEntry('e1', modified: '2026-12-03T09:00:00Z', amount: 9000),
    );

    await phone.engine.pull();

    expect((await entry('e1'))!.amountPaise, 1000);
    expect(await phone.outbox(), hasLength(1));
  });

  test(
    'a remote row at or after a pending edit wins, outbox dropped',
    () async {
      await local('e1');
      gateway.seed(
        'entries',
        remoteEntry('e1', modified: '2026-12-03T12:00:00Z', amount: 9000),
      );

      await phone.engine.pull();

      expect((await entry('e1'))!.amountPaise, 9000);
      expect(await phone.outbox(), isEmpty);
    },
  );

  test('a skipped remote row cannot diverge: push loses, pull heals', () async {
    await local('e1');
    gateway.seed(
      'entries',
      remoteEntry('e1', modified: '2026-12-03T09:00:00Z', amount: 5000),
    );
    await phone.engine.pull();
    final before = await cursor('entries');
    expect(before, isNotNull);
    // Another phone edits it later than ours, before our push.
    gateway.seed(
      'entries',
      remoteEntry('e1', modified: '2026-12-03T11:00:00Z', amount: 9000),
    );

    await phone.engine.push();
    expect(gateway.server['entries']!['e1']!['amount_paise'], 9000);
    gateway.pulls.clear();
    await phone.engine.pull();

    expect((await entry('e1'))!.amountPaise, 9000);
    expect(await phone.outbox(), isEmpty);
    expect(
      gateway.pulls.firstWhere((p) => p.$1 == 'entries').$2,
      before!.subtract(kPullOverlap),
      reason: 'the cursor must not fall back to the epoch',
    );
  });

  test('a row the mapper cannot read is a rejection, not a crash', () async {
    gateway.seed(
      'entries',
      remoteEntry('e1', modified: '2026-12-03T10:00:00Z')..remove('kind'),
    );

    expect(await phone.engine.pull(), SyncOutcome.rejected);
    expect(await entry('e1'), isNull);
    expect(await cursor('entries'), isNull);
  });

  test('sync pulls after a rejected push and reports the rejection', () async {
    await local('e2');
    gateway.failures.add(const SyncRejectedException('bad_rows'));
    gateway.seed(
      'entries',
      remoteEntry('e1', modified: '2026-12-03T10:00:00Z'),
    );

    expect(await phone.engine.sync(), SyncOutcome.rejected);

    expect(await entry('e1'), isNotNull);
    expect(await phone.outbox(), hasLength(1));
  });

  test('sync does not pull after a network error', () async {
    await local('e2');
    gateway.failures.add(const SyncNetworkException('down'));

    expect(await phone.engine.sync(), SyncOutcome.network);
    expect(gateway.pulls, isEmpty);
  });

  test('once the stale edit is pushed and dropped, the pull applies', () async {
    await local('e1');
    gateway.seed(
      'entries',
      remoteEntry('e1', modified: '2026-12-03T12:00:00Z', amount: 9000),
    );

    await phone.engine.sync();

    expect(gateway.server['entries']!['e1']!['amount_paise'], 9000);
    expect((await entry('e1'))!.amountPaise, 9000);
  });

  test('rows of another household are ignored', () async {
    gateway.seed(
      'entries',
      remoteEntry('x', modified: '2026-12-03T10:00:00Z', household: 'other'),
    );
    await phone.engine.pull();
    expect(await entry('x'), isNull);
  });

  test(
    'rows of another household are ignored even if the server leaks them',
    () async {
      gateway
        ..leakHouseholds = true
        ..seed(
          'entries',
          remoteEntry(
            'x',
            modified: '2026-12-03T10:00:00Z',
            household: 'other',
          ),
        );
      await phone.engine.pull();
      expect(await entry('x'), isNull);
    },
  );

  group('cursor', () {
    test('moves to the largest server_updated_at and never back', () async {
      gateway
        ..seed('entries', remoteEntry('e1', modified: '2026-12-03T10:00:00Z'))
        ..seed('entries', remoteEntry('e2', modified: '2026-12-03T10:00:00Z'));
      await phone.engine.pull();
      final first = (await cursor('entries'))!;
      expect(first, DateTime.utc(2030, 1, 1, 0, 0, 2));

      await phone.engine.pull();
      expect(await cursor('entries'), first);
    });

    test('the next pull starts 10 s before it', () async {
      gateway.seed(
        'entries',
        remoteEntry('e1', modified: '2026-12-03T10:00:00Z'),
      );
      await phone.engine.pull();
      gateway.pulls.clear();

      await phone.engine.pull();

      final entries = gateway.pulls.singleWhere((p) => p.$1 == 'entries');
      expect(
        entries.$2,
        DateTime.utc(2030)
            .add(const Duration(seconds: 1))
            .subtract(const Duration(seconds: 10)),
      );
      expect(entries.$3, isNull);
    });

    test(
      'a row that committed late inside the overlap is still found',
      () async {
        gateway.seed(
          'entries',
          remoteEntry('e1', modified: '2026-12-03T10:00:00Z'),
        );
        await phone.engine.pull(); // cursor = server time 2030-01-01 00:00:01
        gateway
          ..frozenServerTime = DateTime.utc(2029, 12, 31, 23, 59, 56)
          ..seed(
            'entries',
            remoteEntry('late', modified: '2026-12-03T10:00:00Z'),
          );

        await phone.engine.pull();

        expect(await entry('late'), isNotNull);
      },
    );

    test('re-applying what was already applied changes nothing', () async {
      gateway.seed(
        'entries',
        remoteEntry('e1', modified: '2026-12-03T10:00:00Z', amount: 5),
      );
      await phone.engine.pull();
      final before = await phone.dump();

      await phone.engine.pull();
      await phone.engine.pull();

      expect(await phone.dump(), before);
      expect(await phone.outbox(), isEmpty);
    });

    test('a failed pull leaves the cursor where it was', () async {
      gateway.seed(
        'entries',
        remoteEntry('e1', modified: '2026-12-03T10:00:00Z'),
      );
      gateway.failures.addAll([const SyncNetworkException('x')]);
      expect(await phone.engine.pull(), SyncOutcome.network);
      expect(await cursor('categories'), isNull);

      gateway.failures.add(const SyncAuthException('forbidden'));
      expect(await phone.engine.pull(), SyncOutcome.authExpired);
    });
  });

  group('paging', () {
    void seedMany(int n) {
      for (var i = 0; i < n; i++) {
        gateway.seed(
          'entries',
          remoteEntry(
            'e${i.toString().padLeft(4, '0')}',
            modified: '2026-12-03T10:00:00Z',
          ),
        );
      }
    }

    test('distinct timestamps: pages of 500 until a short page', () async {
      seedMany(1203);

      await phone.engine.pull();

      final pages = gateway.pulls.where((p) => p.$1 == 'entries').toList();
      expect(pages, hasLength(3));
      expect(pages.every((p) => p.$4 == 500), isTrue);
      expect(await phone.db.select(phone.db.entries).get(), hasLength(1203));
    });

    test('one shared timestamp: pages by id inside it', () async {
      gateway.frozenServerTime = DateTime.utc(2030, 5);
      seedMany(1203);

      await phone.engine.pull();

      final pages = gateway.pulls.where((p) => p.$1 == 'entries').toList();
      expect(pages.map((p) => p.$3), [null, 'e0499', 'e0999']);
      expect(await phone.db.select(phone.db.entries).get(), hasLength(1203));
    });

    test(
      'a full last page costs one more empty request, nothing else',
      () async {
        gateway.frozenServerTime = DateTime.utc(2030, 5);
        seedMany(500);
        await phone.engine.pull();
        expect(await phone.db.select(phone.db.entries).get(), hasLength(500));
      },
    );
  });

  group('rules', () {
    Future<RecurringRuleRow> rule(String id) => (phone.db.select(
      phone.db.recurringRules,
    )..where((r) => r.id.equals(id))).getSingle();

    // This phone skipped December and pushed it; then the other phone's rule,
    // which never saw that skip, arrives with a newer stamp.
    Future<void> pushedDecember() async {
      await phone.at(
        t0,
        () => phone.writer.upsert(
          phone.db.recurringRules,
          ruleRow('r1', skipped: '["2026-12-01"]'),
          'r1',
        ),
      );
      await phone.engine.push();
    }

    test('pulled rules keep their ids', () async {
      gateway.seed(
        'recurring_rules',
        remoteRule('r1', modified: '2026-12-03T10:00:00Z'),
      );
      await phone.engine.pull();
      expect((await rule('r1')).id, 'r1');
    });

    test('skips made on two phones are unioned, then pushed back', () async {
      await pushedDecember();
      gateway.seed(
        'recurring_rules',
        remoteRule(
          'r1',
          modified: '2026-12-03T11:00:00Z',
          skipped: ['2027-01-01'],
        ),
      );

      await phone.engine.pull();

      final merged = await rule('r1');
      expect(merged.skippedMonths, '["2026-12-01","2027-01-01"]');
      expect(
        merged.clientModifiedAt.isAfter(DateTime.utc(2026, 12, 3, 11)),
        isTrue,
        reason: 'the merge must outrank the remote row it merged into',
      );
      expect((await phone.outbox()).map((o) => o.rowId), ['r1']);

      await phone.engine.push();

      expect(gateway.server['recurring_rules']!['r1']!['skipped_months'], [
        '2026-12-01',
        '2027-01-01',
      ]);
    });

    test(
      'nothing is written when the remote already holds every skip',
      () async {
        await pushedDecember();
        gateway.seed(
          'recurring_rules',
          remoteRule(
            'r1',
            modified: '2026-12-03T11:00:00Z',
            skipped: ['2026-12-01', '2027-01-01'],
          ),
        );

        await phone.engine.pull();

        expect((await rule('r1')).skippedMonths, '["2026-12-01","2027-01-01"]');
        expect(await phone.outbox(), isEmpty);
      },
    );
  });
}
