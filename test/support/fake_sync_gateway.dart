import 'dart:async';
import 'dart:convert';

import 'package:kharcha/features/sync/domain/sync_gateway.dart';

/// An in-memory "server": last-write-wins on `client_modified_at` with a
/// strict `<` like `push_changes`, and it stamps `server_updated_at` itself.
/// Rows cross the boundary as JSON text, so only JSON-safe values survive,
/// and timestamps come back as `+00:00` like Postgres sends them.
class FakeSyncGateway implements SyncGateway {
  /// Rows by table, then id.
  final Map<String, Map<String, Map<String, Object?>>> server = {
    for (final t in kSyncTables) t: {},
  };

  /// Every push, in order: table and row count.
  final pushes = <(String, int)>[];

  /// Every pull: table, `since`, `afterId`, `limit`.
  final pulls = <(String, DateTime, String?, int)>[];

  /// Thrown by the next calls, one per call, oldest first.
  final failures = <SyncException>[];

  /// Runs inside a push, after the request left and before the server applies
  /// it: where a test writes locally "during" the push.
  Future<void> Function(String table, List<Map<String, Object?>> rows)? onPush;

  /// When set, every stamp is this instant, so rows tie and a page boundary
  /// can only be crossed by id.
  DateTime? frozenServerTime;

  /// When set, pulls ignore the household filter, as a bug or a bad policy
  /// would.
  bool leakHouseholds = false;

  /// The server's clock for `bad_clock`.
  DateTime serverNow = DateTime.utc(2030);

  DateTime _clock = DateTime.utc(2030);
  final _nudges = StreamController<void>.broadcast();

  DateTime _stamp() => frozenServerTime ?? (_clock = _clock.add(_tick));
  static const _tick = Duration(seconds: 1);

  static String _wire(DateTime t) =>
      t.toUtc().toIso8601String().replaceFirst('Z', '+00:00');

  static Map<String, Object?> _copy(Map<String, Object?> row) =>
      jsonDecode(jsonEncode(row)) as Map<String, Object?>;

  void _maybeFail() {
    if (failures.isNotEmpty) throw failures.removeAt(0);
  }

  /// A row as another client would have written it, without a push.
  void seed(String table, Map<String, Object?> row) {
    final r = _copy(row)..['server_updated_at'] = _wire(_stamp());
    server[table]![r['id']! as String] = r;
  }

  @override
  Future<PushResult> pushChanges(
    String table,
    List<Map<String, Object?>> rows,
  ) async {
    _maybeFail();
    pushes.add((table, rows.length));
    final sent = [for (final r in rows) _copy(r)];
    // The `push_changes` contract: the same columns in every row, explicit
    // nulls, never `server_updated_at`, and no stamp over a day ahead.
    for (final r in sent) {
      if (r.containsKey('server_updated_at') ||
          r.keys.toSet().difference(sent.first.keys.toSet()).isNotEmpty ||
          sent.first.keys.toSet().difference(r.keys.toSet()).isNotEmpty) {
        throw StateError('push_changes: bad row shape ${r.keys}');
      }
      final stamp = DateTime.parse(r['client_modified_at']! as String);
      if (stamp.isAfter(serverNow.add(const Duration(days: 1)))) {
        throw const SyncRejectedException('bad_clock');
      }
    }
    await onPush?.call(table, rows);
    var applied = 0;
    for (final r in sent) {
      final id = r['id']! as String;
      final have = server[table]![id];
      final newer =
          have == null ||
          DateTime.parse(have['client_modified_at']! as String)
              .isBefore(DateTime.parse(r['client_modified_at']! as String));
      if (!newer) continue;
      applied++;
      server[table]![id] = {
        ...r,
        'modified_by': 'fake-user',
        'server_updated_at': _wire(_stamp()),
      };
    }
    _nudges.add(null);
    return PushResult(applied, sent.length - applied);
  }

  @override
  Future<List<Map<String, Object?>>> pullSince(
    String table,
    String householdId, {
    required DateTime since,
    required int limit,
    String? afterId,
  }) async {
    _maybeFail();
    pulls.add((table, since, afterId, limit));
    DateTime at(Map<String, Object?> r) =>
        DateTime.parse(r['server_updated_at']! as String);
    final rows =
        server[table]!.values.where((r) {
          if (!leakHouseholds && r['household_id'] != householdId) return false;
          final t = at(r);
          if (t.isBefore(since)) return false;
          return afterId == null ||
              t.isAfter(since) ||
              (r['id']! as String).compareTo(afterId) > 0;
        }).toList()..sort((a, b) {
          final c = at(a).compareTo(at(b));
          return c != 0
              ? c
              : (a['id']! as String).compareTo(b['id']! as String);
        });
    return [for (final r in rows.take(limit)) _copy(r)];
  }

  @override
  Stream<void> changes(String householdId) => _nudges.stream;
}
