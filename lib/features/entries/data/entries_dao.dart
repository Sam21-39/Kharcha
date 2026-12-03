import 'package:drift/drift.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/money/paise.dart';

/// Reads `entries`. Writes go through `SyncedWriter`.
class EntriesDao {
  /// Reads through [_db].
  new(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$EntriesTable, EntryRow> _live() =>
      _db.select(_db.entries)..where((e) => e.deletedAt.isNull());

  /// Live rows with `from <= occurred_on < to` (ISO dates), newest first.
  /// One household lives in one local file, so no household filter is needed;
  /// the `entries_occurred_on` index serves the range instead.
  Stream<List<EntryRow>> watchRange(String from, String to) {
    return (_live()
          ..where((e) => e.occurredOn.isBiggerOrEqualValue(from))
          ..where((e) => e.occurredOn.isSmallerThanValue(to))
          ..orderBy(_newestFirst))
        .watch();
  }

  /// Every live row, newest first.
  Stream<List<EntryRow>> watchAll() => (_live()..orderBy(_newestFirst)).watch();

  /// One live row.
  Stream<EntryRow?> watchById(String id) =>
      (_live()..where((e) => e.id.equals(id))).watchSingleOrNull();

  /// Any row, deleted or not.
  Future<EntryRow?> getAny(String id) => (_db.select(
    _db.entries,
  )..where((e) => e.id.equals(id))).getSingleOrNull();

  /// Live rows whose note contains [query] (any case, wildcards literal) or
  /// whose amount is [paise].
  Stream<List<EntryRow>> search(String query, Paise? paise) {
    if (query.trim().isEmpty) return Stream.value(const []);
    final escaped = query.replaceAllMapped(
      RegExp(r'[\\%_]'),
      (m) => '\\${m[0]}',
    );
    return (_live()
          ..where(
            (e) =>
                e.note.like('%$escaped%', escapeChar: r'\') |
                (paise == null
                    ? const Constant(false)
                    : e.amountPaise.equals(paise.value)),
          )
          ..orderBy(_newestFirst))
        .watch();
  }

  static final List<OrderClauseGenerator<$EntriesTable>> _newestFirst = [
    (e) => OrderingTerm.desc(e.occurredOn),
    (e) => OrderingTerm.desc(e.id),
  ];
}
