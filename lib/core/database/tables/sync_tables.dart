import 'package:drift/drift.dart';

/// Pending local writes, one row per write, drained by the sync engine.
@DataClassName('OutboxRow')
// The sync engine looks pending writes up by row.
@TableIndex(name: 'outbox_table_row', columns: {#targetTable, #rowId})
class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get targetTable => text().named('table_name')();
  TextColumn get rowId => text()();
  DateTimeColumn get queuedAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
}

/// Per-table pull cursor.
@DataClassName('SyncStateRow')
class SyncState extends Table {
  TextColumn get targetTable => text().named('table_name')();
  DateTimeColumn get lastPulledServerTime => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {targetTable};
}

/// One line per sync run, newest last; capped by `SyncLogger`. Counts and
/// codes only: never row contents, which are personal data.
@DataClassName('SyncLogRow')
class SyncLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime()();

  /// `sync`, `push` or `pull`.
  TextColumn get kind => text()();

  /// A `SyncOutcome` name, or `error` for an unexpected throw.
  TextColumn get outcome => text()();

  /// Outbox rows waiting before and after the run.
  IntColumn get pendingBefore => integer()();
  IntColumn get pendingAfter => integer()();

  /// Exception type for `error`, else null.
  TextColumn get errorCode => text().nullable()();
}
