import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_state.freezed.dart';

/// Where phone-to-phone sync stands.
@freezed
sealed class SyncState with _$SyncState {
  /// Sync is off (not signed in or no household), or nothing ran yet.
  const factory idle() = SyncIdle;

  /// A run is in progress.
  const factory syncing({DateTime? lastSyncedAt}) = SyncSyncing;

  /// The last run finished cleanly.
  const factory ok({required DateTime lastSyncedAt}) = SyncOk;

  /// No network; a retry is scheduled.
  const factory offline({DateTime? lastSyncedAt}) = SyncOffline;

  /// The session is gone; the user must sign in again.
  const factory authExpired() = SyncAuthExpired;

  /// The server refuses the queued rows. [count] rows wait; [oldestError] is
  /// the server's reason.
  const factory stuck({required int count, required String oldestError}) =
      SyncStuck;
}
