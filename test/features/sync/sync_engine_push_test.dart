import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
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

  Future<void> put(String id, {int amount = 1000, DateTime? at}) => phone.at(
    at ?? t0,
    () =>
        phone.writer.upsert(phone.db.entries, entryRow(id, amount: amount), id),
  );

  test(
    'tables go out categories, rules, entries; the outbox empties',
    () async {
      await put('e1');
      await phone.at(
        t0,
        () => phone.writer.upsert(phone.db.recurringRules, ruleRow('r1'), 'r1'),
      );
      await phone.at(
        t0,
        () => phone.writer.upsert(phone.db.categories, categoryRow('c1'), 'c1'),
      );

      expect(await phone.engine.push(), SyncOutcome.ok);

      expect(gateway.pushes, [
        ('categories', 1),
        ('recurring_rules', 1),
        ('entries', 1),
      ]);
      expect(await phone.outbox(), isEmpty);
      expect(gateway.server['entries']!['e1']!['amount_paise'], 1000);
    },
  );

  test('a row edited five times is sent once, in its latest state', () async {
    for (var i = 1; i <= 5; i++) {
      await put(
        'e1',
        amount: i * 100,
        at: t0.add(Duration(minutes: i)),
      );
    }
    expect(await phone.outbox(), hasLength(5));

    await phone.engine.push();

    expect(gateway.pushes, [('entries', 1)]);
    expect(gateway.server['entries']!['e1']!['amount_paise'], 500);
    expect(await phone.outbox(), isEmpty);
  });

  test('batches hold at most 200 rows', () async {
    await phone.db.transaction(() async {
      for (var i = 0; i < 450; i++) {
        await phone.writer.upsert(
          phone.db.entries,
          entryRow('e${i.toString().padLeft(3, '0')}'),
          'e${i.toString().padLeft(3, '0')}',
        );
      }
    });

    await phone.engine.push();

    expect(gateway.pushes, [
      ('entries', 200),
      ('entries', 200),
      ('entries', 50),
    ]);
    expect(gateway.server['entries'], hasLength(450));
    expect(await phone.outbox(), isEmpty);
  });

  test(
    'writes queued during a push survive it and go out on the next',
    () async {
      await put('e1');
      gateway.onPush = (table, rows) async {
        // The request has left with e1 at 1000. Now edit e1 and add e2.
        gateway.onPush = null;
        await put('e1', amount: 7000, at: t0.add(const Duration(minutes: 1)));
        await put('e2', at: t0.add(const Duration(minutes: 1)));
      };

      await phone.engine.push();

      expect(gateway.server['entries']!['e1']!['amount_paise'], 1000);
      final left = await phone.outbox();
      expect(left.map((o) => o.rowId).toSet(), {'e1', 'e2'});

      await phone.engine.push();

      expect(gateway.server['entries']!['e1']!['amount_paise'], 7000);
      expect(gateway.server['entries']!.keys, containsAll(['e1', 'e2']));
      expect(await phone.outbox(), isEmpty);
    },
  );

  test(
    'a network error keeps the outbox, counts the attempt, stops there',
    () async {
      await put('e1');
      await phone.at(
        t0,
        () => phone.writer.upsert(phone.db.categories, categoryRow('c1'), 'c1'),
      );
      gateway.failures.add(const SyncNetworkException('offline'));

      expect(await phone.engine.push(), SyncOutcome.network);

      expect(
        gateway.pushes,
        isEmpty,
        reason: 'entries must not outrun categories',
      );
      expect((await phone.outbox()).map((o) => o.attempts), [1, 1]);

      gateway.failures.add(const SyncNetworkException('offline'));
      await phone.engine.push();
      expect((await phone.outbox()).map((o) => o.attempts), [2, 2]);

      expect(await phone.engine.push(), SyncOutcome.ok);
      expect(await phone.outbox(), isEmpty);
    },
  );

  test('backoff doubles from 2 s and caps at 5 min', () {
    expect(
      [for (var n = 1; n <= 10; n++) syncBackoff(n).inSeconds],
      [2, 4, 8, 16, 32, 64, 128, 256, 300, 300],
    );
    expect(syncBackoff(1000).inSeconds, 300);
  });

  test('pushUntilSettled waits the schedule, then succeeds', () async {
    await put('e1');
    gateway.failures.addAll(List.filled(3, const SyncNetworkException('x')));

    expect(await phone.engine.pushUntilSettled(), SyncOutcome.ok);

    expect(phone.sleeps.map((d) => d.inSeconds), [2, 4, 8]);
    expect(await phone.outbox(), isEmpty);
  });

  test('an auth error stops the loop and keeps the outbox', () async {
    await put('e1');
    gateway.failures.addAll([
      const SyncNetworkException('x'),
      const SyncAuthException('forbidden'),
      const SyncNetworkException('never reached'),
    ]);

    expect(await phone.engine.pushUntilSettled(), SyncOutcome.authExpired);

    expect(phone.sleeps.map((d) => d.inSeconds), [2]);
    expect(
      gateway.failures,
      hasLength(1),
      reason: 'no call after the auth error',
    );
    expect(await phone.outbox(), hasLength(1));
  });

  test('rows of another household are dropped unsent', () async {
    await phone.at(
      t0,
      () => phone.writer.upsert(
        phone.db.entries,
        entryRow('old', household: 'other'),
        'old',
      ),
    );
    await put('e1');

    await phone.engine.push();

    expect(gateway.server['entries']!.keys, ['e1']);
    expect(await phone.outbox(), isEmpty);
  });

  test('rows follow the push_changes contract', () async {
    await phone.at(
      t0,
      () => phone.writer.upsert(
        phone.db.recurringRules,
        ruleRow('r1', skipped: '["2026-12-01","2027-01-01"]'),
        'r1',
      ),
    );
    await put('e1');

    await phone.engine.push();

    final rule = gateway.server['recurring_rules']!['r1']!;
    expect(rule['template'], isA<Map<String, Object?>>());
    expect((rule['template']! as Map)['amount_paise'], 119900);
    expect(rule['skipped_months'], ['2026-12-01', '2027-01-01']);
    // The fake refuses a row with server_updated_at or uneven columns, so
    // reaching the server proves the shape; check the nulls are explicit.
    expect(gateway.server['entries']!['e1']!.containsKey('note'), isTrue);
    expect(gateway.server['entries']!['e1']!['note'], isNull);
  });

  test('a stamp a few hours ahead is sent unchanged', () async {
    phone.wallNow = t0;
    final ahead = t0.add(const Duration(hours: 5));
    await put('e1', at: ahead);

    expect(await phone.engine.push(), SyncOutcome.ok);

    expect(
      DateTime.parse(
        gateway.server['entries']!['e1']!['client_modified_at']! as String,
      ),
      ahead,
    );
  });

  test(
    'a stamp beyond 23 h ahead is clamped to 23 h, wire and local',
    () async {
      phone.wallNow = t0;
      await put('e1', at: t0.add(const Duration(days: 3)));

      expect(await phone.engine.push(), SyncOutcome.ok);

      final limit = t0.add(kMaxStampAhead);
      expect(
        DateTime.parse(
          gateway.server['entries']!['e1']!['client_modified_at']! as String,
        ),
        limit,
      );
      final row = await phone.db.select(phone.db.entries).getSingle();
      expect(row.clientModifiedAt.toUtc(), limit);
    },
  );

  test(
    'partner clock ahead: pull, local edit still reaches the server',
    () async {
      phone.wallNow = t0;
      final theirs = t0.add(const Duration(hours: 2));
      gateway.seed(
        'entries',
        remoteEntry('e1', modified: theirs.toIso8601String(), amount: 5000),
      );
      await phone.engine.pull();

      await put('e1', amount: 7000);
      expect(await phone.engine.push(), SyncOutcome.ok);

      final sent = gateway.server['entries']!['e1']!;
      expect(sent['amount_paise'], 7000);
      expect(
        DateTime.parse(sent['client_modified_at']! as String).isAfter(theirs),
        isTrue,
      );
    },
  );

  test('pushChanges reports applied and skipped', () async {
    await put('e1');
    await phone.engine.push();
    final dup = [
      {...gateway.server['entries']!['e1']!}..remove('server_updated_at'),
    ];
    final r = await gateway.pushChanges('entries', dup);
    expect((r.applied, r.skipped), (0, 1));
  });

  test('a stamp in the past is sent as it is', () async {
    phone.wallNow = t0.add(const Duration(days: 1));
    await put('e1');
    await phone.engine.push();
    expect(
      gateway.server['entries']!['e1']!['client_modified_at'],
      '2026-12-03T10:00:00.000Z',
    );
  });

  test('a rejected batch is not retried and later tables wait', () async {
    await put('e1');
    await phone.at(
      t0,
      () => phone.writer.upsert(phone.db.categories, categoryRow('c1'), 'c1'),
    );
    gateway.failures.add(const SyncRejectedException('bad_rows'));

    expect(await phone.engine.pushUntilSettled(), SyncOutcome.rejected);

    expect(phone.sleeps, isEmpty);
    expect(gateway.pushes, isEmpty, reason: 'entries must wait for categories');
    expect((await phone.outbox()).map((o) => o.attempts), [0, 0]);
  });

  test('with no profile nothing is sent', () async {
    final bare = SyncDevice(gateway);
    addTearDown(bare.close);
    await withClock(
      Clock.fixed(t0),
      () => bare.writer.upsert(bare.db.entries, entryRow('e1'), 'e1'),
    );
    expect(await bare.engine.push(), SyncOutcome.ok);
    expect(gateway.pushes, isEmpty);
  });
}
