import 'package:kharcha/core/money/paise.dart';

/// How one category's spend compares with its monthly budget.
enum BudgetState {
  /// No budget set: spent is tracked, nothing is compared.
  none,

  /// Under 85%.
  under,

  /// 85% up to but not including 100%.
  almost,

  /// Spent equals the budget exactly: "Paid for the month".
  paid,

  /// Over 100%: "Over by ₹X".
  over,
}

/// State of [spent] against [budget].
BudgetState budgetStateOf(Paise spent, Paise budget) {
  if (budget <= Paise.zero) return BudgetState.none;
  if (spent == budget) return BudgetState.paid;
  if (spent > budget) return BudgetState.over;
  // Integer form of spent >= 85% of budget.
  return spent.value * 100 >= budget.value * 85
      ? BudgetState.almost
      : BudgetState.under;
}
