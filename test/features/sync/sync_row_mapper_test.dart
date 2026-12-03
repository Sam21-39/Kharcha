import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/features/sync/data/sync_row_mapper.dart';

final _at = DateTime.utc(2026, 12, 3, 10, 30, 15, 123, 456);

CategoriesCompanion category({bool nulls = false}) => CategoriesCompanion(
  id: const Value('c1'),
  householdId: const Value('h'),
  name: const Value('Groceries & Daily Needs'),
  shortName: const Value('Groceries'),
  icon: const Value('shopping-cart'),
  grp: const Value('essential'),
  monthlyBudgetPaise: const Value(600000),
  sortOrder: const Value(2),
  archived: const Value(true),
  clientModifiedAt: Value(_at),
  serverUpdatedAt: Value(nulls ? null : _at.add(const Duration(seconds: 1))),
  modifiedBy: Value(nulls ? null : 'u1'),
  deletedAt: Value(nulls ? null : _at.add(const Duration(days: 1))),
);

RecurringRulesCompanion rule({bool nulls = false}) => RecurringRulesCompanion(
  id: const Value('r1'),
  householdId: const Value('h'),
  template: const Value(
    '{"kind":"expense","amount_paise":119900,"payer":"B",'
    '"category_id":"c1","note":null}',
  ),
  dayOfMonth: const Value(10),
  startsOn: const Value('2026-10-01'),
  endsOn: Value(nulls ? null : '2027-10-01'),
  skippedMonths: Value(nulls ? '[]' : '["2026-11-01","2026-12-01"]'),
  paused: const Value(true),
  clientModifiedAt: Value(_at),
  serverUpdatedAt: Value(nulls ? null : _at),
  modifiedBy: Value(nulls ? null : 'u1'),
  deletedAt: Value(nulls ? null : _at),
);

EntriesCompanion entry({bool nulls = false}) => EntriesCompanion(
  id: const Value('e1'),
  householdId: const Value('h'),
  kind: const Value('expense'),
  amountPaise: const Value(145000),
  occurredOn: const Value('2026-12-03'),
  categoryId: Value(nulls ? null : 'c1'),
  incomeSource: Value(nulls ? null : 'Salary'),
  payer: const Value('A'),
  payee: Value(nulls ? null : 'B'),
  split: const Value('self'),
  paymentMode: Value(nulls ? null : 'UPI'),
  note: Value(nulls ? null : 'Milk'),
  recurringRuleId: Value(nulls ? null : 'r1'),
  source: const Value('recurring'),
  sheetRowKey: Value(nulls ? null : 'k1'),
  clientModifiedAt: Value(_at),
  serverUpdatedAt: Value(nulls ? null : _at),
  modifiedBy: Value(nulls ? null : 'u1'),
  deletedAt: Value(nulls ? null : _at),
);

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  // Insert, map to JSON, wipe, map back, read: the row must be identical.
  Future<void> roundTrips<T extends Table, D extends DataClass>(
    TableInfo<T, D> table,
    Insertable<D> row,
  ) async {
    await db.into(table).insert(row);
    final before = await db.select(table).getSingle();
    final json = rowToJson(table, before as Insertable<Object?>);

    await db.delete(table).go();
    await db.into(table).insert(rowFromJson(table, json));
    final after = await db.select(table).getSingle();

    expect(after, before);
    expect(rowToJson(table, after as Insertable<Object?>), json);
  }

  for (final nulls in [false, true]) {
    final label = nulls ? 'nulls' : 'filled';
    test('categories round trip, $label', () async {
      await roundTrips(db.categories, category(nulls: nulls));
    });
    test('recurring_rules round trip, $label', () async {
      await roundTrips(db.recurringRules, rule(nulls: nulls));
    });
    test('entries round trip, $label', () async {
      await roundTrips(db.entries, entry(nulls: nulls));
    });
  }

  test(
    'categories JSON has every snake_case column and nothing else',
    () async {
      await db.into(db.categories).insert(category());
      final json = rowToJson(
        db.categories,
        await db.select(db.categories).getSingle(),
      );
      expect(json.keys.toSet(), {
        'id',
        'household_id',
        'name',
        'short_name',
        'icon',
        'grp',
        'monthly_budget_paise',
        'sort_order',
        'archived',
        'client_modified_at',
        'server_updated_at',
        'modified_by',
        'deleted_at',
      });
      expect(json['archived'], true);
      expect(json['monthly_budget_paise'], 600000);
    },
  );

  test(
    'recurring_rules JSON carries template and months as JSON values',
    () async {
      await db.into(db.recurringRules).insert(rule());
      final json = rowToJson(
        db.recurringRules,
        await db.select(db.recurringRules).getSingle(),
      );
      expect(json.keys.toSet(), {
        'id',
        'household_id',
        'template',
        'day_of_month',
        'starts_on',
        'ends_on',
        'skipped_months',
        'paused',
        'client_modified_at',
        'server_updated_at',
        'modified_by',
        'deleted_at',
      });
      expect((json['template']! as Map)['amount_paise'], 119900);
      expect(json['skipped_months'], ['2026-11-01', '2026-12-01']);
    },
  );

  test('entries JSON has every snake_case column', () async {
    await db.into(db.entries).insert(entry());
    final json = rowToJson(db.entries, await db.select(db.entries).getSingle());
    expect(json.keys.toSet(), {
      'id',
      'household_id',
      'kind',
      'amount_paise',
      'occurred_on',
      'category_id',
      'income_source',
      'payer',
      'payee',
      'split',
      'payment_mode',
      'note',
      'recurring_rule_id',
      'source',
      'sheet_row_key',
      'client_modified_at',
      'server_updated_at',
      'modified_by',
      'deleted_at',
    });
  });

  test('timestamps go out as UTC ISO and read back from Z or +00:00', () async {
    await db.into(db.entries).insert(entry());
    final json = rowToJson(db.entries, await db.select(db.entries).getSingle());
    expect(json['client_modified_at'], '2026-12-03T10:30:15.123456Z');

    json['client_modified_at'] = '2026-12-03T16:00:15.123456+05:30';
    await db.delete(db.entries).go();
    await db.into(db.entries).insert(rowFromJson(db.entries, json));
    final row = await db.select(db.entries).getSingle();
    expect(
      row.clientModifiedAt.toUtc(),
      DateTime.utc(2026, 12, 3, 10, 30, 15, 123, 456),
    );
  });

  test('a missing column is rejected', () {
    expect(
      () => rowFromJson(db.categories, {'id': 'c1'}),
      throwsFormatException,
    );
  });
}
