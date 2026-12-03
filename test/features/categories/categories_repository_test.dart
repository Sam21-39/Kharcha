import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/database/synced_writer.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/categories/data/categories_dao.dart';
import 'package:kharcha/features/categories/data/categories_repository_impl.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';

Category cat(String id) => Category(
  id: id,
  householdId: 'h',
  name: id,
  shortName: id,
  icon: 'home',
  group: CategoryGroup.savings,
  monthlyBudget: const Paise(500000),
  sortOrder: 0,
);

void main() {
  late AppDatabase db;
  late CategoriesRepositoryImpl repo;
  late SyncedWriter writer;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    writer = SyncedWriter(db);
    repo = CategoriesRepositoryImpl(db, CategoriesDao(db), writer);
  });
  tearDown(() => db.close());

  test(
    'deleted categories come back only on request, flagged archived',
    () async {
      await repo.upsert(cat('live'));
      await repo.upsert(cat('gone'));
      await writer.softDelete(db.categories, 'gone');

      final live = await repo.watchAll().first;
      expect(live.map((c) => c.id), ['live']);
      expect(live.single.archived, isFalse);

      final all = await repo.watchAll(includeDeleted: true).first;
      expect(all.map((c) => c.id).toSet(), {'live', 'gone'});
      expect(all.firstWhere((c) => c.id == 'gone').archived, isTrue);
      expect(all.firstWhere((c) => c.id == 'live').archived, isFalse);
    },
  );

  test('upsertAll writes every row and outbox entry, or none', () async {
    await repo.upsertAll([cat('a'), cat('b')]);
    expect((await repo.watchAll().first).map((c) => c.id).toSet(), {'a', 'b'});
    expect(await db.select(db.outbox).get(), hasLength(2));

    // A negative budget breaks the table's check: the second write throws
    // after the first has been written, and both roll back.
    await expectLater(
      repo.upsertAll([
        cat('a').copyWith(name: 'renamed'),
        cat('c').copyWith(monthlyBudget: const Paise(-1)),
      ]),
      throwsA(anything),
    );
    final all = await repo.watchAll().first;
    expect(all.map((c) => c.id).toSet(), {'a', 'b'});
    expect(all.firstWhere((c) => c.id == 'a').name, 'a');
    expect(await db.select(db.outbox).get(), hasLength(2));
  });
}
