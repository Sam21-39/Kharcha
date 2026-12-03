import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/day_ticker.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/insights/domain/insights_period.dart';
import 'package:kharcha/features/insights/presentation/cubit/insights_cubit.dart';
import 'package:kharcha/features/insights/presentation/cubit/insights_state.dart';

import '../../support/test_env.dart';

// Today is Thursday 3 Dec 2026.
void main() {
  late InsightsCubit cubit;

  setUp(() async {
    await setUpEnv(nameA: 'Sumit', nameB: 'Sweta');
    cubit = getIt<InsightsCubit>();
  });
  tearDown(() async {
    await cubit.close();
    await tearDownEnv();
  });

  Future<InsightsState> until(bool Function(InsightsState) test) =>
      cubit.stream.firstWhere((s) => s.loaded && test(s));

  Future<void> seedMonth() async {
    final loan = await seeded('Loan');
    final rent = await seeded('Rent');
    final groceries = await seeded('Groceries');
    final savings = await seeded('Savings');
    final e = entriesRepo;
    await e.create(
      expense(
        'loan',
        categoryId: loan.id,
        rupees: 45000,
        on: DateTime.utc(2026, 12),
      ),
    );
    await e.create(
      expense(
        'rent',
        categoryId: rent.id,
        rupees: 10000,
        payer: Payer.j,
        on: DateTime.utc(2026, 12),
      ),
    );
    await e.create(
      expense(
        'veg',
        categoryId: groceries.id,
        rupees: 3200,
        payer: Payer.b,
        on: DateTime.utc(2026, 12, 3),
      ),
    );
    // Not spent: saved, and a transfer.
    await e.create(
      expense(
        'sip',
        categoryId: savings.id,
        rupees: 8000,
        on: DateTime.utc(2026, 12),
      ),
    );
    await e.create(
      expense(
        'settle',
        categoryId: groceries.id,
        rupees: 850,
        on: DateTime.utc(2026, 12, 2),
      ).copyWith(kind: Kind.transfer, payee: Payer.a),
    );
    // Last month, outside the week.
    await e.create(
      expense(
        'old',
        categoryId: groceries.id,
        rupees: 500,
        on: DateTime.utc(2026, 11, 20),
      ),
    );
  }

  test('empty: loaded, zero, an empty ring, nothing tracked', () async {
    cubit.start();
    final s = await until((_) => true);
    expect(s.period, InsightsPeriod.month);
    expect(s.total, Paise.zero);
    expect(s.breakdown, isEmpty);
    expect(s.trend.months.any((m) => m.tracked), isFalse);
    expect(s.whoPaid.every((w) => w.percent == 0), isTrue);
  });

  test(
    'month: totals, breakdown, who paid, savings and transfers out',
    () async {
      await seedMonth();
      cubit.start();
      final s = await until((s) => s.total > Paise.zero);
      expect(s.total, Paise.fromRupees(58200));
      expect(s.breakdown.map((c) => c.label), ['Loan', 'Rent', 'Groceries']);
      expect(s.breakdown.map((c) => c.percent).fold(0, (a, b) => a + b), 100);
      expect(s.whoPaid.map((w) => w.amount.value ~/ 100), [45000, 3200, 10000]);
      expect(s.names.name(Payer.b), 'Sweta');
      expect(s.month, const MonthKey(2026, 12));
    },
  );

  test('week and year change the numbers; the bars do not change', () async {
    await seedMonth();
    cubit.start();
    final month = await until((s) => s.total > Paise.zero);
    cubit.setPeriod(InsightsPeriod.week);
    final week = cubit.state;
    // 30 Nov to 6 Dec holds all of December's so far.
    expect(week.total, Paise.fromRupees(58200));
    cubit.setPeriod(InsightsPeriod.year);
    final year = cubit.state;
    expect(year.total, Paise.fromRupees(58700));
    expect(year.trend.months, month.trend.months);
    expect(year.range!.from, DateTime.utc(2026));
  });

  test('a new entry updates the numbers', () async {
    cubit.start();
    await until((_) => true);
    final groceries = await seeded('Groceries');
    await entriesRepo.create(
      expense('x', categoryId: groceries.id, rupees: 70),
    );
    final s = await until((s) => s.total > Paise.zero);
    expect(s.total, Paise.fromRupees(70));
    expect(s.breakdown.single.percent, 100);
  });

  test('a new month republishes the month', () async {
    await cubit.close();
    var now = kNow;
    await getIt.unregister<Clock>();
    getIt.registerSingleton<Clock>(Clock(() => now));
    cubit = getIt<InsightsCubit>()..start();
    expect((await until((s) => true)).month, const MonthKey(2026, 12));
    now = DateTime(2027, 1, 1, 0, 0, 5);
    getIt<DayTicker>().fire();
    await until((s) => s.month == const MonthKey(2027, 1));
  });
}
