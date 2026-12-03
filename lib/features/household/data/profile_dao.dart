import 'package:kharcha/core/database/app_database.dart';

/// Access to `local_profile`. Holds the single-row invariant.
class ProfileDao {
  /// Reads and writes through [_db].
  new(this._db);

  final AppDatabase _db;

  /// The one row, or null before first launch.
  Future<LocalProfileRow?> get() =>
      _db.select(_db.localProfile).getSingleOrNull();

  /// Emits the row on every change.
  Stream<LocalProfileRow?> watch() =>
      _db.select(_db.localProfile).watchSingleOrNull();

  /// Returns the row, inserting [newHouseholdId] as a default one if none.
  Future<LocalProfileRow> getOrCreate(String newHouseholdId) {
    return _db.transaction(() async {
      final existing = await get();
      if (existing != null) return existing;
      return await _db
          .into(_db.localProfile)
          .insertReturning(
            LocalProfileCompanion.insert(householdId: newHouseholdId),
          );
    });
  }

  /// Overwrites the existing row. Never inserts a second one.
  Future<void> replace(LocalProfileCompanion row) async {
    final changed = await _db.update(_db.localProfile).write(row);
    if (changed == 0) throw StateError('No local profile to update');
  }
}
