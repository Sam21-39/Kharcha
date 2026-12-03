import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';
import 'package:kharcha/features/insights/domain/insights_period.dart';
import 'package:kharcha/features/insights/domain/use_cases/insights_queries.dart';

part 'insights_state.freezed.dart';

/// What Insights shows.
@freezed
abstract class InsightsState with _$InsightsState {
  /// Creates a state.
  const factory({
    @Default(false) bool loaded,
    @Default(InsightsPeriod.month) InsightsPeriod period,
    MonthKey? month,

    /// Dates [period] covers.
    DateRange? range,

    /// Spent in [period].
    @Default(Paise.zero) Paise total,
    @Default(<CategorySlice>[]) List<CategorySlice> breakdown,

    /// Income and spent for the last four months, whatever the [period].
    @Default((months: <MonthTotals>[], trackingBegan: null)) Trend trend,
    @Default(<PayerShare>[]) List<PayerShare> whoPaid,
    @Default(PayerNames(nameA: '', nameB: '')) PayerNames names,
  }) = _InsightsState;
}
