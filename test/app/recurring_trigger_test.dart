import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/recurring_trigger.dart';
import 'package:kharcha/core/time/day_ticker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('runs at launch, again after midnight, each night', () {
    fakeAsync((async) {
      var runs = 0;
      final trigger = RecurringTrigger(
        () async => runs++,
        async.getClock(DateTime(2026, 12, 3, 23, 59)),
      )..start();
      addTearDown(trigger.dispose);
      expect(runs, 0, reason: 'start only arms; launch is runNow');
      async.elapse(const Duration(seconds: 30));
      expect(runs, 0);
      async.elapse(const Duration(minutes: 1));
      expect(runs, 1, reason: 'the date changed while open');
      async.elapse(const Duration(hours: 24));
      expect(runs, 2);
    });
  });

  test('runNow runs once and swallows a failure', () async {
    var runs = 0;
    final ok = RecurringTrigger(() async => runs++, const Clock());
    await ok.runNow();
    expect(runs, 1);
    final bad = RecurringTrigger(
      () async => throw StateError('disk'),
      const Clock(),
    );
    await bad.runNow();
  });

  testWidgets('runs when the app comes back to the foreground', (t) async {
    var runs = 0;
    final trigger = RecurringTrigger(() async => runs++, const Clock())
      ..start();
    addTearDown(trigger.dispose);
    final binding = t.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(runs, 0);
    binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    expect(runs, 1);
  });

  testWidgets('resume re-arms midnight from the real time', (t) async {
    var runs = 0;
    var now = DateTime(2026, 12, 3, 10);
    final trigger = RecurringTrigger(() async => runs++, Clock(() => now))
      ..start();
    addTearDown(trigger.dispose);
    // Suspended: the wall clock moved on, the timer did not.
    now = DateTime(2026, 12, 3, 23);
    t.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    expect(runs, 1);
    // One hour and a few seconds later it is past midnight.
    await t.pump(const Duration(hours: 1, seconds: 6));
    expect(runs, 2, reason: 'midnight run, from the re-armed timer');
  });

  test('resume and midnight fire the day ticker', () {
    fakeAsync((async) {
      final ticker = DayTicker();
      var ticks = 0;
      ticker.stream.listen((_) => ticks++);
      RecurringTrigger(
        () async => 0,
        async.getClock(DateTime(2026, 12, 3, 23, 59)),
        ticker,
      ).start();
      async.elapse(const Duration(minutes: 2));
      expect(ticks, 1);
    });
  });
}
