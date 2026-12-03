import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/database/synced_writer.dart';

EntriesCompanion entry(
  String id, {
  int amount = 1000,
  String kind = 'expense',
}) => EntriesCompanion.insert(
  id: id,
  householdId: 'h',
  kind: kind,
  amountPaise: amount,
  occurredOn: '2026-12-03',
  payer: 'A',
);

void main() {
  late AppDatabase db;
  late SyncedWriter writer;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    writer = SyncedWriter(db);
  });
  tearDown(() => db.close());

  test('upsert writes row, stamps time and queues outbox', () async {
    final at = DateTime.utc(2026, 12, 3, 10);
    await withClock(
      Clock.fixed(at),
      () => writer.upsert(db.entries, entry('e1'), 'e1'),
    );

    final row = await db.select(db.entries).getSingle();
    expect(row.clientModifiedAt.toUtc(), at);
    final out = await db.select(db.outbox).getSingle();
    expect((out.targetTable, out.rowId, out.attempts), ('entries', 'e1', 0));
  });

  test('upsert on an existing id updates it and queues again', () async {
    await writer.upsert(db.entries, entry('e1'), 'e1');
    await writer.upsert(db.entries, entry('e1', amount: 2500), 'e1');
    final row = await db.select(db.entries).getSingle();
    expect(row.amountPaise, 2500);
    expect(await db.select(db.outbox).get(), hasLength(2));
  });

  test(
    'softDelete sets deleted_at and queues; missing id does nothing',
    () async {
      await writer.upsert(db.entries, entry('e1'), 'e1');
      await writer.softDelete(db.entries, 'e1');
      await writer.softDelete(db.entries, 'nope');
      final row = await db.select(db.entries).getSingle();
      expect(row.deletedAt, isNotNull);
      expect(await db.select(db.outbox).get(), hasLength(2));
    },
  );

  test(
    'failure after the row write leaves no row and no outbox entry',
    () async {
      await db.customStatement(
        'CREATE TRIGGER boom BEFORE INSERT ON outbox '
        "BEGIN SELECT RAISE(ABORT, 'forced'); END",
      );
      await expectLater(
        writer.upsert(db.entries, entry('e1'), 'e1'),
        throwsA(isA<SqliteException>()),
      );
      expect(await db.select(db.entries).get(), isEmpty);
      expect(await db.select(db.outbox).get(), isEmpty);
    },
  );

  test(
    'stamp moves forward even when the clock stands still or steps back',
    () async {
      final at = DateTime.utc(2026, 12, 3, 10);
      Future<DateTime> stampAt(DateTime t) async {
        await withClock(
          Clock.fixed(t),
          () => writer.upsert(db.entries, entry('e1'), 'e1'),
        );
        return (await db.select(db.entries).getSingle()).clientModifiedAt;
      }

      final first = await stampAt(at);
      final same = await stampAt(at);
      final back = await stampAt(at.subtract(const Duration(hours: 1)));
      expect(first.toUtc(), at);
      expect(same.toUtc(), at.add(const Duration(microseconds: 1)));
      expect(back.toUtc(), at.add(const Duration(microseconds: 2)));
      final later = await stampAt(at.add(const Duration(hours: 1)));
      expect(later.toUtc(), at.add(const Duration(hours: 1)));
    },
  );

  test('softDelete stamps after the last edit too', () async {
    final at = DateTime.utc(2026, 12, 3, 10);
    await withClock(
      Clock.fixed(at),
      () => writer.upsert(db.entries, entry('e1'), 'e1'),
    );
    await withClock(Clock.fixed(at), () => writer.softDelete(db.entries, 'e1'));
    final row = await db.select(db.entries).getSingle();
    expect(
      row.clientModifiedAt.toUtc(),
      at.add(const Duration(microseconds: 1)),
    );
    expect(row.deletedAt!.toUtc(), row.clientModifiedAt.toUtc());
  });

  test('second softDelete of the same row queues nothing', () async {
    await writer.upsert(db.entries, entry('e1'), 'e1');
    await writer.softDelete(db.entries, 'e1');
    final deletedAt = (await db.select(db.entries).getSingle()).deletedAt;
    await writer.softDelete(db.entries, 'e1');
    final row = await db.select(db.entries).getSingle();
    expect(row.deletedAt, deletedAt);
    expect(await db.select(db.outbox).get(), hasLength(2));
  });

  test('id argument must be the row id', () async {
    await expectLater(
      writer.upsert(db.entries, entry('e1'), 'other'),
      throwsArgumentError,
    );
    expect(await db.select(db.entries).get(), isEmpty);
    expect(await db.select(db.outbox).get(), isEmpty);
  });

  test('outbox lookup by table and row uses its index', () async {
    final plan = await db
        .customSelect(
          'EXPLAIN QUERY PLAN SELECT seq FROM outbox '
          "WHERE table_name = 'entries' AND row_id = 'e1'",
        )
        .get();
    expect(
      plan.map((r) => r.read<String>('detail')).join(),
      contains('outbox_table_row'),
    );
  });
}
