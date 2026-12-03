import 'package:drift/drift.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/features/household/domain/profile.dart';

/// Row to domain.
Profile profileFromRow(LocalProfileRow r) => Profile(
  householdId: r.householdId,
  selfSlot: r.selfSlot,
  nameA: r.nameA,
  nameB: r.nameB,
  supabaseUserId: r.supabaseUserId,
  email: r.email,
  onboarded: r.onboarded,
  faceIdLock: r.faceIdLock,
  reminderEnabled: r.reminderEnabled,
  reminderTime: r.reminderTime,
  reminderSkipIfLogged: r.reminderSkipIfLogged,
  lastPaymentMode: r.lastPaymentMode,
  sheetSpreadsheetId: r.sheetSpreadsheetId,
  sheetLastSyncedAt: r.sheetLastSyncedAt,
  sheetAutoSync: r.sheetAutoSync,
  sheetWifiOnly: r.sheetWifiOnly,
);

/// Domain to row.
LocalProfileCompanion profileToCompanion(Profile p) => LocalProfileCompanion(
  householdId: Value(p.householdId),
  selfSlot: Value(p.selfSlot),
  nameA: Value(p.nameA),
  nameB: Value(p.nameB),
  supabaseUserId: Value(p.supabaseUserId),
  email: Value(p.email),
  onboarded: Value(p.onboarded),
  faceIdLock: Value(p.faceIdLock),
  reminderEnabled: Value(p.reminderEnabled),
  reminderTime: Value(p.reminderTime),
  reminderSkipIfLogged: Value(p.reminderSkipIfLogged),
  lastPaymentMode: Value(p.lastPaymentMode),
  sheetSpreadsheetId: Value(p.sheetSpreadsheetId),
  sheetLastSyncedAt: Value(p.sheetLastSyncedAt),
  sheetAutoSync: Value(p.sheetAutoSync),
  sheetWifiOnly: Value(p.sheetWifiOnly),
);
