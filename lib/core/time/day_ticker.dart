import 'dart:async';

import 'package:injectable/injectable.dart';

/// Says "the app is back in the foreground or the date changed": screens
/// that show today's date or this month listen and publish again.
/// `RecurringTrigger` fires it on resume and at midnight.
@lazySingleton
class DayTicker {
  final _ticks = StreamController<void>.broadcast();

  /// One event per resume or date change.
  Stream<void> get stream => _ticks.stream;

  /// Announces a tick.
  void fire() => _ticks.add(null);
}
