import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/budgets/domain/month_status.dart';
import 'package:kharcha/features/budgets/domain/month_summary.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';

/// Days left in [month] as of [today], today included; zero unless [month] is
/// the current month.
int daysLeftIn(MonthKey month, DateTime today) => month.isCurrent(today)
    ? month.lastDay.difference(dateOnly(today)).inDays + 1
    : 0;

/// Home numbers for [month] from its [monthEntries] and the [cats].
///
/// [cats] must hold every category, archived and deleted included, because
/// entries keep pointing at them and the group decides saved or spent. Savings
/// spends count as `saved`, not `spent`. Savings and archived categories'
/// budgets are not part of the spending budget. Transfers are ignored.
/// `okPerDay` is what can still be spent per remaining day (today included)
/// and is zero for past or future months, or when nothing is left.
MonthSummary computeMonthSummary({
  required List<Entry> monthEntries,
  required List<Category> cats,
  required DateTime today,
  required MonthKey month,
}) {
  final byId = {for (final c in cats) c.id: c};
  final spendBudget = cats
      .where((c) => c.group != CategoryGroup.savings && !c.archived)
      .map((c) => c.monthlyBudget)
      .sum;
  final expenses = monthEntries.where((e) => e.kind == Kind.expense).toList();
  final saved = expenses
      .where((e) => byId[e.categoryId]?.group == CategoryGroup.savings)
      .map((e) => e.amount)
      .sum;
  final spent = expenses.map((e) => e.amount).sum - saved;
  final income = monthEntries
      .where((e) => e.kind == Kind.income)
      .map((e) => e.amount)
      .sum;
  final left = spendBudget - spent;
  final daysLeft = daysLeftIn(month, today);
  final status = spendBudget == Paise.zero
      ? MonthStatus.noBudget
      : spent > spendBudget
      ? MonthStatus.over
      // Integer form of spent >= 85% of budget.
      : spent.value * 100 >= spendBudget.value * 85
      ? MonthStatus.almost
      : MonthStatus.onTrack;
  return MonthSummary(
    spent: spent,
    saved: saved,
    income: income,
    left: left,
    okPerDay: daysLeft > 0 && left > Paise.zero ? left ~/ daysLeft : Paise.zero,
    status: status,
  );
}
