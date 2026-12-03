import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/household/domain/profile.dart';

part 'settings_state.freezed.dart';

/// What Settings shows.
@freezed
sealed class SettingsState with _$SettingsState {
  /// Before the profile and categories arrive.
  const factory loading() = SettingsLoading;

  /// The profile plus the figures on the Money rows.
  const factory ready({
    required Profile profile,

    /// Monthly spending budget (Needs and Wants, not archived).
    required Paise budgetTotal,

    /// Categories that are not archived.
    required int categoryCount,

    /// Recurring rules that are not deleted, paused ones included.
    required int recurringCount,
  }) = SettingsReady;
}
