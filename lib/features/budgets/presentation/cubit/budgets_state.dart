import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/budgets/domain/budget_banner.dart';
import 'package:kharcha/features/budgets/domain/budget_line.dart';
import 'package:kharcha/features/budgets/domain/use_cases/parse_budget.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';

part 'budgets_state.freezed.dart';

/// What Budgets and the budget editor show.
@freezed
abstract class BudgetsState with _$BudgetsState {
  /// Creates a state.
  const factory({
    @Default(false) bool loaded,

    /// The month shown: the current one.
    MonthKey? month,

    /// Every non-archived category with its spend this month.
    @Default(<BudgetLine>[]) List<BudgetLine> lines,

    /// Non-archived categories (the editor's rows), in display order.
    @Default(<Category>[]) List<Category> categories,

    /// The single banner (C18), or null.
    BudgetBanner? banner,

    /// Editor field text by category id; empty outside the editor.
    @Default(<String, String>{}) Map<String, String> drafts,
    @Default(false) bool saving,
  }) = _BudgetsState;
}

/// Values derived from [BudgetsState].
extension BudgetsDerived on BudgetsState {
  /// Whether the field of [id] reads as an amount.
  bool valid(String id) => parseBudget(drafts[id] ?? '') != null;

  /// Every field reads.
  bool get allValid => categories.every((c) => valid(c.id));

  /// Budget of [c] with the field's text applied; a field that does not read
  /// keeps the stored budget.
  Paise budgetOf(Category c) => drafts.containsKey(c.id)
      ? parseBudget(drafts[c.id]!) ?? c.monthlyBudget
      : c.monthlyBudget;

  /// Monthly spending budget (Needs and Wants).
  Paise get spendTotal => categories
      .where((c) => c.group != CategoryGroup.savings)
      .map(budgetOf)
      .sum;

  /// Monthly amount set aside.
  Paise get savingsTotal => categories
      .where((c) => c.group == CategoryGroup.savings)
      .map(budgetOf)
      .sum;

  /// Whether any field differs from the stored budget.
  bool get dirty => categories.any((c) => budgetOf(c) != c.monthlyBudget);
}
