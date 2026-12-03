import 'package:freezed_annotation/freezed_annotation.dart';

part 'household_state.freezed.dart';

/// The two names being edited.
@freezed
abstract class HouseholdState with _$HouseholdState {
  /// Creates a state. Names are as typed.
  const factory({
    @Default(false) bool loaded,
    @Default('') String nameA,
    @Default('') String nameB,
  }) = _HouseholdState;
}

/// Rules for [HouseholdState].
extension HouseholdValid on HouseholdState {
  /// Both names filled in (after trimming) and different, so a payer is never
  /// "Person A" and two people never share a badge or a CSV name.
  bool get valid {
    final a = nameA.trim();
    final b = nameB.trim();
    return a.isNotEmpty && b.isNotEmpty && a.toLowerCase() != b.toLowerCase();
  }

  /// Why [valid] is false, for a helper line; null when valid or not loaded.
  String? get problem {
    final a = nameA.trim();
    final b = nameB.trim();
    if (loaded && (a.isEmpty || b.isEmpty)) return 'Fill in both names.';
    if (a.isNotEmpty && a.toLowerCase() == b.toLowerCase()) {
      return 'Use two different names so entries show who paid.';
    }
    return null;
  }
}
