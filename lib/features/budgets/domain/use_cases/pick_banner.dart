import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/budgets/domain/budget_banner.dart';
import 'package:kharcha/features/budgets/domain/budget_line.dart';
import 'package:kharcha/features/budgets/domain/budget_state.dart';
import 'package:kharcha/features/budgets/domain/month_status.dart';
import 'package:kharcha/features/budgets/domain/month_summary.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';

/// The single banner for the month, or null (C18). Over comes before almost;
/// among several, the largest overage, or the highest spent ÷ budget, wins;
/// ties keep category order. [daysLeft] is zero for a past or future month,
/// which gets no banner: it stays only until the month ends. [budget] is the
/// month's spending budget.
BudgetBanner? pickBanner({
  required List<BudgetLine> lines,
  required MonthSummary summary,
  required Paise budget,
  required int daysLeft,
}) {
  if (daysLeft <= 0) return null;
  final spending = lines.where(
    (l) =>
        l.category.group != CategoryGroup.savings &&
        l.category.monthlyBudget > Paise.zero,
  );
  Paise overage(BudgetLine l) => l.spent - l.category.monthlyBudget;
  BudgetLine? first(
    BudgetState state,
    int Function(BudgetLine, BudgetLine) rank,
  ) {
    final all =
        spending
            .where(
              (l) => budgetStateOf(l.spent, l.category.monthlyBudget) == state,
            )
            .toList()
          ..sort((a, b) {
            final r = rank(a, b);
            return r != 0
                ? r
                : a.category.sortOrder.compareTo(b.category.sortOrder);
          });
    return all.firstOrNull;
  }

  final worstOver = first(
    BudgetState.over,
    (a, b) => overage(b).value.compareTo(overage(a).value),
  );
  final monthOver = summary.status == MonthStatus.over;
  if (worstOver != null || monthOver) {
    final name = worstOver?.category.name;
    return (
      severity: BannerSeverity.negative,
      title: monthOver
          ? 'Over budget by ${formatInr(summary.spent - budget)}'
          : '$name is over budget',
      message: worstOver == null
          ? '${formatInr(summary.spent)} spent of ${formatInr(budget)}.'
          : '$name went ${formatInr(overage(worstOver))} past its '
                '${formatInr(worstOver.category.monthlyBudget)}.',
    );
  }
  // spent/budget compared by cross-multiplying: integers only.
  final worst = first(
    BudgetState.almost,
    (a, b) => (b.spent.value * a.category.monthlyBudget.value).compareTo(
      a.spent.value * b.category.monthlyBudget.value,
    ),
  );
  if (worst == null) return null;
  final b = worst.category.monthlyBudget;
  final pct = worst.spent.value * 100 ~/ b.value;
  return (
    severity: BannerSeverity.warning,
    // Rounded down: 99.9% must not read as 100%.
    title: '${worst.category.shortName} is at $pct%',
    message:
        '${formatInr(b - worst.spent)} left for '
        '${daysLeft == 1 ? 'today' : 'the next $daysLeft days'}.',
  );
}
