import 'package:drift/drift.dart';
import 'package:kharcha/core/database/app_database.dart';

/// Reads `categories`. Writes go through `SyncedWriter`.
class CategoriesDao {
  /// Reads through [_db].
  new(this._db);

  final AppDatabase _db;

  /// Live rows in display order; with [includeDeleted], deleted ones too.
  Stream<List<CategoryRow>> watchAll({bool includeDeleted = false}) {
    return (_db.select(_db.categories)
          ..where(
            (c) => includeDeleted ? const Constant(true) : c.deletedAt.isNull(),
          )
          ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
        .watch();
  }

  /// The live row [id], or null when missing or deleted.
  Future<CategoryRow?> liveById(String id) => (_db.select(
    _db.categories,
  )..where((c) => c.id.equals(id) & c.deletedAt.isNull())).getSingleOrNull();
}
