import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/money/amount_parser.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/result/result.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';

part 'onboarding_state.freezed.dart';

/// Budget text to paise: empty or "0" is no budget; anything else must be a
/// valid amount. Null for text that is neither.
Paise? parseBudget(String text) {
  final t = text.trim();
  if (t.isEmpty ||
      RegExp(
        r'^(₹|rs\.?|inr)?\s*0+(\.0{0,2})?$',
        caseSensitive: false,
      ).hasMatch(t)) {
    return Paise.zero;
  }
  return switch (parseAmount(t)) {
    Ok(:final value) => value,
    Err() => null,
  };
}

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
