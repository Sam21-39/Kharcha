import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/insights/domain/insights_period.dart';
import 'package:kharcha/features/insights/domain/use_cases/insights_queries.dart';

Category cat(
  String id, {
  CategoryGroup group = CategoryGroup.essential,
  bool archived = false,
}) => Category(
  id: id,
  householdId: 'h',
  name: 'Name $id',
  shortName: id,
  icon: 'home',
  group: group,
  monthlyBudget: Paise.zero,
  sortOrder: 0,
  archived: archived,
);

Entry spend(
  String category,
  int rupees, {
  DateTime? on,
  Payer payer = Payer.a,
  Kind kind = Kind.expense,
}) => Entry(
  id: '$category$rupees${on ?? ''}$payer$kind',
  householdId: 'h',
  kind: kind,
  amount: Paise.fromRupees(rupees),
  occurredOn: on ?? DateTime.utc(2026, 12, 3),
  payer: payer,
  categoryId: category,
);

void main() {
  final cats = [
    for (final id in ['a', 'b', 'c', 'd', 'e', 'f']) cat(id),
    cat('sav', group: CategoryGroup.savings),
  ];

  group('apportion', () {
    test('sums to exactly 100 whatever the weights', () {
      final rnd = Random(7);
      for (var i = 0; i < 500; i++) {
        final w = List.generate(1 + rnd.nextInt(6), (_) => rnd.nextInt(10000));
        final parts = apportion(w);
        if (w.every((x) => x == 0)) {
          expect(parts.every((p) => p == 0), isTrue);
        } else {
          expect(parts.fold(0, (a, b) => a + b), 100, reason: '$w');
        }
      }
    });

    test('thirds: the extra point goes to the first', () {
      expect(apportion([1, 1, 1]), [34, 33, 33]);
    });

    test('largest remainder wins, not rounding', () {
      // 12.5 / 12.5 / 75 -> 13 / 12 / 75 by index tie-break.
      expect(apportion([1, 1, 6]), [13, 12, 75]);
      expect(apportion([5, 3, 2]), [50, 30, 20]);
      // 0.4 + 0.4 + 99.2 would round to 0 + 0 + 99 = 99.
      expect(apportion([4, 4, 992]), [1, 0, 99]);
    });

    test('a single slice is 100', () {
      expect(apportion([5]), [100]);
    });
  });

  group('periodRange', () {
    test('week runs Monday to Sunday', () {
      // 3 Dec 2026 is a Thursday.
      final r = periodRange(InsightsPeriod.week, DateTime.utc(2026, 12, 3));
      expect(r.from, DateTime.utc(2026, 11, 30));
      expect(r.to, DateTime.utc(2026, 12, 7));
      final mon = periodRange(InsightsPeriod.week, DateTime.utc(2026, 11, 30));
      expect(mon.from, DateTime.utc(2026, 11, 30));
      final sun = periodRange(InsightsPeriod.week, DateTime.utc(2026, 12, 6));
      expect(sun.from, DateTime.utc(2026, 11, 30));
      expect(sun.to, DateTime.utc(2026, 12, 7));
    });

    test('month and year', () {
      final today = DateTime.utc(2026, 12, 31);
      final m = periodRange(InsightsPeriod.month, today);
      expect((m.from, m.to), (DateTime.utc(2026, 12), DateTime.utc(2027)));
      final y = periodRange(InsightsPeriod.year, today);
      expect((y.from, y.to), (DateTime.utc(2026), DateTime.utc(2027)));
    });
  });

  group('spendIn', () {
    final range = periodRange(InsightsPeriod.month, DateTime.utc(2026, 12, 3));

    test(
      'only expenses of the period outside Savings; no income, no transfer',
      () {
        final entries = [
          spend('a', 100),
          spend('a', 100, on: DateTime.utc(2026, 11, 30)),
          spend('a', 100, on: DateTime.utc(2027)),
          spend('a', 900, kind: Kind.income),
          spend('a', 700, kind: Kind.transfer),
          spend('sav', 500),
          spend('a', 50, on: DateTime.utc(2026, 12, 31)),
          spend('a', 70, on: DateTime.utc(2026, 12)),
        ];
        final got = spendIn(entries, cats, range);
        expect(
          got.map((e) => e.amount.value ~/ 100),
          unorderedEquals([100, 50, 70]),
        );
      },
    );

    test('an entry in an archived or deleted category still counts', () {
      final withArchived = [...cats, cat('old', archived: true)];
      expect(spendIn([spend('old', 40)], withArchived, range), hasLength(1));
    });

    test('a spend with no category counts', () {
      final e = spend('a', 40).copyWith(categoryId: null);
      expect(spendIn([e], cats, range), hasLength(1));
    });
  });

  group('categoryBreakdown', () {
    test('empty when nothing was spent', () {
      expect(categoryBreakdown([], cats), isEmpty);
    });

    test('three categories: no Other, percentages sum to 100', () {
      final s = categoryBreakdown([
        spend('a', 45000),
        spend('b', 10000),
        spend('c', 3200),
        spend('c', 3200, on: DateTime.utc(2026, 12, 2)),
      ], cats);
      expect(s.map((e) => e.label), ['a', 'b', 'c']);
      expect(s.map((e) => e.percent).fold(0, (a, b) => a + b), 100);
      expect(s.first.percent, greaterThan(s[1].percent));
      expect(s.last.amount, Paise.fromRupees(6400));
    });

    test('top 4 and Other, biggest first, Other last, sum 100', () {
      final s = categoryBreakdown([
        spend('a', 100),
        spend('b', 90),
        spend('c', 80),
        spend('d', 70),
        spend('e', 60),
        spend('f', 3),
      ], cats);
      expect(s.map((e) => e.label), ['a', 'b', 'c', 'd', 'Other']);
      expect(s.last.amount, Paise.fromRupees(63));
      expect(s.last.categoryId, isNull);
      expect(s.map((e) => e.percent).fold(0, (a, b) => a + b), 100);
    });

    test('exactly four categories have no Other', () {
      final s = categoryBreakdown([
        spend('a', 4),
        spend('b', 3),
        spend('c', 2),
        spend('d', 1),
      ], cats);
      expect(s, hasLength(4));
      expect(s.map((e) => e.percent), [40, 30, 20, 10]);
    });

    test('a tie is ordered by name, so the chart does not flicker', () {
      final s = categoryBreakdown([spend('b', 10), spend('a', 10)], cats);
      expect(s.map((e) => e.label), ['a', 'b']);
      expect(s.map((e) => e.percent), [50, 50]);
    });

    test('no category is its own slice', () {
      final s = categoryBreakdown([
        spend('a', 10).copyWith(categoryId: null),
      ], cats);
      expect(s.single.label, 'No category');
    });
  });

  group('incomeVsSpent', () {
    const dec = MonthKey(2026, 12);

    test('the last four months, oldest first', () {
      final t = incomeVsSpent(
        [
          spend('a', 500, on: DateTime.utc(2026, 9, 2)),
          spend('a', 1000, kind: Kind.income, on: DateTime.utc(2026, 11)),
          spend('a', 300, on: DateTime.utc(2026, 11, 5)),
          spend('a', 200, on: DateTime.utc(2026, 12, 5)),
        ],
        cats,
        dec,
      );
      expect(t.months.map((m) => '${m.month}'), [
        '2026-09',
        '2026-10',
        '2026-11',
        '2026-12',
      ]);
      expect(t.months[0].spent, Paise.fromRupees(500));
      expect(t.months[1].spent, Paise.zero);
      expect(t.months[1].tracked, isTrue, reason: 'after the first entry');
      expect(t.months[2].income, Paise.fromRupees(1000));
      expect(t.months[2].spent, Paise.fromRupees(300));
      expect(t.trackingBegan, isNull);
    });

    test('months before the first entry are untracked; says when it began', () {
      final t = incomeVsSpent(
        [spend('a', 500, on: DateTime.utc(2026, 12, 2))],
        cats,
        dec,
      );
      expect(t.months.map((m) => m.tracked), [false, false, false, true]);
      expect(t.trackingBegan, dec);
    });

    test('a transfer is neither spend, income, nor the first entry', () {
      final t = incomeVsSpent(
        [
          spend('a', 700, kind: Kind.transfer, on: DateTime.utc(2026, 9)),
          spend('a', 50, on: DateTime.utc(2026, 11)),
        ],
        cats,
        dec,
      );
      expect(t.months.map((m) => m.tracked), [false, false, true, true]);
      expect(t.months.map((m) => m.spent.value), [0, 0, 5000, 0]);
      expect(t.trackingBegan, const MonthKey(2026, 11));
    });

    test('savings are not spent', () {
      final t = incomeVsSpent(
        [
          spend('sav', 800, on: DateTime.utc(2026, 12)),
          spend('a', 100, on: DateTime.utc(2026, 12, 2)),
        ],
        cats,
        dec,
      );
      expect(t.months.last.spent, Paise.fromRupees(100));
    });

    test('no entries: nothing is tracked', () {
      final t = incomeVsSpent([], cats, dec);
      expect(t.months.any((m) => m.tracked), isFalse);
      expect(t.trackingBegan, isNull);
    });

    test('year boundary', () {
      final t = incomeVsSpent([], cats, const MonthKey(2027, 2));
      expect(t.months.map((m) => '${m.month}'), [
        '2026-11',
        '2026-12',
        '2027-01',
        '2027-02',
      ]);
    });
  });

  group('whoPaid', () {
    test('A, B and Joint in that order; Joint is its own bucket', () {
      final w = whoPaid([
        spend('a', 47100),
        spend('a', 3600, payer: Payer.b),
        spend('a', 10850, payer: Payer.j),
      ]);
      expect(w.map((e) => e.payer), [Payer.a, Payer.b, Payer.j]);
      expect(w.map((e) => e.amount.value ~/ 100), [47100, 3600, 10850]);
      expect(w.map((e) => e.percent), [76, 6, 18]);
    });

    test('nothing spent: three zero rows', () {
      final w = whoPaid([]);
      expect(w, hasLength(3));
      expect(w.every((e) => e.percent == 0 && e.amount == Paise.zero), isTrue);
    });
  });
}
