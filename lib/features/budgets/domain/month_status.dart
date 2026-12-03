/// How the month's spending compares with the budget.
enum MonthStatus {
  /// No spending budget is set.
  noBudget,

  /// Under 85% of budget.
  onTrack,

  /// 85% up to and including 100%.
  almost,

  /// Over 100%.
  over,
}
