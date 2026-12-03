import 'package:drift/drift.dart';
import 'package:kharcha/core/database/app_database.dart';

/// Reads `recurring_rules`. Writes go through `SyncedWriter`.
class RecurringDao {
  /// Reads through [_db].
  new(this._db);

  final AppDatabase _db;

  /// Live rows by day of month, then id.
  Stream<List<RecurringRuleRow>> watchLive() {
    return (_db.select(_db.recurringRules)
          ..where((r) => r.deletedAt.isNull())
          ..orderBy([
            (r) => OrderingTerm.asc(r.dayOfMonth),
            (r) => OrderingTerm.asc(r.id),
          ]))
        .watch();
  }

  /// Any row, deleted or not.
  Future<RecurringRuleRow?> getAny(String id) => (_db.select(
    _db.recurringRules,
  )..where((r) => r.id.equals(id))).getSingleOrNull();
}
