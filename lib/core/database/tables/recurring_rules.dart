// Drift column checks reference the column being declared.
// ignore_for_file: recursive_getters

import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

/// Synced. Mirrors Postgres `recurring_rules`. `template` and
/// `skipped_months` hold JSON text.
@DataClassName('RecurringRuleRow')
class RecurringRules extends Table {
  TextColumn get id => text()();
  TextColumn get householdId => text()();
  TextColumn get template => text()();
  IntColumn get dayOfMonth =>
      integer().check(dayOfMonth.isBetweenValues(1, 28))();
  TextColumn get startsOn => text()();
  TextColumn get endsOn => text().nullable()();
  TextColumn get skippedMonths => text().withDefault(const Constant('[]'))();
  BoolColumn get paused => boolean().withDefault(const Constant(false))();
  // SyncedWriter overwrites this on every write; the default only lets
  // companions omit it.
  DateTimeColumn get clientModifiedAt =>
      dateTime().clientDefault(() => clock.now().toUtc())();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();
  TextColumn get modifiedBy => text().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
