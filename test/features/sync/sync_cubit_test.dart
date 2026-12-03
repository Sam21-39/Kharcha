import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/logging/sync_log.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/recurring/domain/use_cases/generate_recurring.dart';
import 'package:kharcha/features/sync/domain/sync_availability.dart';
import 'package:kharcha/features/sync/domain/sync_gateway.dart';
import 'package:kharcha/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:kharcha/features/sync/presentation/cubit/sync_state.dart';

import '../../support/fake_sync_gateway.dart';
import '../../support/sync_device.dart';
import '../../support/sync_rows.dart';

class _Avail extends SyncAvailability {
  new();
  bool on = false;
  final _c = StreamController<void>.broadcast();

  @override
  Future<bool> isAvailable() async => on;

  @override
  Stream<void> get changes => _c.stream;

  void set({required bool value}) {
    on = value;
    _c.add(null);
  }
}

class _Gen extends GenerateRecurring {
  new(SyncDevice d)
    : super(d.rules, d.entries, IdGenerator(), Clock.fixed(DateTime.utc(2027)));
  int calls = 0;

  @override
  Future<int> call() async {
    calls++;
    return 0;
  }
}

Future<void> until(bool Function() ok) async {
  for (var i = 0; i < 300 && !ok(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  expect(ok(), isTrue, reason: 'timed out');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeSyncGateway server;
  late SyncDevice d;
  late _Avail avail;
  late _Gen gen;
  late ToastCubit toasts;
  late SyncCubit cubit;

  setUp(() async {
    server = FakeSyncGateway();
    d = SyncDevice(server);
    await d.init();
    avail = _Avail();
    gen = _Gen(d);
    toasts = ToastCubit();
    cubit = SyncCubit(
      d.engine,
      server,
      avail,
      d.db,
      SyncLogger(d.db, Clock.fixed(DateTime.utc(2027))),
      gen,
      Clock.fixed(DateTime.utc(2027)),
      toasts,
    )..debounce = const Duration(milliseconds: 30);
  });
  tearDown(() async {
    await cubit.close();
    await toasts.close();
    await d.close();
  });

  Future<void> write(String id) =>
      d.writer.upsert(d.db.entries, entryRow(id), id);

  test('does nothing while sync is unavailable', () async {
    await cubit.start();
    await write('e1');
    await cubit.refresh();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(server.pushes, isEmpty);
    expect(cubit.state, const SyncState.idle());
    expect(gen.calls, 0);
  });

  test(
    'becoming available syncs, then generates recurring after the pull',
    () async {
      await write('e1');
      await cubit.start();
      avail.set(value: true);
      await until(() => cubit.state is SyncOk);
      expect(server.server['entries'], contains('e1'));
      expect(gen.calls, greaterThan(0));
      expect(await d.outbox(), isEmpty);
    },
  );

  test('a debounced local write pushes without a refresh call', () async {
    avail.on = true;
    await cubit.start();
    await until(() => cubit.state is SyncOk);
    await write('e2');
    await until(() => server.server['entries']!.containsKey('e2'));
  });

  test('a realtime nudge pulls', () async {
    avail.on = true;
    await cubit.start();
    await until(() => cubit.state is SyncOk);
    final other = SyncDevice(server);
    await other.init();
    addTearDown(other.close);
    await other.writer.upsert(other.db.entries, entryRow('r1'), 'r1');
    await other.engine.sync(); // its push nudges the shared stream
    var got = false;
    for (var i = 0; i < 300 && !got; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      got = (await d.db.select(d.db.entries).get()).any((e) => e.id == 'r1');
    }
    expect(got, isTrue);
  });

  test('requests during a run collapse into one more run', () async {
    avail.on = true;
    await cubit.start();
    await until(() => cubit.state is SyncOk);
    final before = (await d.db.select(d.db.syncLog).get()).length;
    final f = [cubit.refresh(), cubit.refresh(), cubit.refresh()];
    await Future.wait(f);
    final after = (await d.db.select(d.db.syncLog).get()).length;
    expect(after - before, 2);
  });

  test(
    'network failure: offline, toast with Retry, retry timer; close stops it',
    () async {
      avail.on = true;
      await write('e3');
      server.failures.add(const SyncNetworkException('down'));
      await cubit.start();
      await until(() => cubit.state is SyncOffline);
      expect(toasts.state?.actionLabel, 'Retry');
      expect(cubit.retryScheduled, isTrue);
      await cubit.close();
      expect(cubit.retryScheduled, isFalse);
    },
  );

  test('auth expired stops retrying', () async {
    avail.on = true;
    await write('e4');
    server.failures.add(const SyncAuthException('gone'));
    await cubit.start();
    await until(() => cubit.state is SyncAuthExpired);
    expect(cubit.retryScheduled, isFalse);
  });

  test(
    'rejected: stuck with count and the server reason; drop clears it',
    () async {
      avail.on = true;
      await write('e5');
      server.failures.add(const SyncRejectedException('invalid_category'));
      await cubit.start();
      await until(() => cubit.state is SyncStuck);
      expect(
        cubit.state,
        const SyncState.stuck(count: 1, oldestError: 'invalid_category'),
      );
      await cubit.dropStuck();
      expect(await d.outbox(), isEmpty);
    },
  );

  test('signing out cancels timers and goes idle', () async {
    avail.on = true;
    await write('e6');
    server.failures.add(const SyncNetworkException('down'));
    await cubit.start();
    await until(() => cubit.retryScheduled);
    avail.set(value: false);
    await until(() => cubit.state is SyncIdle);
    expect(cubit.retryScheduled, isFalse);
  });
}
