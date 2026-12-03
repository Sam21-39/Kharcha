import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/budgets/domain/budget_banner.dart';
import 'package:kharcha/features/budgets/presentation/cubit/budgets_cubit.dart';
import 'package:kharcha/features/budgets/presentation/cubit/budgets_state.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/categories/domain/category.dart';

import '../../support/test_env.dart';

class _Failing implements CategoriesRepository {
  new(this.inner);

  final CategoriesRepository inner;

  @override
  Stream<List<Category>> watchAll({bool includeDeleted = false}) =>
      inner.watchAll(includeDeleted: includeDeleted);

  @override
  Future<void> upsert(Category category) => inner.upsert(category);

  @override
  Future<void> upsertAll(List<Category> categories) =>
      throw StateError('disk full');

  @override
  Future<void> setBudgets(Map<String, Paise> budgets) =>
      throw StateError('disk full');
}

void main() {
  late BudgetsCubit cubit;

  setUp(() async {
    await setUpEnv(nameA: 'Sumit', nameB: 'Sweta');
    cubit = getIt<BudgetsCubit>();
  });
  tearDown(() async {
    await cubit.close();
    await tearDownEnv();
  });

  test(
    'list: spend per category, zero included; no banner when quiet',
    () async {
      final groceries = await seeded('Groceries');
      await entriesRepo.create(
        expense('a', categoryId: groceries.id, rupees: 3200),
      );
      cubit.start();
      final s = await cubit.stream.firstWhere(
        (s) => s.lines.any((l) => l.spent > Paise.zero),
      );
      expect(s.lines, hasLength(13));
      expect(
        s.lines.firstWhere((l) => l.category.id == groceries.id).spent,
        Paise.fromRupees(3200),
      );
      expect(s.spendTotal, Paise.fromRupees(79000));
      expect(s.savingsTotal, Paise.fromRupees(8000));
      expect(s.banner, isNull);
    },
  );

  test('HomeOver data: the banner names the worst category', () async {
    final shopping = await seeded('Shopping');
    await entriesRepo.create(
      expense('a', categoryId: shopping.id, rupees: 5900),
    );
    cubit.start();
    final s = await cubit.stream.firstWhere((s) => s.banner != null);
    expect(s.banner!.severity, BannerSeverity.negative);
    expect(
      s.banner!.message,
      'Shopping & Personal Care went ₹2,900 past its ₹3,000.',
    );
  });

  group('editor', () {
    test('one field per category, empty for 0', () async {
      await cubit.loadForEdit();
      final s = cubit.state;
      expect(s.categories, hasLength(13));
      final family = s.categories.firstWhere((c) => c.shortName == 'Family');
      expect(s.drafts[family.id], '');
      final rent = s.categories.firstWhere((c) => c.shortName == 'Rent');
      expect(s.drafts[rent.id], '10000');
    });

    test('the total follows the fields; 0 and empty mean no budget', () async {
      await cubit.loadForEdit();
      final rent = cubit.state.categories.firstWhere(
        (c) => c.shortName == 'Rent',
      );
      final savings = cubit.state.categories.firstWhere(
        (c) => c.shortName == 'Savings',
      );
      expect(cubit.state.spendTotal, Paise.fromRupees(79000));
      cubit.setDraft(rent.id, '12,000');
      expect(cubit.state.spendTotal, Paise.fromRupees(81000));
      cubit.setDraft(rent.id, '0');
      expect(cubit.state.spendTotal, Paise.fromRupees(69000));
      cubit.setDraft(rent.id, '');
      expect(cubit.state.spendTotal, Paise.fromRupees(69000));
      cubit.setDraft(savings.id, '9000');
      expect(cubit.state.savingsTotal, Paise.fromRupees(9000));
      expect(cubit.state.spendTotal, Paise.fromRupees(69000));
    });

    test('junk blocks Done and writes nothing', () async {
      await cubit.loadForEdit();
      final rent = cubit.state.categories.first;
      cubit.setDraft(rent.id, 'abc');
      expect(cubit.state.allValid, isFalse);
      expect(await cubit.save(), isFalse);
      expect((await seeded('Rent')).monthlyBudget, Paise.fromRupees(10000));
    });

    test('save writes only what changed, once each', () async {
      await cubit.loadForEdit();
      final rent = await seeded('Rent');
      final bills = await seeded('Bills');
      final db = getIt<AppDatabase>();
      final before = (await db.select(db.outbox).get()).length;
      cubit
        ..setDraft(rent.id, '11000')
        ..setDraft(bills.id, '0');
      expect(cubit.state.dirty, isTrue);
      expect(await cubit.save(), isTrue);
      expect((await seeded('Rent')).monthlyBudget, Paise.fromRupees(11000));
      expect((await seeded('Bills')).monthlyBudget, Paise.zero);
      expect((await db.select(db.outbox).get()).length, before + 2);
    });

    test('a rename made while the editor is open survives Done', () async {
      await cubit.loadForEdit();
      final rent = await seeded('Rent');
      await categoriesRepo.upsert(rent.copyWith(name: 'Home rent'));
      cubit.setDraft(rent.id, '11000');
      expect(await cubit.save(), isTrue);
      final after = await seeded('Rent');
      expect(after.name, 'Home rent');
      expect(after.monthlyBudget, Paise.fromRupees(11000));
    });

    test('nothing changed: Done writes nothing and still closes', () async {
      await cubit.loadForEdit();
      final db = getIt<AppDatabase>();
      final before = (await db.select(db.outbox).get()).length;
      expect(cubit.state.dirty, isFalse);
      expect(await cubit.save(), isTrue);
      expect((await db.select(db.outbox).get()).length, before);
    });

    test('a failed write toasts and keeps the edits', () async {
      final failing = BudgetsCubit(
        _Failing(categoriesRepo),
        entriesRepo,
        toasts,
        getIt(),
      );
      addTearDown(failing.close);
      await failing.loadForEdit();
      final rent = failing.state.categories.first;
      failing.setDraft(rent.id, '1');
      expect(await failing.save(), isFalse);
      expect(toasts.state?.message, contains('Couldn’t save'));
      expect(failing.state.saving, isFalse);
      expect(failing.state.drafts[rent.id], '1');
    });
  });
}
