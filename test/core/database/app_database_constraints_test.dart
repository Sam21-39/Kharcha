import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/database/app_database.dart';

EntriesCompanion entry({
  String kind = 'expense',
  int amount = 1000,
  String? note,
  String payer = 'A',
}) => EntriesCompanion.insert(
  id: 'e',
  householdId: 'h',
  kind: kind,
  amountPaise: amount,
  occurredOn: '2026-12-03',
  payer: payer,
  note: note == null ? const Value.absent() : Value(note),
);

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> insert(EntriesCompanion c) => db.into(db.entries).insert(c);

  test('valid row is accepted, defaults applied', () async {
    await insert(entry(note: 'x' * 200));
    final row = await db.select(db.entries).getSingle();
    expect((row.split, row.source), ('both', 'app'));
  });

  test('rejects bad kind, zero amount, long note, bad payer', () async {
    await expectLater(
      insert(entry(kind: 'gift')),
      throwsA(isA<SqliteException>()),
    );
    await expectLater(
      insert(entry(amount: 0)),
      throwsA(isA<SqliteException>()),
    );
    await expectLater(
      insert(entry(amount: -5)),
      throwsA(isA<SqliteException>()),
    );
    await expectLater(
      insert(entry(note: 'x' * 201)),
      throwsA(isA<SqliteException>()),
    );
    await expectLater(
      insert(entry(payer: 'Z')),
      throwsA(isA<SqliteException>()),
    );
    expect(await db.select(db.entries).get(), isEmpty);
  });

  test('category and recurring rule constraints', () async {
    await expectLater(
      db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'c',
              householdId: 'h',
              name: 'n',
              shortName: 's',
              icon: 'i',
              grp: 'bogus',
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
    await expectLater(
      db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'c',
              householdId: 'h',
              name: 'n',
              shortName: 's',
              icon: 'i',
              grp: 'essential',
              monthlyBudgetPaise: const Value(-1),
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
    await expectLater(
      db
          .into(db.recurringRules)
          .insert(
            RecurringRulesCompanion.insert(
              id: 'r',
              householdId: 'h',
              template: '{}',
              dayOfMonth: 29,
              startsOn: '2026-12-01',
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('rejects bad split, source and payee', () async {
    Future<void> bad(EntriesCompanion c) =>
        expectLater(insert(c), throwsA(isA<SqliteException>()));
    EntriesCompanion with_({String? split, String? source, String? payee}) =>
        entry().copyWith(
          split: split == null ? const Value.absent() : Value(split),
          source: source == null ? const Value.absent() : Value(source),
          payee: payee == null ? const Value.absent() : Value(payee),
        );
    await bad(with_(split: 'half'));
    await bad(with_(source: 'import'));
    await bad(with_(payee: 'J'));
    await bad(with_(payee: 'Z'));
    expect(await db.select(db.entries).get(), isEmpty);

    await insert(with_(split: 'self', source: 'csv', payee: 'B'));
    expect(await db.select(db.entries).get(), hasLength(1));
  });

  test('local_profile rejects a bad self_slot', () async {
    await expectLater(
      db
          .into(db.localProfile)
          .insert(
            LocalProfileCompanion.insert(
              householdId: 'h',
              selfSlot: const Value('C'),
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
    await db
        .into(db.localProfile)
        .insert(
          LocalProfileCompanion.insert(
            householdId: 'h',
            selfSlot: const Value('B'),
          ),
        );
    expect((await db.select(db.localProfile).getSingle()).selfSlot, 'B');
  });
}
