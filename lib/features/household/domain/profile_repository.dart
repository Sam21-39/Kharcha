import 'package:kharcha/features/household/domain/profile.dart';

/// Reads and writes the single local profile.
abstract class ProfileRepository {
  /// The profile, created with a fresh household id on first launch.
  Future<Profile> ensureProfile();

  /// Emits the profile on every change (nothing before it exists).
  Stream<Profile> watch();

  /// Overwrites the single stored profile with [profile].
  Future<void> save(Profile profile);
}
