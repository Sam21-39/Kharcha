/// Synced tables in the only order they may be pushed or pulled, so foreign
/// keys resolve: an entry never arrives before its category or rule.
const kSyncTables = ['categories', 'recurring_rules', 'entries'];

/// The server side of sync. Rows are snake_case JSON maps, as Postgres holds
/// them; nothing here knows Supabase.
abstract interface class SyncGateway {
  /// Upserts [rows] of [table] with last-write-wins on `client_modified_at`.
  /// A row the server already has newer is skipped, not an error.
  ///
  /// Throws [SyncNetworkException], [SyncAuthException] or, for a push,
  /// [SyncRejectedException].
  Future<PushResult> pushChanges(String table, List<Map<String, Object?>> rows);

  /// Rows of [table] in [householdId] ordered by `(server_updated_at, id)`,
  /// at most [limit]. Starts at `server_updated_at >= since`; with [afterId]
  /// it starts strictly after the row `(since, afterId)` instead, which pages
  /// through rows that share one timestamp.
  ///
  /// Throws [SyncNetworkException] or [SyncAuthException].
  Future<List<Map<String, Object?>>> pullSince(
    String table,
    String householdId, {
    required DateTime since,
    required int limit,
    String? afterId,
  });

  /// Emits when anything in [householdId] may have changed, and once when the
  /// subscription is up (changes made while it was down are not replayed). The
  /// event carries nothing; a pull is the truth. A failed subscription is an
  /// error event. One listener per call.
  Stream<void> changes(String householdId);
}

/// What `push_changes` reports: rows written, and rows skipped because the
/// server already had them newer (or they were duplicates).
class PushResult {
  const new(this.applied, this.skipped);

  final int applied;
  final int skipped;
}

/// Base of the errors the engine handles. Anything else is a bug and
/// propagates.
sealed class SyncException implements Exception {
  const new(this.message);

  final String message;

  @override
  String toString() => 'SyncException: $message';
}

/// The request did not reach the server or got no answer. Retry later.
final class SyncNetworkException extends SyncException {
  const new(super.message);
}

/// The session is gone or the server refused it. Retrying cannot help; the
/// user has to sign in again.
final class SyncAuthException extends SyncException {
  const new(super.message);
}

/// The server refused the whole batch for a reason retrying cannot fix
/// (`invalid_category`, `bad_rows`, `bad_clock`). The rows stay queued; the
/// error is for the user or the log, not for a backoff loop.
final class SyncRejectedException extends SyncException {
  const new(super.message);
}
