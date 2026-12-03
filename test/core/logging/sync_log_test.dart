import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/logging/sync_log.dart';

void main() {
  late AppDatabase db;
  late SyncLogger log;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    log = SyncLogger(db, Clock.fixed(DateTime.utc(2026, 12, 3)));
  });
  tearDown(() => db.close());

  Future<void> add(int i) =>
      log.add(kind: 'sync', outcome: 'ok', pendingBefore: i, pendingAfter: 0);

  test('keeps the newest $kSyncLogCap rows', () async {
    for (var i = 0; i < kSyncLogCap + 5; i++) {
      await add(i);
    }
    final rows = await db.select(db.syncLog).get();
    expect(rows, hasLength(kSyncLogCap));
    expect(rows.map((r) => r.pendingBefore).reduce((a, b) => a < b ? a : b), 5);
  });

  test('watchRecent is newest first and carries the error code', () async {
    await add(1);
    await log.add(
      kind: 'sync',
      outcome: 'error',
      pendingBefore: 2,
      pendingAfter: 2,
      errorCode: 'StateError',
    );
    final rows = await log.watchRecent().first;
    expect(rows.map((r) => r.outcome), ['error', 'ok']);
    expect(rows.first.errorCode, 'StateError');
  });
}
