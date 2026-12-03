import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/domain/split.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';

/// Template as stored: a JSON object with the synced column names.
String templateToJson(RecurringTemplate t) => jsonEncode({
  'kind': t.kind.db,
  'amount_paise': t.amount.value,
  'payer': t.payer.db,
  'category_id': t.categoryId,
  'income_source': t.incomeSource,
  'split': t.split.db,
  'payment_mode': t.paymentMode,
  'note': t.note,
});

/// Inverse of [templateToJson].
RecurringTemplate templateFromJson(String text) {
  final j = jsonDecode(text) as Map<String, dynamic>;
  return RecurringTemplate(
    kind: Kind.fromDb(j['kind'] as String),
    amount: Paise(j['amount_paise'] as int),
    payer: Payer.fromDb(j['payer'] as String),
    categoryId: j['category_id'] as String?,
    incomeSource: j['income_source'] as String?,
    split: Split.fromDb((j['split'] as String?) ?? 'both'),
    paymentMode: j['payment_mode'] as String?,
    note: j['note'] as String?,
  );
}

/// Skipped months as stored: a JSON array of `YYYY-MM-01`, sorted.
String skippedToJson(List<MonthKey> months) {
  final sorted = {...months}.toList()..sort();
  return jsonEncode([for (final m in sorted) '$m-01']);
}

/// Inverse of [skippedToJson].
List<MonthKey> skippedFromJson(String text) => [
  for (final s in jsonDecode(text) as List<dynamic>)
    MonthKey.parse((s as String).substring(0, 7)),
];

/// Row to domain.
RecurringRule ruleFromRow(RecurringRuleRow r) => RecurringRule(
  id: r.id,
  householdId: r.householdId,
  template: templateFromJson(r.template),
  dayOfMonth: r.dayOfMonth,
  startsOn: fromIsoDate(r.startsOn),
  endsOn: r.endsOn == null ? null : fromIsoDate(r.endsOn!),
  skippedMonths: skippedFromJson(r.skippedMonths),
  paused: r.paused,
);

/// Domain to row, undeleted. `server_updated_at` and `modified_by` are left
/// absent so updates keep them.
RecurringRulesCompanion ruleToCompanion(RecurringRule r) =>
    RecurringRulesCompanion(
      id: Value(r.id),
      householdId: Value(r.householdId),
      template: Value(templateToJson(r.template)),
      dayOfMonth: Value(r.dayOfMonth),
      startsOn: Value(toIsoDate(dateOnly(r.startsOn))),
      endsOn: Value(r.endsOn == null ? null : toIsoDate(dateOnly(r.endsOn!))),
      skippedMonths: Value(skippedToJson(r.skippedMonths)),
      paused: Value(r.paused),
      deletedAt: const Value(null),
    );
