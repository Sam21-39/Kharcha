import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/budgets/domain/budget_line.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';

/// Every non-archived category of [cats] with what [monthEntries] spent in
/// it (zero when nothing), in the order of [cats]. Income and transfers are
/// not spend.
List<BudgetLine> budgetLines({
  required List<Entry> monthEntries,
  required List<Category> cats,
}) {
  final spentBy = <String, Paise>{};
  for (final e in monthEntries) {
    final id = e.categoryId;
    if (e.kind == Kind.expense && id != null) {
      spentBy[id] = (spentBy[id] ?? Paise.zero) + e.amount;
    }
  }
  return [
    for (final c in cats)
      if (!c.archived) (category: c, spent: spentBy[c.id] ?? Paise.zero),
  ];
}
