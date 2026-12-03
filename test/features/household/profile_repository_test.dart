import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/features/household/data/profile_dao.dart';
import 'package:kharcha/features/household/data/profile_repository_impl.dart';

void main() {
  late AppDatabase db;
  late ProfileRepositoryImpl repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ProfileRepositoryImpl(ProfileDao(db), IdGenerator());
  });
  tearDown(() => db.close());

  test('first launch creates a household id with defaults', () async {
    final p = await repo.ensureProfile();
    expect(p.householdId, hasLength(36));
    expect(p.onboarded, isFalse);
    expect(
      (p.selfSlot, p.reminderTime, p.lastPaymentMode),
      ('A', '21:00', 'UPI'),
    );
    expect(
      (p.faceIdLock, p.sheetAutoSync, p.sheetWifiOnly),
      (true, true, false),
    );
  });

  test('single row invariant: repeat calls keep one row and one id', () async {
    final first = await repo.ensureProfile();
    final second = await repo.ensureProfile();
    await Future.wait([repo.ensureProfile(), repo.ensureProfile()]);
    expect(second.householdId, first.householdId);
    expect(await db.select(db.localProfile).get(), hasLength(1));
  });

  test('save overwrites the one row and watch emits it', () async {
    final p = await repo.ensureProfile();
    final emitted = expectLater(
      repo.watch().map((x) => x.nameA),
      emitsThrough('Sumit'),
    );
    await repo.save(
      p.copyWith(nameA: 'Sumit', onboarded: true, email: 'a@b.c'),
    );
    await emitted;
    final again = await repo.ensureProfile();
    expect(
      (again.nameA, again.onboarded, again.email),
      ('Sumit', true, 'a@b.c'),
    );
    expect(await db.select(db.localProfile).get(), hasLength(1));
  });

  test('save before ensureProfile fails instead of inserting', () async {
    final p = await repo.ensureProfile();
    await db.delete(db.localProfile).go();
    await expectLater(repo.save(p), throwsStateError);
    expect(await db.select(db.localProfile).get(), isEmpty);
  });
}
