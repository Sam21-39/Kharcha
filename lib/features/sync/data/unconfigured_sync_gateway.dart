import 'package:kharcha/features/sync/domain/sync_gateway.dart';

/// Stands in for the Supabase gateway until sign-in exists. `SyncAvailability`
/// is false meanwhile, so nothing calls it.
// ponytail: M3-T11 registers SupabaseSyncGateway instead.
class UnconfiguredSyncGateway implements SyncGateway {
  const new();

  @override
  Future<PushResult> pushChanges(
    String table,
    List<Map<String, Object?>> rows,
  ) => throw const SyncAuthException('not signed in');

  @override
  Future<List<Map<String, Object?>>> pullSince(
    String table,
    String householdId, {
    required DateTime since,
    required int limit,
    String? afterId,
  }) => throw const SyncAuthException('not signed in');

  @override
  Stream<void> changes(String householdId) => const Stream.empty();
}
