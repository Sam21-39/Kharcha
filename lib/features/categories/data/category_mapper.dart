import 'package:drift/drift.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';

/// Row to domain.
Category categoryFromRow(CategoryRow r) => Category(
  id: r.id,
  householdId: r.householdId,
  name: r.name,
  shortName: r.shortName,
  icon: r.icon,
  group: CategoryGroup.fromDb(r.grp),
  monthlyBudget: Paise(r.monthlyBudgetPaise),
  sortOrder: r.sortOrder,
  archived: r.archived,
);

/// Domain to row. Sync metadata columns are left absent so updates keep them.
CategoriesCompanion categoryToCompanion(Category c) => CategoriesCompanion(
  id: Value(c.id),
  householdId: Value(c.householdId),
  name: Value(c.name),
  shortName: Value(c.shortName),
  icon: Value(c.icon),
  grp: Value(c.group.db),
  monthlyBudgetPaise: Value(c.monthlyBudget.value),
  sortOrder: Value(c.sortOrder),
  archived: Value(c.archived),
);
