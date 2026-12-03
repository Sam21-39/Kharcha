import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/domain/split.dart';

part 'recurring_rule.freezed.dart';

/// What each generated entry looks like. Never a transfer.
@freezed
abstract class RecurringTemplate with _$RecurringTemplate {
  /// Creates a template.
  const factory({
    required Kind kind,
    required Paise amount,
    required Payer payer,
    String? categoryId,
    String? incomeSource,
    @Default(Split.both) Split split,
    String? paymentMode,
    String? note,
  }) = _RecurringTemplate;
}

/// "Every month on day [dayOfMonth]", from [startsOn] until [endsOn].
@freezed
abstract class RecurringRule with _$RecurringRule {
  /// Creates a rule. Dates are calendar dates at UTC midnight;
  /// [dayOfMonth] is 1 to 28 so every month has it.
  const factory({
    required String id,
    required String householdId,
    required RecurringTemplate template,
    required int dayOfMonth,
    required DateTime startsOn,
    DateTime? endsOn,

    /// Months in which nothing is generated.
    @Default(<MonthKey>[]) List<MonthKey> skippedMonths,
    @Default(false) bool paused,
  }) = _RecurringRule;
}
