import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/budgets/domain/use_cases/top_budgets.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';

Category cat(
  String id,
  int budget, {
  CategoryGroup group = CategoryGroup.essential,
  bool archived = false,
  int order = 0,
}) => Category(
  id: id,
  householdId: 'h',
  name: id,
  shortName: id,
  icon: 'home',
  group: group,
  monthlyBudget: Paise.fromRupees(budget),
  sortOrder: order,
  archived: archived,
);

Entry spend(String categoryId, int rupees, {Kind kind = Kind.expense}) => Entry(
  id: '$categoryId$rupees${kind.db}',
  householdId: 'h',
  kind: kind,
  amount: Paise.fromRupees(rupees),
  occurredOn: DateTime.utc(2026, 12, 3),
  payer: Payer.a,
  categoryId: categoryId,
);

void main() {
  List<String> top(List<Entry> entries, List<Category> cats) => [
    for (final l in topBudgets(monthEntries: entries, cats: cats))
      l.category.id,
  ];

  test('ranks by spent over budget, highest first, at most two', () {
    final cats = [
      cat('a', 6000, order: 1),
      cat('b', 5000, order: 2),
      cat('c', 1000, order: 3),
    ];
    // a 53%, b 25%, c 60%.
    expect(top([spend('a', 3200), spend('b', 1250), spend('c', 600)], cats), [
      'c',
      'a',
    ]);
  });

  test('skips paid-up, unspent, savings, archived and unbudgeted', () {
    final cats = [
      cat('paid', 10000),
      cat('none', 5000),
      cat('sav', 8000, group: CategoryGroup.savings),
      cat('old', 5000, archived: true),
      cat('free', 0),
      cat('ok', 5000),
    ];
    final entries = [
      spend('paid', 10000),
      spend('sav', 8000),
      spend('old', 4000),
      spend('free', 500),
      spend('ok', 1000),
    ];
    expect(top(entries, cats), ['ok']);
  });

  test('over budget ranks above almost; income and transfers do not count', () {
    final cats = [cat('a', 3000), cat('b', 5000)];
    expect(
      top([
        spend('a', 5900),
        spend('b', 4600),
        spend('b', 9000, kind: Kind.income),
      ], cats),
      ['a', 'b'],
    );
  });

  test('ties keep category order', () {
    final cats = [cat('x', 1000, order: 2), cat('y', 1000, order: 1)];
    expect(top([spend('x', 500), spend('y', 500)], cats), ['y', 'x']);
  });
}
