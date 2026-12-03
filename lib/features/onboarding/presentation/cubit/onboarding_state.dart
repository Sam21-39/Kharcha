import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/budgets/domain/use_cases/parse_budget.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';

part 'onboarding_state.freezed.dart';

/// What the budget and permission steps show.
@freezed
abstract class OnboardingState with _$OnboardingState {
  /// Creates a state.
  const factory({
    @Default(false) bool loaded,

    /// Every live category, in display order.
    @Default(<Category>[]) List<Category> categories,

    /// Ids of the categories that get a field, in field order.
    @Default(<String>[]) List<String> shownIds,

    /// Text of each field, by category id.
    @Default(<String, String>{}) Map<String, String> drafts,
    @Default(true) bool faceId,
    @Default(true) bool reminder,
    @Default(false) bool finishing,
  }) = _OnboardingState;
}

/// Values derived from [OnboardingState].
extension OnboardingDerived on OnboardingState {
  /// The shown categories.
  List<Category> get shown => [
    for (final id in shownIds) categories.firstWhere((c) => c.id == id),
  ];

  /// Whether the field of [id] reads as an amount.
  bool valid(String id) => parseBudget(drafts[id] ?? '') != null;

  /// Every field reads.
  bool get allValid => shownIds.every(valid);

  /// Budget of [c] with the field's text applied.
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
}
