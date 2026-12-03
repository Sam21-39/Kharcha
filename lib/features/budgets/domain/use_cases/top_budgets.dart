import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/budgets/domain/budget_line.dart';
import 'package:kharcha/features/budgets/domain/budget_state.dart';
import 'package:kharcha/features/budgets/domain/use_cases/budget_lines.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';
import 'package:kharcha/features/entries/domain/entry.dart';

/// The categories Home lists under "Budgets": budgeted, spending (not
/// savings), not archived, with something spent and not exactly paid up
/// ("Paid for the month"), ranked by spent ÷ budget, highest first, at most
/// [limit]. Ties keep category order.
List<BudgetLine> topBudgets({
  required List<Entry> monthEntries,
  required List<Category> cats,
  int limit = 2,
}) {
  // spent/budget compared by cross-multiplying: integers only.
  int byRatio(BudgetLine a, BudgetLine b) {
    final ratio = (b.spent.value * a.category.monthlyBudget.value).compareTo(
      a.spent.value * b.category.monthlyBudget.value,
    );
    return ratio != 0
        ? ratio
        : a.category.sortOrder.compareTo(b.category.sortOrder);
  }

  final lines = [
    for (final l in budgetLines(monthEntries: monthEntries, cats: cats))
      if (l.category.group != CategoryGroup.savings &&
          l.spent > Paise.zero &&
          !const {
            BudgetState.none,
            BudgetState.paid,
          }.contains(budgetStateOf(l.spent, l.category.monthlyBudget)))
        l,
  ]..sort(byRatio);
  return lines.take(limit).toList();
}
