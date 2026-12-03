import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';

/// This phone's identity and settings (the single `local_profile` row).
@freezed
abstract class Profile with _$Profile {
  /// Creates a profile.
  const factory({
    required String householdId,
    @Default('A') String selfSlot,
    @Default('') String nameA,
    @Default('') String nameB,
    String? supabaseUserId,
    String? email,
    @Default(false) bool onboarded,
    @Default(true) bool faceIdLock,
    @Default(true) bool reminderEnabled,
    @Default('21:00') String reminderTime,
    @Default(true) bool reminderSkipIfLogged,
    @Default('UPI') String lastPaymentMode,
    String? sheetSpreadsheetId,
    DateTime? sheetLastSyncedAt,
    @Default(true) bool sheetAutoSync,
    @Default(false) bool sheetWifiOnly,
  }) = _Profile;
}
