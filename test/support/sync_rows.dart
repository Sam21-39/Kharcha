import 'package:drift/drift.dart' show Value;
import 'package:kharcha/core/database/app_database.dart';

/// A complete entry row for household [household].
EntriesCompanion entryRow(
  String id, {
  int amount = 1000,
  String household = 'h',
  String occurredOn = '2026-12-03',
  String? note,
}) => EntriesCompanion.insert(
  id: id,
  householdId: household,
  kind: 'expense',
  amountPaise: amount,
  occurredOn: occurredOn,
  payer: 'A',
  note: Value(note),
);

/// A complete category row.
CategoriesCompanion categoryRow(String id, {String name = 'Groceries'}) =>
    CategoriesCompanion.insert(
      id: id,
      householdId: 'h',
      name: name,
      shortName: name,
      icon: 'shopping-cart',
      grp: 'essential',
    );

/// A complete rule row for a monthly ₹1,199 expense.
RecurringRulesCompanion ruleRow(String id, {String skipped = '[]'}) =>
    RecurringRulesCompanion.insert(
      id: id,
      householdId: 'h',
      template:
          '{"kind":"expense","amount_paise":119900,"payer":"B",'
          '"category_id":null,"income_source":null,"split":"both",'
          '"payment_mode":null,"note":null}',
      dayOfMonth: 10,
      startsOn: '2026-10-01',
      skippedMonths: Value(skipped),
    );

/// An entry as the server sends it: every column, snake_case.
/// [modified] is a timestamp string, so tests can pick `Z`, `+00:00` or an
/// offset.
Map<String, Object?> remoteEntry(
  String id, {
  required String modified,
  int amount = 1000,
  String household = 'h',
  String? deletedAt,
}) => {
  'id': id,
  'household_id': household,
  'kind': 'expense',
  'amount_paise': amount,
  'occurred_on': '2026-12-03',
  'category_id': null,
  'income_source': null,
  'payer': 'A',
  'payee': null,
  'split': 'both',
  'payment_mode': null,
  'note': null,
  'recurring_rule_id': null,
  'source': 'app',
  'sheet_row_key': null,
  'client_modified_at': modified,
  'server_updated_at': null,
  'modified_by': 'u2',
  'deleted_at': deletedAt,
};

/// A rule as the server sends it.
Map<String, Object?> remoteRule(
  String id, {
  required String modified,
  List<String> skipped = const [],
}) => {
  'id': id,
  'household_id': 'h',
  'template': {
    'kind': 'expense',
    'amount_paise': 119900,
    'payer': 'B',
    'category_id': null,
    'income_source': null,
    'split': 'both',
    'payment_mode': null,
    'note': null,
  },
  'day_of_month': 10,
  'starts_on': '2026-10-01',
  'ends_on': null,
  'skipped_months': skipped,
  'paused': false,
  'client_modified_at': modified,
  'server_updated_at': null,
  'modified_by': 'u2',
  'deleted_at': null,
};
