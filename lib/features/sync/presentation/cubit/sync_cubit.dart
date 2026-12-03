import 'dart:async';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show BooleanExpressionOperators, OrderingTerm;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/logging/sync_log.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/recurring/domain/use_cases/generate_recurring.dart';
import 'package:kharcha/features/sync/data/sync_engine.dart';
import 'package:kharcha/features/sync/domain/sync_availability.dart';
import 'package:kharcha/features/sync/domain/sync_gateway.dart';
import 'package:kharcha/features/sync/presentation/cubit/sync_state.dart';

/// Runs the [SyncEngine] when something asks: app resume, 2 s after a local
/// write, a Realtime nudge, [refresh]. Only one run at a time; a request
/// during a run sets a flag and the run goes round once more. Does nothing
/// while [SyncAvailability] is false. Call [start] once.
///
// ponytail: no connectivity_plus dependency yet, so "network regained" is the
// backoff retry plus resume. Add the trigger if that proves too slow.
@lazySingleton
class SyncCubit extends Cubit<SyncState> {
  /// Creates the cubit.
  new(
    this._engine,
    this._gateway,
    this._availability,
    this._db,
    this._log,
    this._generate,
    this._clock,
    this._toasts,
  ) : super(const SyncState.idle());

  final SyncEngine _engine;
  final SyncGateway _gateway;
  final SyncAvailability _availability;
  final AppDatabase _db;
  final SyncLogger _log;
  final GenerateRecurring _generate;
  final Clock _clock;
  final ToastCubit _toasts;

  /// Quiet time after a local write before a run.
  @visibleForTesting
  Duration debounce = const Duration(seconds: 2);

  /// Wait before resubscribing to Realtime, for failure number `n`.
  @visibleForTesting
  Duration Function(int) resubscribeAfter = syncBackoff;

  /// Whether a backoff retry is waiting.
  @visibleForTesting
  bool get retryScheduled => _retry?.isActive ?? false;

  bool _active = false;
  bool _again = false;
  Future<void>? _running;
  int _failures = 0;
  bool _failing = false;
  int _subFailures = 0;
  DateTime? _lastSynced;
  Timer? _debounce;
  Timer? _retry;
  Timer? _resub;
  StreamSubscription<void>? _changes;
  StreamSubscription<void>? _availSub;
  StreamSubscription<int>? _outboxSub;
  AppLifecycleListener? _lifecycle;

  /// Starts the triggers. Cheap while sync is unavailable.
  Future<void> start() async {
    _lifecycle ??= AppLifecycleListener(onResume: _request);
    _outboxSub ??= _db
        .customSelect(
          'SELECT coalesce(max(seq), 0) AS n FROM outbox',
          readsFrom: {_db.outbox},
        )
        .map((r) => r.read<int>('n'))
        .watchSingle()
        .distinct()
        .listen((_) => _onWrite());
    _availSub ??= _availability.changes.listen((_) => _reevaluate());
    await _reevaluate();
  }

  Future<void> _reevaluate() async {
    final on = await _availability.isAvailable();
    if (isClosed || on == _active) return;
    _active = on;
    if (on) {
      await _subscribe();
      _request();
    } else {
      _stop();
      emit(const SyncState.idle());
    }
  }

  /// Sign-out or leaving the household: drop timers, the Realtime listener
  /// and the backoff loop; a run in flight finishes but starts no more.
  void _stop() {
    _active = false;
    _again = false;
    _failures = 0;
    _failing = false;
    _subFailures = 0;
    _debounce?.cancel();
    _retry?.cancel();
    _resub?.cancel();
    unawaited(_changes?.cancel());
    _changes = null;
  }

  /// Listens once; every event, the first included, asks for a run.
  Future<void> _subscribe() async {
    await _changes?.cancel();
    final household =
        (await _db.select(_db.localProfile).getSingleOrNull())?.householdId;
    if (household == null || !_active || isClosed) return;
    _changes = _gateway
        .changes(household)
        .listen(
          (_) {
            _subFailures = 0;
            _request();
          },
          onError: (Object _) {
            _resub?.cancel();
            _resub = Timer(resubscribeAfter(++_subFailures), () {
              if (_active) unawaited(_subscribe());
            });
          },
        );
  }

