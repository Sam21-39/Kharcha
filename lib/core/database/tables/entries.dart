// Drift column checks reference the column being declared.
// ignore_for_file: recursive_getters

import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

/// Synced. Mirrors Postgres `entries`. `occurred_on` is `YYYY-MM-DD` text.
@DataClassName('EntryRow')
@TableIndex(
  name: 'entries_household_month',
  columns: {#householdId, #occurredOn},
)
@TableIndex(name: 'entries_occurred_on', columns: {#occurredOn})
@TableIndex(name: 'entries_recurring_rule', columns: {#recurringRuleId})
class Entries extends Table {
  TextColumn get id => text()();
  TextColumn get householdId => text()();
  TextColumn get kind =>
      text().check(kind.isIn(const ['expense', 'income', 'transfer']))();
  IntColumn get amountPaise =>
      integer().check(amountPaise.isBiggerThanValue(0))();
  TextColumn get occurredOn => text()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get incomeSource => text().nullable()();
  TextColumn get payer => text().check(payer.isIn(const ['A', 'B', 'J']))();
  TextColumn get payee =>
      text().nullable().check(payee.isIn(const ['A', 'B']))();
  TextColumn get split => text()
      .withDefault(const Constant('both'))
      .check(split.isIn(const ['both', 'self']))();
  TextColumn get paymentMode => text().nullable()();
  TextColumn get note =>
      text().nullable().check(note.length.isSmallerOrEqualValue(200))();
  TextColumn get recurringRuleId => text().nullable()();
  TextColumn get source => text()
      .withDefault(const Constant('app'))
      .check(source.isIn(const ['app', 'recurring', 'csv', 'sheet']))();
  TextColumn get sheetRowKey => text().nullable()();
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
