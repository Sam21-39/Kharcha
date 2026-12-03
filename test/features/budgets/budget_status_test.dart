import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/design/widgets/k_budget_row.dart';
import 'package:kharcha/core/design/widgets/k_status.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/budgets/domain/budget_banner.dart';
import 'package:kharcha/features/budgets/domain/budget_state.dart';
import 'package:kharcha/features/budgets/domain/month_status.dart';
import 'package:kharcha/features/budgets/domain/month_summary.dart';
import 'package:kharcha/features/budgets/domain/use_cases/budget_lines.dart';
import 'package:kharcha/features/budgets/domain/use_cases/pick_banner.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';

import 'top_budgets_test.dart' show cat, spend;

MonthSummary _summary(int spent, int budget) => MonthSummary(
  spent: Paise.fromRupees(spent),
  saved: Paise.zero,
  income: Paise.zero,
  left: Paise.fromRupees(budget - spent),
  okPerDay: Paise.zero,
  status: spent > budget
      ? MonthStatus.over
      : spent * 100 >= budget * 85
      ? MonthStatus.almost
      : MonthStatus.onTrack,
);

void main() {
  group('budgetStateOf', () {
    BudgetState of(int spent, int budget) =>
        budgetStateOf(Paise(spent), Paise(budget));

    test('boundaries: 84.9% under, 85% almost, exact paid, over', () {
      expect(of(8490, 10000), BudgetState.under);
      expect(of(8499, 10000), BudgetState.under);
      expect(of(8500, 10000), BudgetState.almost);
      expect(of(9999, 10000), BudgetState.almost);
      expect(of(10000, 10000), BudgetState.paid);
      expect(of(10001, 10000), BudgetState.over);
      expect(of(0, 10000), BudgetState.under);
    });

    test('no budget compares nothing, even with spend', () {
      expect(of(500, 0), BudgetState.none);
      expect(of(0, 0), BudgetState.none);
    });

    test('agrees with the row widget below 100% and above', () {
      for (final spent in [0, 5000, 8499, 8500, 9999, 10001, 20000]) {
        final row = KBudgetRow.statusOf(Paise(spent), const Paise(10000));
        final state = of(spent, 10000);
        expect(
          switch (state) {
            BudgetState.under => row == KStatus.onTrack,
            BudgetState.almost => row == KStatus.almost,
            BudgetState.over => row == KStatus.over,
            _ => false,
          },
          isTrue,
          reason: '$spent',
        );
      }
    });
  });

  group('budgetLines', () {
    test('every live category, zero spend included; income is not spend', () {
      final cats = [cat('a', 100), cat('b', 0), cat('z', 50, archived: true)];
      final lines = budgetLines(
        monthEntries: [spend('a', 30), spend('b', 7), spend('a', 9000)],
        cats: cats,
      );
      expect(lines.map((l) => l.category.id), ['a', 'b']);
      expect(lines.map((l) => l.spent), [
        Paise.fromRupees(9030),
        Paise.fromRupees(7),
      ]);
    });
  });

  group('pickBanner', () {
    const daysLeft = 28;
    BudgetBanner? pick(
      List<({String id, int budget, int spent, int order})> rows, {
      int? monthSpent,
      int days = daysLeft,
      CategoryGroup group = CategoryGroup.essential,
    }) {
      final lines = [
        for (final r in rows)
          (
            category: cat(r.id, r.budget, order: r.order, group: group),
            spent: Paise.fromRupees(r.spent),
          ),
      ];
      final spendBudget = rows.fold(0, (a, r) => a + r.budget);
      return pickBanner(
        lines: lines,
        summary: _summary(
          monthSpent ?? rows.fold(0, (a, r) => a + r.spent),
          spendBudget,
        ),
        budget: Paise.fromRupees(spendBudget),
        daysLeft: days,
      );
    }

    test('HomeOver: month over, worst category named, Over by ₹3,600', () {
      final b = pick([
        (id: 'Rent', budget: 80000, spent: 80000, order: 1),
        (id: 'Shopping & Personal Care', budget: 3000, spent: 5900, order: 2),
        (id: 'Eating Out & Fun', budget: 1000, spent: 1700, order: 3),
      ]);
      expect(b!.severity, BannerSeverity.negative);
      expect(b.title, 'Over budget by ₹3,600');
      expect(
        b.message,
        'Shopping & Personal Care went ₹2,900 past its ₹3,000.',
      );
    });

    test('over beats almost; largest overage first, not largest ratio', () {
      final b = pick([
        (id: 'almost', budget: 1000, spent: 990, order: 1),
        (id: 'small', budget: 100, spent: 300, order: 2),
        (id: 'big', budget: 10000, spent: 10500, order: 3),
      ], monthSpent: 0);
      expect(b!.severity, BannerSeverity.negative);
      // Month total is not over, so the headline names the category.
      expect(b.title, 'big is over budget');
      expect(b.message, 'big went ₹500 past its ₹10,000.');
    });

    test('equal overage: the earlier category wins', () {
      final b = pick([
        (id: 'late', budget: 100, spent: 150, order: 5),
        (id: 'early', budget: 100, spent: 150, order: 2),
      ], monthSpent: 0);
      expect(b!.title, 'early is over budget');
    });

    test('almost: highest ratio, percent rounded down, days left', () {
      final b = pick([
        (id: 'Rent', budget: 6000, spent: 5100, order: 1),
        (id: 'Eating Out', budget: 5000, spent: 4450, order: 2),
      ]);
      expect(b!.severity, BannerSeverity.warning);
      expect(b.title, 'Eating Out is at 89%');
      expect(b.message, '₹550 left for the next 28 days.');
    });

    test('99.9% reads 99%, never 100%', () {
      final b = pick([(id: 'x', budget: 100000, spent: 99900, order: 1)]);
      expect(b!.title, 'x is at 99%');
    });

    test('the last day says today', () {
      final b = pick([(id: 'x', budget: 100, spent: 90, order: 1)], days: 1);
      expect(b!.message, '₹10 left for today.');
    });

    test('exactly paid, under 85% and savings give no banner', () {
      expect(pick([(id: 'a', budget: 100, spent: 100, order: 1)]), isNull);
      expect(pick([(id: 'a', budget: 100, spent: 84, order: 1)]), isNull);
      expect(
        pick(
          [(id: 'a', budget: 100, spent: 500, order: 1)],
          monthSpent: 0,
          group: CategoryGroup.savings,
        ),
        isNull,
      );
    });

    test('a past or future month has no banner', () {
      expect(
        pick([(id: 'a', budget: 100, spent: 500, order: 1)], days: 0),
        isNull,
      );
    });

    test('month over with no category over still says so', () {
      final b = pick([
        (id: 'a', budget: 100, spent: 50, order: 1),
      ], monthSpent: 130);
      expect(b!.severity, BannerSeverity.negative);
      expect(b.title, 'Over budget by ₹30');
      expect(b.message, '₹130 spent of ₹100.');
    });
  });
}
