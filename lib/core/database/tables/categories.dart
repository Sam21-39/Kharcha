// Drift column checks reference the column being declared.
// ignore_for_file: recursive_getters

import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

/// Synced. Mirrors Postgres `categories`.
@DataClassName('CategoryRow')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get householdId => text()();
  TextColumn get name => text()();
  TextColumn get shortName => text()();
  TextColumn get icon => text()();
  TextColumn get grp =>
      text().check(grp.isIn(const ['essential', 'lifestyle', 'savings']))();
  IntColumn get monthlyBudgetPaise => integer()
      .withDefault(const Constant(0))
      .check(monthlyBudgetPaise.isBiggerOrEqualValue(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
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
