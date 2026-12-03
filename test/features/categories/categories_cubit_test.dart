import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';
import 'package:kharcha/features/categories/presentation/cubit/categories_cubit.dart';

import '../../support/test_env.dart';

void main() {
  late CategoriesCubit cubit;

  setUp(() async {
    await setUpEnv();
    cubit = getIt<CategoriesCubit>()..start();
    await cubit.stream.firstWhere((s) => s.loaded);
  });
  tearDown(() async {
    await cubit.close();
    await tearDownEnv();
  });

  Future<void> turn() => Future<void>.delayed(const Duration(milliseconds: 50));

  test('rename: full name, chip label and icon change; budget stays', () async {
    final c = await seeded('Groceries');
    expect(
      await cubit.edit(c, name: ' Food ', shortName: 'Food', icon: 'gift'),
      isNull,
    );
    final after = await seeded('Food');
    expect(after.id, c.id);
    expect(after.name, 'Food');
    expect(after.icon, 'gift');
    expect(after.monthlyBudget, c.monthlyBudget);
  });

  test(
    'empty, too long and duplicate names are refused, nothing written',
    () async {
      final c = await seeded('Groceries');
      expect(
        await cubit.edit(c, name: ' ', shortName: 'x', icon: 'gift'),
        isNotNull,
      );
      expect(
        await cubit.edit(c, name: 'x' * 41, shortName: 'x', icon: 'gift'),
        isNotNull,
      );
      expect(
        await cubit.edit(
          c,
          name: 'rent / home emi',
          shortName: 'R',
          icon: 'gift',
        ),
        isNotNull,
      );
      expect(
        await cubit.edit(c, name: c.name, shortName: 'Groceries', icon: c.icon),
        isNull,
        reason: 'keeping its own name is fine',
      );
      expect((await seeded('Groceries')).name, c.name);
    },
  );

  test('add: no budget, last in order, same household', () async {
    expect(
      await cubit.add(
        name: 'Pets',
        shortName: 'Pets',
        icon: 'heart',
        group: CategoryGroup.lifestyle,
      ),
      isNull,
    );
    final all = await categoriesRepo.watchAll().first;
    final pets = all.firstWhere((c) => c.shortName == 'Pets');
    expect(pets.monthlyBudget.value, 0);
    expect(
      pets.sortOrder,
      all.map((c) => c.sortOrder).reduce((a, b) => a > b ? a : b),
    );
    expect(pets.householdId, (await profile()).householdId);
  });

  test('archive hides it from live lists; restore brings it back', () async {
    final c = await seeded('Bills');
    await cubit.setArchived(c, archived: true);
    await turn();
    expect(
      cubit.state.categories.firstWhere((x) => x.id == c.id).archived,
      isTrue,
    );
    await cubit.setArchived(c, archived: false);
    await turn();
    expect(
      cubit.state.categories.firstWhere((x) => x.id == c.id).archived,
      isFalse,
    );
  });

  test('a chip label used by a live category is refused, any case', () async {
    final c = await seeded('Groceries');
    expect(
      await cubit.edit(c, name: 'Veg', shortName: 'RENT', icon: c.icon),
      isNotNull,
    );
    expect((await seeded('Groceries')).id, c.id);
  });

  test('restore is refused when a live category took the name', () async {
    final c = await seeded('Bills');
    await cubit.setArchived(c, archived: true);
    await turn();
    expect(
      await cubit.add(
        name: c.name,
        shortName: 'Other bills',
        icon: 'gift',
        group: CategoryGroup.essential,
      ),
      isNull,
    );
    await turn();
    expect(await cubit.setArchived(c, archived: false), isNotNull);
    await turn();
    expect(
      cubit.state.categories.firstWhere((x) => x.id == c.id).archived,
      isTrue,
    );
  });
}
