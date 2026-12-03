import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/budgets/domain/budget_line.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';

/// The categories Home lists under "Budgets": budgeted, spending (not
/// savings), not archived, with something spent and not exactly paid up
/// ("Paid for the month"), ranked by spent ÷ budget, highest first, at most
/// [limit]. Ties keep category order.
List<BudgetLine> topBudgets({
  required List<Entry> monthEntries,
  required List<Category> cats,
  int limit = 2,
}) {
  final spentBy = <String, Paise>{};
  for (final e in monthEntries) {
    final id = e.categoryId;
    if (e.kind == Kind.expense && id != null) {
      spentBy[id] = (spentBy[id] ?? Paise.zero) + e.amount;
    }
  }
  // spent/budget compared by cross-multiplying: integers only.
  int byRatio(BudgetLine a, BudgetLine b) {
    final ratio = (b.spent.value * a.category.monthlyBudget.value).compareTo(
      a.spent.value * b.category.monthlyBudget.value,
    );
    return ratio != 0
        ? ratio
        : a.category.sortOrder.compareTo(b.category.sortOrder);
  }

  final lines = <BudgetLine>[
    for (final c in cats)
      if (c.monthlyBudget > Paise.zero &&
          !c.archived &&
          c.group != CategoryGroup.savings &&
          (spentBy[c.id] ?? Paise.zero) > Paise.zero &&
          spentBy[c.id] != c.monthlyBudget)
        (category: c, spent: spentBy[c.id]!),
  ]..sort(byRatio);
  return lines.take(limit).toList();
}
