import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';
import 'package:kharcha/features/sync/data/sync_engine.dart';

import '../../support/fake_sync_gateway.dart';
import '../../support/sync_device.dart';
import '../../support/sync_rows.dart';

RecurringRule rule(String id, {List<MonthKey> skipped = const []}) =>
    RecurringRule(
      id: id,
      householdId: 'h',
      template: RecurringTemplate(
        kind: Kind.expense,
        amount: Paise.fromRupees(1199),
        payer: Payer.b,
        categoryId: 'cat',
        paymentMode: 'Auto-debit',
      ),
      dayOfMonth: 10,
      startsOn: DateTime.utc(2026, 12),
      skippedMonths: skipped,
    );

void main() {
  late FakeSyncGateway server;
  late SyncDevice a;
  late SyncDevice b;
  final t0 = DateTime.utc(2026, 12, 12, 9);
  DateTime later(int minutes) => t0.add(Duration(minutes: minutes));

  setUp(() async {
    server = FakeSyncGateway();
    a = SyncDevice(server);
    b = SyncDevice(server);
    await a.init();
    await b.init();
  });
  tearDown(() async {
    await a.close();
    await b.close();
  });

  /// Both phones sync twice in turn, so each sees the other's last push.
  Future<void> settle() async {
    for (var i = 0; i < 2; i++) {
      for (final d in [a, b]) {
        expect(await d.engine.sync(), SyncOutcome.ok);
      }
    }
  }

  Future<void> expectEqual() async {
    final da = await a.dump();
    expect(await b.dump(), da);
    for (final t in da.keys) {
      expect(
        [for (final r in da[t]!) r['id']],
        unorderedEquals(server.server[t]!.keys),
        reason: t,
      );
    }
    expect(await a.outbox(), isEmpty);
    expect(await b.outbox(), isEmpty);
  }

  Future<EntryRow> entry(SyncDevice d, String id) =>
      (d.db.select(d.db.entries)..where((e) => e.id.equals(id))).getSingle();

  Future<void> put(SyncDevice d, DateTime at, String id, {int amount = 1000}) =>
      d.at(
        at,
        () => d.writer.upsert(d.db.entries, entryRow(id, amount: amount), id),
      );

  test(
    'interleaved offline edits on both phones converge row for row',
    () async {
      // Both start from e1, e2 on A.
      await put(a, t0, 'e1');
      await put(a, t0, 'e2');
      await settle();

      // Offline from here, interleaved by wall time.
      await put(a, later(1), 'e3', amount: 300); // new on A
      await put(b, later(2), 'e4', amount: 400); // new on B
      await put(a, later(3), 'e1', amount: 111); // A edits e1 ...
      await put(b, later(4), 'e1', amount: 222); // ... B edits it later
      await put(b, later(5), 'e2', amount: 555); // B edits e2 ...
      await a.at(
        later(6),
        () => a.writer.softDelete(a.db.entries, 'e2'),
      ); // ... A deletes later
      await put(a, later(7), 'e5');
      await a.at(later(8), () => a.writer.softDelete(a.db.entries, 'e5'));

      await settle();

      await expectEqual();
      expect(
        (await entry(a, 'e1')).amountPaise,
        222,
        reason: 'later edit wins',
      );
      expect(
        (await entry(b, 'e2')).deletedAt,
        isNotNull,
        reason: 'later delete wins',
      );
      expect((await entry(b, 'e5')).deletedAt, isNotNull);
      expect((await entry(a, 'e4')).amountPaise, 400);
      expect((await entry(b, 'e3')).amountPaise, 300);
    },
  );

  test('a second push of the same data applies nothing new', () async {
    await put(a, t0, 'e1');
    await put(a, t0, 'e2');
    await a.engine.sync();
    final stamps = {
      for (final r in server.server['entries']!.values)
        r['id']: r['server_updated_at'],
    };
    // The safety net of spec 6.6: enqueue everything again, push again.
    await a.db.batch(
      (batch) => batch.insertAll(a.db.outbox, [
        for (final id in ['e1', 'e2'])
          OutboxCompanion.insert(
            targetTable: 'entries',
            rowId: id,
            queuedAt: t0,
          ),
      ]),
    );

    await a.engine.sync();

    expect({
      for (final r in server.server['entries']!.values)
        r['id']: r['server_updated_at'],
    }, stamps);
    expect(server.server['entries'], hasLength(2));
  });

  group('recurring', () {
    final today = DateTime(2026, 12, 12);

    test('generated on both phones, one row per month', () async {
      await a.at(t0, () => a.rules.upsert(rule('r1')));
      await settle();

      expect(await a.at(later(1), () => a.generator(today)()), 1);
      expect(await b.at(later(2), () => b.generator(today)()), 1);
      await settle();

      await expectEqual();
      expect(await a.db.select(a.db.entries).get(), hasLength(1));
      final rows = await a.dump();
      expect(rows['entries']!.single['source'], 'recurring');
      expect(rows['recurring_rules']!.single['id'], 'r1');
    });

    test(
      'generated again after the other phone edited it: the edit stays',
      () async {
        await a.at(t0, () => a.rules.upsert(rule('r1')));
        await settle();
        await a.at(later(1), () => a.generator(today)());
        await settle();
        final id = (await a.db.select(a.db.entries).getSingle()).id;
        await put(a, later(2), id, amount: 4242); // A edits the occurrence
        await a.engine.sync();

        // B never pulled the entry, so it generates its own copy.
        await b.db.delete(b.db.entries).go();
        await b.db.delete(b.db.outbox).go();
        await b.db.delete(b.db.syncState).go();
        await b.at(later(3), () => b.generator(today)());
        await settle();

        await expectEqual();
        expect((await entry(b, id)).amountPaise, 4242);
      },
    );

    test(
      'a deleted occurrence is not resurrected by a late generator',
      () async {
        await a.at(t0, () => a.rules.upsert(rule('r1')));
        await settle(); // both hold the rule, neither the entry

        await a.at(later(1), () => a.generator(today)());
        await a.engine.sync();
        final id = (await a.db.select(a.db.entries).getSingle()).id;
        await a.at(later(2), () => a.entries.softDelete(id));
        await a.engine.sync(); // server holds the tombstone

        // B has not pulled: it generates the same id, later by the wall clock.
        expect(await b.at(later(30), () => b.generator(today)()), 1);
        await settle();

        await expectEqual();
        expect((await entry(a, id)).deletedAt, isNotNull);
        expect((await entry(b, id)).deletedAt, isNotNull);
        expect(server.server['entries']![id]!['deleted_at'], isNotNull);
      },
    );

    test(
      'pull before generate: the tombstone is found, nothing is created',
      () async {
        await a.at(t0, () => a.rules.upsert(rule('r1')));
        await settle();
        await a.at(later(1), () => a.generator(today)());
        await a.engine.sync();
        final id = (await a.db.select(a.db.entries).getSingle()).id;
        await a.at(later(2), () => a.entries.softDelete(id));
        await a.engine.sync();

        await b.engine.sync();
        expect(await b.at(later(30), () => b.generator(today)()), 0);
        await settle();

        await expectEqual();
      },
    );

    test(
      'skips made on both phones offline are unioned and stay stable',
      () async {
        await a.at(t0, () => a.rules.upsert(rule('r1')));
        await settle();

        await a.at(
          later(1),
          () =>
              a.rules.upsert(rule('r1', skipped: [MonthKey.parse('2026-12')])),
        );
        await b.at(
          later(2),
          () =>
              b.rules.upsert(rule('r1', skipped: [MonthKey.parse('2027-01')])),
        );
        await settle();
        await settle();

        await expectEqual();
        final r = (await a.dump())['recurring_rules']!.single;
        expect(r['skipped_months'], ['2026-12-01', '2027-01-01']);
      },
    );
  });
}
