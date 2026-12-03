import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:kharcha/core/time/day_ticker.dart';

/// Runs the recurring generator when the app comes back to the foreground
/// and when the local date changes while it is open. The launch run is
/// [runNow], called by `bootstrap` after the seed.
class RecurringTrigger {
  /// Runs [_generate] on each trigger; [_clock] says when midnight is.
  /// [_ticker], when given, is fired on each resume and midnight.
  new(this._generate, this._clock, [this._ticker]);

  final Future<Object?> Function() _generate;
  final Clock _clock;
  final DayTicker? _ticker;

  AppLifecycleListener? _lifecycle;
  Timer? _midnight;

  /// Generates now. A failure is swallowed: the next trigger tries again, and
  /// a failed run must never stop the app from opening.
  Future<void> runNow() async {
    try {
      await _generate();
    } on Object {
      // Nothing was written (one transaction); retried on resume or midnight.
    }
  }

  /// Starts listening for resume and midnight.
  void start() {
    // The timer may have slept through midnight while suspended: re-arm from
    // the real time on resume.
    _lifecycle ??= AppLifecycleListener(onResume: _wake);
    _arm();
  }

  void _arm() {
    _midnight?.cancel();
    final now = _clock.now();
    // A few seconds past midnight, so the new date is certainly in force.
    final next = DateTime(now.year, now.month, now.day + 1, 0, 0, 5);
    _midnight = Timer(next.difference(now), _wake);
  }

  void _wake() {
    _ticker?.fire();
    unawaited(runNow());
    _arm();
  }

  /// Stops both triggers.
  void dispose() {
    _lifecycle?.dispose();
    _lifecycle = null;
    _midnight?.cancel();
  }
}
