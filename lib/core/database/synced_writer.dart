import 'package:clock/clock.dart';
import 'package:drift/drift.dart';
import 'package:kharcha/core/database/app_database.dart';

/// The only way to write `entries`, `categories` or `recurring_rules`: the
/// row and its outbox entry commit in one transaction, or neither does.
class SyncedWriter {
  /// Writes through [_db].
  new(this._db);

  final AppDatabase _db;

  /// Inserts or updates [row], which must carry every required column, and
  /// stamps `client_modified_at` with the current time, or one microsecond
  /// past the row's previous stamp if the clock has not moved past it.
  /// [id] must be the row's own id.
  Future<void> upsert<T extends Table, D>(
    TableInfo<T, D> table,
    Insertable<D> row,
    String id,
  ) async {
    final values = row.toColumns(false);
    if ((values['id'] as Variable<Object>?)?.value != id) {
      throw ArgumentError.value(id, 'id', 'differs from the row id');
    }
    await _db.transaction(() async {
      final now = await _stamp(table, id);
      values['client_modified_at'] = Variable<DateTime>(now);
      await _db
          .into(table)
          .insertOnConflictUpdate(RawValuesInsertable<D>(values));
      await _enqueue(table, id, now);
    });
  }

  /// Sets `deleted_at` on live row [id]. A missing or already deleted id
  /// writes nothing, so it queues nothing.
  Future<void> softDelete<T extends Table, D>(
    TableInfo<T, D> table,
    String id,
  ) {
    return _db.transaction(() async {
      final now = await _stamp(table, id);
      final changed = await _db.customUpdate(
        'UPDATE ${table.actualTableName} '
        'SET deleted_at = ?1, client_modified_at = ?1 '
        'WHERE id = ?2 AND deleted_at IS NULL',
        variables: [Variable<DateTime>(now), Variable<String>(id)],
        updates: {table},
      );
      if (changed > 0) await _enqueue(table, id, now);
    });
  }

  /// Now, but strictly after the row's current stamp, so a clock that stands
  /// still or steps back cannot make a newer edit look older.
  Future<DateTime> _stamp(TableInfo<dynamic, dynamic> table, String id) async {
    final now = clock.now().toUtc();
    final prev = await _db
        .customSelect(
          'SELECT client_modified_at FROM ${table.actualTableName} '
          'WHERE id = ?1',
          variables: [Variable<String>(id)],
        )
        .map((r) => r.read<DateTime>('client_modified_at'))
        .getSingleOrNull();
    if (prev == null || now.isAfter(prev)) return now;
    return prev.toUtc().add(const Duration(microseconds: 1));
  }

  Future<void> _enqueue(
    TableInfo<dynamic, dynamic> table,
    String id,
    DateTime now,
  ) {
    return _db
        .into(_db.outbox)
        .insert(
          OutboxCompanion.insert(
            targetTable: table.actualTableName,
            rowId: id,
            queuedAt: now,
          ),
        );
  }
}
