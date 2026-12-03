import 'package:clock/clock.dart';
import 'package:drift/drift.dart';
import 'package:kharcha/core/database/app_database.dart';

/// Most `sync_log` rows kept.
const kSyncLogCap = 200;

/// Ring buffer over the `sync_log` table. Writes counts and codes only, never
/// row contents.
class SyncLogger {
  new(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Appends one line and drops the oldest beyond [kSyncLogCap].
  Future<void> add({
    required String kind,
    required String outcome,
    required int pendingBefore,
    required int pendingAfter,
    String? errorCode,
  }) async {
    await _db.transaction(() async {
      await _db
          .into(_db.syncLog)
          .insert(
            SyncLogCompanion.insert(
              at: _clock.now().toUtc(),
              kind: kind,
              outcome: outcome,
              pendingBefore: pendingBefore,
              pendingAfter: pendingAfter,
              errorCode: Value(errorCode),
            ),
          );
      await _db.customUpdate(
        'DELETE FROM sync_log WHERE id NOT IN '
        '(SELECT id FROM sync_log ORDER BY id DESC LIMIT $kSyncLogCap)',
        updates: {_db.syncLog},
      );
    });
  }

  /// Newest first, at most [limit].
  Stream<List<SyncLogRow>> watchRecent({int limit = 50}) =>
      (_db.select(_db.syncLog)
            ..orderBy([(l) => OrderingTerm.desc(l.id)])
            ..limit(limit))
          .watch();
}
