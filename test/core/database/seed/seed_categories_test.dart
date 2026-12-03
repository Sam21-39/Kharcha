import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/database/seed/seed_categories.dart';
import 'package:kharcha/core/database/synced_writer.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/features/categories/data/categories_dao.dart';
import 'package:kharcha/features/categories/data/categories_repository_impl.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';

void main() {
  late AppDatabase db;
  late SyncedWriter writer;
  late CategoriesRepositoryImpl repo;

  Future<bool> seed() => seedCategories(
    db: db,
    writer: writer,
    ids: IdGenerator(),
    householdId: 'h1',
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    writer = SyncedWriter(db);
    repo = CategoriesRepositoryImpl(db, CategoriesDao(db), writer);
  });
  tearDown(() => db.close());

  test('seeds 13 categories in the listed order with outbox rows', () async {
    expect(await seed(), isTrue);
    final cats = await repo.watchAll().first;
    expect(cats, hasLength(13));
    expect(cats.map((c) => c.sortOrder), List.generate(13, (i) => i + 1));
    expect(cats.first.name, 'Rent / Home EMI');
    expect(cats.first.shortName, 'Rent');
    expect(cats.first.icon, 'home');
    expect(cats.first.monthlyBudget.value, 1000000);
    expect(cats.last.name, 'Savings (SIP / FD / RD)');
    expect(cats.last.group, CategoryGroup.savings);
    expect(cats.every((c) => c.householdId == 'h1'), isTrue);
    expect(cats.map((c) => c.id).toSet(), hasLength(13));
    expect(await db.select(db.outbox).get(), hasLength(13));
  });

  test('budgets: known values, zero for the three undecided (Q5)', () async {
    await seed();
    final cats = await repo.watchAll().first;
    final budget = {
      for (final c in cats) c.shortName: c.monthlyBudget.value ~/ 100,
    };
    expect(budget['Family'], 0);
    expect(budget['Travel & gifts'], 0);
    expect(budget['Other'], 0);
    expect(budget['Loan'], 45000);
    expect(
      cats
          .where((c) => c.group != CategoryGroup.savings)
          .fold<int>(0, (a, c) => a + c.monthlyBudget.value ~/ 100),
      79000,
    );
  });

  test('second launch adds none', () async {
    await seed();
    expect(await seed(), isFalse);
    expect(await db.select(db.categories).get(), hasLength(13));
    expect(await db.select(db.outbox).get(), hasLength(13));
  });

  test('deleted seeds are not re-created', () async {
    await seed();
    final first = (await repo.watchAll().first).first;
    await writer.softDelete(db.categories, first.id);
    expect(await seed(), isFalse);
    expect(await repo.watchAll().first, hasLength(12));
  });

  test('upsert renames and keeps order', () async {
    await seed();
    final c = (await repo.watchAll().first).first;
    await repo.upsert(c.copyWith(name: 'Home loan'));
    final after = await repo.watchAll().first;
    expect(after.first.name, 'Home loan');
    expect(after.first.sortOrder, 1);
    expect(after, hasLength(13));
  });

  test('a failed seed leaves nothing', () async {
    await db.customStatement(
      'CREATE TRIGGER boom BEFORE INSERT ON outbox '
      'WHEN (SELECT count(*) FROM outbox) >= 5 '
      "BEGIN SELECT RAISE(ABORT, 'forced'); END",
    );
    await expectLater(seed(), throwsA(anything));
    expect(await db.select(db.categories).get(), isEmpty);
    expect(await db.select(db.outbox).get(), isEmpty);
  });
}
