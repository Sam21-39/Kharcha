import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;
import 'package:kharcha/features/sync/domain/sync_gateway.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [SyncGateway] over the Supabase client: `push_changes` RPC for writes,
/// PostgREST selects for pulls, Realtime `postgres_changes` for nudges.
class SupabaseSyncGateway implements SyncGateway {
  new(this._client);

  final SupabaseClient _client;

  @override
  Future<PushResult> pushChanges(
    String table,
    List<Map<String, Object?>> rows,
  ) {
    return _guard(() async {
      final res = await _client.rpc<Object>(
        'push_changes',
        params: {'p_table': table, 'p_rows': rows},
      );
      if (res is! Map || res['applied'] is! num || res['skipped'] is! num) {
        throw FormatException('push_changes: bad result $res');
      }
      return PushResult(
        (res['applied'] as num).toInt(),
        (res['skipped'] as num).toInt(),
      );
    });
  }

  @override
  Future<List<Map<String, Object?>>> pullSince(
    String table,
    String householdId, {
    required DateTime since,
    required int limit,
    String? afterId,
  }) {
    return _guard(() async {
      final base = _client.from(table).select().eq('household_id', householdId);
      final filtered = afterId == null
          ? base.gte('server_updated_at', since.toUtc().toIso8601String())
          : base.or(pullAfterFilter(since, afterId));
      final data = await filtered
          .order('server_updated_at')
          .order('id')
          .limit(limit);
      return [for (final r in data) Map<String, Object?>.from(r)];
    });
  }

  /// One channel per call, held until the single listener cancels.
  @override
  Stream<void> changes(String householdId) {
    late final StreamController<void> out;
    RealtimeChannel? channel;
    out = StreamController<void>(
      onListen: () {
        var ch = _client.channel('household-$householdId');
        for (final table in kSyncTables) {
          ch = ch.onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: table,
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'household_id',
              value: householdId,
            ),
            callback: (_) => out.add(null),
          );
        }
        channel = ch
          ..subscribe((status, error) {
            if (out.isClosed) return;
            switch (status) {
              case RealtimeSubscribeStatus.subscribed:
                out.add(null);
              case RealtimeSubscribeStatus.channelError ||
                  RealtimeSubscribeStatus.timedOut:
                out.addError(
                  SyncNetworkException('realtime ${status.name}: $error'),
                );
              case RealtimeSubscribeStatus.closed:
            }
          });
      },
      onCancel: () async {
        final ch = channel;
        if (ch != null) await _client.removeChannel(ch);
      },
    );
    return out.stream;
  }

  /// Runs [call]. An expired JWT refreshes the session once and retries.
  Future<T> _guard<T>(Future<T> Function() call, {bool refresh = true}) async {
    try {
      return await call();
    } on Exception catch (e) {
      if (refresh && e is PostgrestException && e.code == 'PGRST301') {
        try {
          await _client.auth.refreshSession();
        } on Exception catch (r) {
          throw classifySyncError(r) ?? r;
        }
        return await _guard(call, refresh: false);
      }
      throw classifySyncError(e) ?? e;
    }
  }
}

/// The `or` filter for the page after row `(since, afterId)`. Timestamps are
/// quoted: they hold `:` and `+`, which PostgREST would misread.
@visibleForTesting
String pullAfterFilter(DateTime since, String afterId) {
  final ts = since.toUtc().toIso8601String();
  return 'server_updated_at.gt."$ts",'
      'and(server_updated_at.eq."$ts",id.gt.$afterId)';
}

/// Maps a client error to what the engine handles, or null when it is none of
/// them. A refused session (`forbidden`, a bad JWT) is [SyncAuthException]; a
/// batch the server rejected whole (`invalid_category`, `bad_rows`,
/// `bad_clock`, or Postgres class 22/23 data errors) is
/// [SyncRejectedException]; a failed or silent transport (socket, timeout,
/// HTTP client, PostgREST 5xx or `PGRST000-003`) is [SyncNetworkException];
/// any other non-Postgres exception (a bad response body) is rejected; any
/// other Postgres error is null and propagates.
@visibleForTesting
SyncException? classifySyncError(Object error) {
  if (error is SyncException) return error;
  if (error is AuthRetryableFetchException) {
    return SyncNetworkException(error.message);
  }
  if (error is AuthException) return SyncAuthException(error.message);
  if (error is PostgrestException) {
    final code = error.code ?? '';
    final refused =
        error.message.contains('forbidden') ||
        const {'42501', 'PGRST301', 'PGRST303', '401', '403'}.contains(code);
    if (refused) return SyncAuthException(error.message);
    if (code.startsWith('22') ||
        code.startsWith('23') ||
        _rejections.any(error.message.contains)) {
      return SyncRejectedException(error.message);
    }
    if (RegExp(r'^5\d\d$|^PGRST00[0-3]$').hasMatch(code)) {
      return SyncNetworkException(error.message);
    }
    return null;
  }
  if (error is SocketException ||
      error is TimeoutException ||
      error is http.ClientException) {
    return SyncNetworkException('$error');
  }
  if (error is Exception) return SyncRejectedException('$error');
  return null;
}

const _rejections = ['invalid_category', 'bad_rows', 'bad_clock'];
