/// How serious a Home or Budgets banner is.
enum BannerSeverity {
  /// A budget is close (85% or more).
  warning,

  /// A budget or the month is over.
  negative,
}

/// The one banner to show: its `severity`, bold `title` and `message` line.
typedef BudgetBanner = ({
  BannerSeverity severity,
  String title,
  String message,
});
