import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/entry_source.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';

/// Payment mode of generated expenses (PRD C8).
const kAutoDebit = 'Auto-debit';

/// The day [rule] falls on in [month].
DateTime occurrenceDate(RecurringRule rule, MonthKey month) =>
    DateTime.utc(month.year, month.month, rule.dayOfMonth);

/// Months in which [rule] should have an entry on or before [today], oldest
/// first: from the month of `starts_on` to the current month, when that
/// month's day is not after [today], not before `starts_on`, not after
/// `ends_on`, and the month is not skipped. A paused rule has none.
List<MonthKey> dueMonths(RecurringRule rule, DateTime today) {
  if (rule.paused) return const [];
  final to = dateOnly(today);
  final from = dateOnly(rule.startsOn);
  final end = rule.endsOn == null ? null : dateOnly(rule.endsOn!);
  final last = MonthKey.fromDate(to);
  final out = <MonthKey>[];
  for (var m = MonthKey.fromDate(from); m.compareTo(last) <= 0; m = m.next) {
    final d = occurrenceDate(rule, m);
    if (d.isBefore(from) || d.isAfter(to)) continue;
    if (end != null && d.isAfter(end)) break;
    if (rule.skippedMonths.contains(m)) continue;
    out.add(m);
  }
  return out;
}

/// The first date after [today] on which [rule] will add an entry, or null
/// when paused or finished. Today's own occurrence has already been added.
DateTime? nextDue(RecurringRule rule, DateTime today) {
  if (rule.paused) return null;
  final t = dateOnly(today);
  final from = dateOnly(rule.startsOn);
  final end = rule.endsOn == null ? null : dateOnly(rule.endsOn!);
  var m = MonthKey.fromDate(t);
  // 25 months always reach a month with a free day, however many are skipped
  // in a row by hand.
  for (var i = 0; i < 25; i++, m = m.next) {
    final d = occurrenceDate(rule, m);
    if (!d.isAfter(t) || d.isBefore(from) || rule.skippedMonths.contains(m)) {
      continue;
    }
    return end != null && d.isAfter(end) ? null : d;
  }
  return null;
}

/// The entry [rule] adds for [month], with the given deterministic [id].
Entry occurrenceEntry(RecurringRule rule, MonthKey month, String id) {
  final t = rule.template;
  return Entry(
    id: id,
    householdId: rule.householdId,
    kind: t.kind,
    amount: t.amount,
    occurredOn: occurrenceDate(rule, month),
    payer: t.payer,
    categoryId: t.categoryId,
    incomeSource: t.incomeSource,
    split: t.split,
    paymentMode: t.paymentMode,
    note: t.note,
    recurringRuleId: rule.id,
    source: EntrySource.recurring,
  );
}

/// A rule that repeats [e] every month from the month after it. [e] itself
/// is that month's entry, so the rule starts later (otherwise the first
/// month would be added twice). Days 29 to 31 become 28. Throws
/// [ArgumentError] for a transfer.
RecurringRule ruleFromEntry(Entry e, String id) {
  if (e.kind == Kind.transfer) {
    throw ArgumentError.value(e.kind, 'kind', 'transfers do not repeat');
  }
  final day = dateOnly(e.occurredOn);
  return RecurringRule(
    id: id,
    householdId: e.householdId,
    template: RecurringTemplate(
      kind: e.kind,
      amount: e.amount,
      payer: e.payer,
      categoryId: e.categoryId,
      incomeSource: e.incomeSource,
      split: e.split,
      paymentMode: e.kind == Kind.expense ? kAutoDebit : null,
      note: e.note,
    ),
    dayOfMonth: day.day > 28 ? 28 : day.day,
    startsOn: MonthKey.fromDate(day).next.firstDay,
  );
}
