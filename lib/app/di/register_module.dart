import 'package:clock/clock.dart';
import 'package:injectable/injectable.dart';

/// Third-party objects the container cannot build itself.
@module
abstract class RegisterModule {
  /// System clock: the only source of "now" in the app, so tests can fake time.
  @lazySingleton
  Clock get clock => const Clock();
}
