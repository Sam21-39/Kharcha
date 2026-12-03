import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/insights/domain/insights_period.dart';

/// Named slices in the donut before the rest are grouped as Other.
const kTopSlices = 4;

/// Months in the income-versus-spent bars, current month last.
const kTrendMonths = 4;

/// One donut slice. `categoryId` is null for the Other slice and for spends
/// with no category.
typedef CategorySlice = ({
  String label,
  Paise amount,
  int percent,
  String? categoryId,
});

/// Income and spent in `month`. `tracked` is false for months before the
/// first entry: they are unknown, not zero.
typedef MonthTotals = ({
  MonthKey month,
  Paise income,
  Paise spent,
  bool tracked,
});

/// The bars' months, oldest first, and the month of the first entry when it
/// falls inside them (null when every month is tracked or none is).
typedef Trend = ({List<MonthTotals> months, MonthKey? trackingBegan});

/// What one person paid and their share of all spent, in whole percent.
typedef PayerShare = ({Payer payer, Paise amount, int percent});

/// Whether [e] counts as spent: an expense outside the Savings group, as in
/// `computeMonthSummary`. A saving is money kept, not money gone; income and
/// transfers (settle-up payments between the two people) are never spend.
/// [byId] must hold every category, archived and deleted included.
bool isSpend(Entry e, Map<String, Category> byId) =>
    e.kind == Kind.expense &&
    byId[e.categoryId]?.group != CategoryGroup.savings;

/// [entries] that are spend (see [isSpend]) dated inside [range].
List<Entry> spendIn(List<Entry> entries, List<Category> cats, DateRange range) {
  final byId = {for (final c in cats) c.id: c};
  return [
    for (final e in entries)
      if (isSpend(e, byId) &&
          !dateOnly(e.occurredOn).isBefore(range.from) &&
          dateOnly(e.occurredOn).isBefore(range.to))
        e,
  ];
}

/// Splits 100 over [weights] by the largest-remainder method, so the parts
/// are whole numbers that sum to exactly 100 (all zeros when the weights sum
/// to zero). A tie in the remainder goes to the earlier index.
List<int> apportion(List<int> weights) {
  final total = weights.fold(0, (a, b) => a + b);
  if (total == 0) return List.filled(weights.length, 0);
  final parts = [for (final w in weights) w * 100 ~/ total];
  final order = List.generate(weights.length, (i) => i)
    ..sort((a, b) {
      final byRemainder = (weights[b] * 100 % total).compareTo(
        weights[a] * 100 % total,
      );
      return byRemainder != 0 ? byRemainder : a.compareTo(b);
    });
  var left = 100 - parts.fold(0, (a, b) => a + b);
  for (final i in order) {
    if (left == 0) break;
    parts[i]++;
    left--;
  }
  return parts;
}

/// The biggest [kTopSlices] categories of [spend], then everything else as
/// one Other slice, biggest first, with percentages that sum to 100. Empty
/// when nothing was spent. [spend] comes from [spendIn].
List<CategorySlice> categoryBreakdown(List<Entry> spend, List<Category> cats) {
  final byId = {for (final c in cats) c.id: c};
  final totals = <String?, Paise>{};
  for (final e in spend) {
    totals[e.categoryId] = (totals[e.categoryId] ?? Paise.zero) + e.amount;
  }
  String name(String? id) => byId[id]?.shortName ?? 'No category';
  final ranked = totals.entries.toList()
    ..sort((a, b) {
      final byAmount = b.value.value.compareTo(a.value.value);
      return byAmount != 0 ? byAmount : name(a.key).compareTo(name(b.key));
    });
  final top = ranked.take(kTopSlices).toList();
  final rest = ranked.skip(kTopSlices).map((e) => e.value).sum;
  final amounts = [for (final e in top) e.value, if (rest > Paise.zero) rest];
  final percents = apportion([for (final a in amounts) a.value]);
  return [
    for (var i = 0; i < amounts.length; i++)
      (
        label: i < top.length ? name(top[i].key) : 'Other',
        amount: amounts[i],
        percent: percents[i],
        categoryId: i < top.length ? top[i].key : null,
      ),
  ];
}

/// Income and spent for the [kTrendMonths] months ending at [current], from
/// every entry in [all]. Transfers are ignored, also when deciding which
/// month was the first.
Trend incomeVsSpent(List<Entry> all, List<Category> cats, MonthKey current) {
  final byId = {for (final c in cats) c.id: c};
  final live = all.where((e) => e.kind != Kind.transfer).toList();
  MonthKey? first;
  for (final e in live) {
    final m = MonthKey.fromDate(e.occurredOn);
    if (first == null || m.compareTo(first) < 0) first = m;
  }
  var month = current;
  for (var i = 1; i < kTrendMonths; i++) {
    month = month.previous;
  }
  final months = <MonthTotals>[];
  for (var i = 0; i < kTrendMonths; i++, month = month.next) {
    final inMonth = live.where((e) => MonthKey.fromDate(e.occurredOn) == month);
    months.add((
      month: month,
      income: inMonth
          .where((e) => e.kind == Kind.income)
          .map((e) => e.amount)
          .sum,
      spent: inMonth.where((e) => isSpend(e, byId)).map((e) => e.amount).sum,
      tracked: first != null && month.compareTo(first) >= 0,
    ));
  }
  return (
    months: months,
    trackingBegan: first != null && months.any((m) => !m.tracked)
        ? first
        : null,
  );
}

/// What A, B and Joint paid of [spend], in that order, Joint on its own.
/// Percentages sum to 100 (all zero when nothing was spent).
List<PayerShare> whoPaid(List<Entry> spend) {
  final amounts = [
    for (final p in Payer.values)
      spend.where((e) => e.payer == p).map((e) => e.amount).sum,
  ];
  final percents = apportion([for (final a in amounts) a.value]);
  return [
    for (var i = 0; i < Payer.values.length; i++)
      (payer: Payer.values[i], amount: amounts[i], percent: percents[i]),
  ];
}
