// Drift column checks reference the column being declared.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

/// Single row (enforced by `ProfileDao`): who this phone is and its settings.
@DataClassName('LocalProfileRow')
class LocalProfile extends Table {
  TextColumn get householdId => text()();
  TextColumn get selfSlot => text()
      .withDefault(const Constant('A'))
      .check(selfSlot.isIn(const ['A', 'B']))();
  TextColumn get nameA => text().withDefault(const Constant(''))();
  TextColumn get nameB => text().withDefault(const Constant(''))();
  TextColumn get supabaseUserId => text().nullable()();
  TextColumn get email => text().nullable()();
  BoolColumn get onboarded => boolean().withDefault(const Constant(false))();
  BoolColumn get faceIdLock => boolean().withDefault(const Constant(true))();
  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get reminderTime => text().withDefault(const Constant('21:00'))();
  BoolColumn get reminderSkipIfLogged =>
      boolean().withDefault(const Constant(true))();
  TextColumn get lastPaymentMode => text().withDefault(const Constant('UPI'))();
  TextColumn get sheetSpreadsheetId => text().nullable()();
  DateTimeColumn get sheetLastSyncedAt => dateTime().nullable()();
  BoolColumn get sheetAutoSync => boolean().withDefault(const Constant(true))();
  BoolColumn get sheetWifiOnly =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {householdId};
}
