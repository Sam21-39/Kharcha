import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/core/time/month_key.dart';

/// How far back Insights looks.
enum InsightsPeriod {
  /// Monday to Sunday of this week.
  week,

  /// This calendar month.
  month,

  /// This calendar year.
  year,
}

/// Calendar dates from `from` up to, not including, `to`.
typedef DateRange = ({DateTime from, DateTime to});

/// The range of [period] that contains [today]. Weeks start on Monday.
DateRange periodRange(InsightsPeriod period, DateTime today) {
  final t = dateOnly(today);
  return switch (period) {
    InsightsPeriod.week => (
      from: t.subtract(Duration(days: t.weekday - DateTime.monday)),
      to: t.subtract(Duration(days: t.weekday - DateTime.monday - 7)),
    ),
    InsightsPeriod.month => (
      from: MonthKey.fromDate(t).firstDay,
      to: MonthKey.fromDate(t).next.firstDay,
    ),
    InsightsPeriod.year => (
      from: DateTime.utc(t.year),
      to: DateTime.utc(t.year + 1),
    ),
  };
}
