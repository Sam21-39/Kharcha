import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/budgets/domain/month_status.dart';
import 'package:kharcha/features/budgets/domain/use_cases/compute_month_summary.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/home/presentation/cubit/home_cubit.dart';
import 'package:kharcha/features/home/presentation/cubit/home_state.dart';
import 'package:kharcha/features/home/presentation/pages/home_page.dart';
import 'package:kharcha/features/household/domain/profile.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';

import '../../support/test_env.dart';

void main() {
  late HomeCubit cubit;

  setUp(() async {
    await setUpEnv(nameA: 'Sumit', nameB: 'Sweta');
    cubit = getIt<HomeCubit>();
  });
  tearDown(() async {
    await cubit.close();
    await tearDownEnv();
  });

  Future<HomeReady> ready() async =>
      await cubit.stream.firstWhere((s) => s is HomeReady) as HomeReady;

  test('empty month: full budget left, nothing spent', () async {
    cubit.start();
    final s = await ready();
    expect(s.isEmpty, isTrue);
    expect(s.summary.spent, Paise.zero);
    expect(s.summary.left, Paise.fromRupees(79000));
    expect(s.budget, Paise.fromRupees(79000));
    expect(s.summary.status, MonthStatus.onTrack);
    expect(s.budgets, isEmpty);
  });

  test('numbers equal computeMonthSummary for the fixture month', () async {
    final groceries = await seeded('Groceries');
    final eating = await seeded('Eating out');
    final savings = await seeded('Savings');
    final month = [
      expense('a', categoryId: groceries.id, rupees: 3200),
      expense('b', categoryId: eating.id, rupees: 1250),
      expense('c', categoryId: savings.id, rupees: 8000),
      expense(
        'd',
        categoryId: eating.id,
        rupees: 4000,
        on: DateTime.utc(2026, 12, 2),
      ),
      expense(
        'e',
        categoryId: eating.id,
        rupees: 999,
        on: DateTime.utc(2026, 11, 30),
      ),
      expense(
        'f',
        categoryId: groceries.id,
        rupees: 92000,
      ).copyWith(kind: Kind.income, categoryId: null, incomeSource: 'Salary'),
    ];
    for (final e in month) {
      await entriesRepo.create(e);
    }
    cubit.start();
    final s = await ready();

    final cats = await categoriesRepo.watchAll(includeDeleted: true).first;
    final inMonth = await entriesRepo
        .watchMonth(const MonthKey(2026, 12))
        .first;
    final expected = computeMonthSummary(
      monthEntries: inMonth,
      cats: cats,
      today: DateTime.utc(2026, 12, 3),
      month: const MonthKey(2026, 12),
    );
    expect(s.summary, expected);
    expect(s.summary.spent, Paise.fromRupees(8450));
    expect(s.summary.saved, Paise.fromRupees(8000));
    expect(s.summary.income, Paise.fromRupees(92000));
    expect(s.summary.left, Paise.fromRupees(79000 - 8450));
    expect(s.summary.okPerDay, expected.okPerDay);
    // Eating out is 105% of ₹5,000, groceries 53%.
    expect(s.budgets.map((b) => b.category.shortName), [
      'Eating out',
      'Groceries',
    ]);
    expect(s.budgets.first.spent, Paise.fromRupees(5250));
    // Seeded budgets total ₹79,000 (Q5: three budgets still 0).
    // Today's list holds the 3 Dec entries only.
    expect(s.recent.map((e) => e.id).toSet(), {'a', 'b', 'c', 'f'});
  });

  test('a new entry re-emits; month navigation shows the past', () async {
    final groceries = await seeded('Groceries');
    cubit.start();
    await ready();
    await entriesRepo.create(
      expense('a', categoryId: groceries.id, rupees: 450),
    );
    final s = await cubit.stream.firstWhere(
      (s) => s is HomeReady && !s.isEmpty,
    ) as HomeReady;
    expect(s.summary.spent, Paise.fromRupees(450));

    cubit.previousMonth();
    final nov = await cubit.stream.firstWhere(
      (s) => s is HomeReady && s.month == const MonthKey(2026, 11),
    ) as HomeReady;
    expect(nov.isEmpty, isTrue);
    expect(nov.summary.okPerDay, Paise.zero);

    cubit.nextMonth();
    await cubit.stream.firstWhere(
      (s) => s is HomeReady && s.month == const MonthKey(2026, 12),
    );
    cubit.nextMonth(); // already current: stays
    expect((cubit.state as HomeReady).month, const MonthKey(2026, 12));
  });

  // Every spend category exactly at its budget is ₹79,000; [extra] more on
  // Groceries tips it over.
  Future<void> spendAll({int extra = 0, Set<String> skip = const {}}) async {
    final budgets = <String, int>{
      'Rent': 10000,
      'Groceries': 6000,
      'Bills': 6000,
      'Transport': 1000,
      'House help': 1000,
      'Health': 2000,
      'Loan': 45000,
      'Eating out': 5000,
      'Shopping': 3000,
    };
    for (final MapEntry(:key, :value) in budgets.entries) {
      if (skip.contains(key)) continue;
      final c = await seeded(key);
      await entriesRepo.create(
        expense(
          'e$key',
          categoryId: c.id,
          rupees: value + (key == 'Groceries' ? extra : 0),
        ),
      );
    }
  }

  test(
    'over budget: card says Over by, label flips, the category row too',
    () async {
      await spendAll(extra: 1000);
      cubit.start();
      final s = await ready();
      expect(s.summary.status, MonthStatus.over);
      final card = summaryCardFor(s);
      expect(card.statusLabel, 'Over by ₹1,000');
      expect(card.label, 'Over budget in December');
      expect(card.hero, '₹1,000');
      // Groceries is 7,000 of 6,000, the most over.
      expect(s.budgets.first.category.shortName, 'Groceries');
      expect(
        s.budgets.first.spent > s.budgets.first.category.monthlyBudget,
        isTrue,
      );
    },
  );

  test('85% of the budget is Almost there, still Left to spend', () async {
    // 45,000 + 10,000 + 6,000 + 6,000 + 1,000 = 68,000 of 79,000 (86%).
    await spendAll(skip: {'House help', 'Health', 'Eating out', 'Shopping'});
    cubit.start();
    final s = await ready();
    expect(s.summary.spent, Paise.fromRupees(68000));
    expect(s.summary.status, MonthStatus.almost);
    final card = summaryCardFor(s);
    expect(card.statusLabel, 'Almost there');
    expect(card.label, 'Left to spend in December');
  });

  test('start twice listens once', () async {
    final profiles = _CountingProfiles(getIt<ProfileRepository>());
    final c = HomeCubit(entriesRepo, categoriesRepo, profiles, getIt<Clock>());
    addTearDown(c.close);
    c
      ..start()
      ..start();
    await pumpEventQueue();
    expect(profiles.listening, 1);
  });
}

class _CountingProfiles implements ProfileRepository {
  new(this.inner);
  final ProfileRepository inner;
  int listening = 0;

  @override
  Future<Profile> ensureProfile() => inner.ensureProfile();

  @override
  Future<void> save(Profile profile) => inner.save(profile);

  @override
  Stream<Profile> watch() {
    late final StreamController<Profile> c;
    StreamSubscription<Profile>? sub;
    c = StreamController<Profile>(
      onListen: () {
        listening++;
        sub = inner.watch().listen(c.add);
      },
      onCancel: () {
        listening--;
        return sub?.cancel();
      },
    );
    return c.stream;
  }
}
