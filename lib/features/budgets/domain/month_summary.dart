import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/budgets/domain/month_status.dart';

part 'month_summary.freezed.dart';

/// The numbers on Home for one month.
@freezed
abstract class MonthSummary with _$MonthSummary {
  /// Creates a summary.
  const factory({
    required Paise spent,
    required Paise saved,
    required Paise income,
    required Paise left,
    required Paise okPerDay,
    required MonthStatus status,
  }) = _MonthSummary;
}