  void _onWrite() {
    if (!_active) return;
    _debounce?.cancel();
    _debounce = Timer(debounce, _request);
  }

  void _request() => unawaited(refresh());

  /// Runs a sync now, or after the current one. Completes when it has
  /// finished: awaitable from pull-to-refresh. A no-op while unavailable.
  Future<void> refresh() {
    if (!_active || isClosed) return Future.value();
    final running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    return _running = _drain();
  }

  Future<void> _drain() async {
    try {
      do {
        _again = false;
        _retry?.cancel();
        await _once();
      } while (_again && _active && !isClosed);
    } finally {
      _running = null;
    }
  }

  Future<int> _pending() async =>
      (await _db
              .customSelect(
                'SELECT count(*) AS n FROM outbox',
                readsFrom: {_db.outbox},
              )
              .getSingle())
          .read<int>('n');

  Future<void> _once() async {
    emit(SyncState.syncing(lastSyncedAt: _lastSynced));
    final before = await _pending();
    SyncOutcome? outcome;
    String? error;
    try {
      outcome = await _engine.sync();
    } on Object catch (e) {
      error = e.runtimeType.toString();
    }
    final after = await _pending();
    try {
      await _log.add(
        kind: 'sync',
        outcome: outcome?.name ?? 'error',
        pendingBefore: before,
        pendingAfter: after,
        errorCode: error,
      );
    } on Object {
      // The log is a convenience; a full disk must not break sync.
    }
    if (isClosed || !_active) return;
    switch (outcome) {
      case SyncOutcome.ok:
        _failures = 0;
        _failing = false;
        // After a pull, never before: the other phone may have the entry.
        try {
          await _generate();
        } on Object {
          // Retried on the next trigger; the generator is one transaction.
        }
        _lastSynced = _clock.now();
        emit(SyncState.ok(lastSyncedAt: _lastSynced!));
      case SyncOutcome.network:
        _failFirst('Couldn’t sync. Check your connection.', retry: true);
        emit(SyncState.offline(lastSyncedAt: _lastSynced));
        _retry = Timer(syncBackoff(++_failures), _request);
      case SyncOutcome.authExpired:
        _failFirst('Sign in again to keep syncing.');
        emit(const SyncState.authExpired());
      case SyncOutcome.rejected:
        _failFirst('Some changes couldn’t sync.', retry: true);
        emit(
          SyncState.stuck(
            count: after,
            oldestError: _engine.lastRejected ?? 'rejected',
          ),
        );
      case null:
        // A bug, not a condition: show it, keep the rows, try again later.
        _failFirst('Couldn’t sync. Try again.', retry: true);
        emit(SyncState.offline(lastSyncedAt: _lastSynced));
        _retry = Timer(syncBackoff(++_failures), _request);
    }
  }

  // One toast per streak of failures, not one per backoff retry.
  void _failFirst(String message, {bool retry = false}) {
    if (_failing) return;
    _failing = true;
    _toasts.show(
      Toast(
        message: message,
        kind: ToastKind.failed,
        actionLabel: retry ? 'Retry' : null,
        onAction: retry ? refresh : null,
      ),
    );
  }

  /// Outbox rows waiting, live.
  Stream<int> watchPending() => _db
      .customSelect('SELECT count(*) AS n FROM outbox', readsFrom: {_db.outbox})
      .map((r) => r.read<int>('n'))
      .watchSingle();

  /// Drops the oldest queued change (and any later ones to the same row) so
  /// the rest can go. The row itself stays on this phone; it reaches the
  /// other phone only when it is edited again. Then runs a sync.
  Future<void> dropStuck() async {
    final head =
        await (_db.select(_db.outbox)
              ..orderBy([(o) => OrderingTerm.asc(o.seq)])
              ..limit(1))
            .getSingleOrNull();
    if (head == null) return;
    await (_db.delete(_db.outbox)..where(
          (o) =>
              o.targetTable.equals(head.targetTable) &
              o.rowId.equals(head.rowId),
        ))
        .go();
    await refresh();
  }

  @override
  Future<void> close() async {
    _stop();
    _lifecycle?.dispose();
    _lifecycle = null;
    // Let a run in flight finish before the database can close under it.
    await _running?.catchError((Object _) {});
    await _outboxSub?.cancel();
    await _availSub?.cancel();
    await super.close();
  }
}
