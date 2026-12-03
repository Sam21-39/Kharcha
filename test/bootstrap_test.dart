import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/bootstrap.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';

import 'support/test_env.dart';

void main() {
  tearDown(tearDownEnv);

  test('first launch: profile, then 13 categories for its household', () async {
    await setUpEnv();
    final profile = await getIt<ProfileRepository>().ensureProfile();
    final cats = await getIt<CategoriesRepository>().watchAll().first;
    expect(cats, hasLength(13));
    expect(cats.every((c) => c.householdId == profile.householdId), isTrue);
  });

  test('second launch changes nothing', () async {
    await setUpEnv();
    final before = await getIt<ProfileRepository>().ensureProfile();
    await prepareLocalData();
    final after = await getIt<ProfileRepository>().ensureProfile();
    expect(after.householdId, before.householdId);
    final db = getIt<AppDatabase>();
    final count =
        await (db.selectOnly(db.categories)
              ..addColumns([db.categories.id.count()]))
            .map((r) => r.read(db.categories.id.count()))
            .getSingle();
    expect(count, 13);
  });
}
