import 'package:injectable/injectable.dart';

/// Whether sync may run: signed in and a household joined.
// ponytail: always false until sign-in (M3-T5) and household (M3-T11/T12)
// land; they replace this with a real check and nothing else changes.
@lazySingleton
class SyncAvailability {
  /// Creates the flag.
  new();

  /// True when a run may start.
  Future<bool> isAvailable() async => false;

  /// Emits whenever [isAvailable] may have changed (sign-in, sign-out, join).
  Stream<void> get changes => const Stream.empty();
}
