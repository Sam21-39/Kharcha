import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/activity/presentation/bloc/activity_bloc.dart';
import 'package:kharcha/features/activity/presentation/bloc/activity_event.dart';
import 'package:kharcha/features/activity/presentation/bloc/activity_state.dart';
import 'package:kharcha/features/entries/domain/entry_source.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';

import '../../support/test_env.dart';

void main() {
  late ActivityBloc bloc;

  setUp(() async {
    await setUpEnv(nameA: 'Sumit', nameB: 'Sweta');
    final groceries = await seeded('Groceries');
    final eating = await seeded('Eating out');
    final transport = await seeded('Transport');
    await entriesRepo.create(
      expense(
        'veg',
        categoryId: groceries.id,
        rupees: 450,
        note: 'Vegetables and milk',
        payer: Payer.b,
      ),
    );
    await entriesRepo.create(
      expense(
        'dinner',
        categoryId: eating.id,
        rupees: 850,
        note: 'Swiggy dinner',
        payer: Payer.j,
      ),
    );
    await entriesRepo.create(
      expense(
        'petrol',
        categoryId: transport.id,
        rupees: 480,
        note: 'Petrol',
        on: DateTime.utc(2026, 12, 2),
      ),
    );
    await entriesRepo.create(
      expense(
        'salary',
        categoryId: groceries.id,
        rupees: 92000,
        on: DateTime.utc(2026, 12),
      ).copyWith(kind: Kind.income, categoryId: null, incomeSource: 'Salary'),
    );
    bloc = getIt<ActivityBloc>()..add(const ActivityStarted());
    await bloc.stream.firstWhere(
      (s) => s.loaded && s.categories.isNotEmpty && s.names.nameA.isNotEmpty,
    );
  });
  tearDown(() async {
    await bloc.close();
    await tearDownEnv();
  });

  List<String> ids(ActivityState s) => [
    for (final d in s.days) ...d.entries.map((e) => e.id),
  ];

  Future<ActivityState> search(String q) {
    bloc.add(ActivityQueryChanged(q));
    return bloc.stream.firstWhere((s) => s.query == q.trim());
  }

  test('groups by day, newest first, with day totals', () {
    final days = bloc.state.days;
    expect(days.map((d) => d.day), [
      DateTime.utc(2026, 12, 3),
      DateTime.utc(2026, 12, 2),
      DateTime.utc(2026, 12),
    ]);
    expect(days.first.spent, Paise.fromRupees(1300));
    expect(days.last.income, Paise.fromRupees(92000));
    expect(days.last.spent, Paise.zero);
  });

  test('filter chips keep expenses, income or one payer', () async {
    bloc.add(const ActivityFilterChanged(ActivityFilter.income));
    expect(ids(await bloc.stream.first), ['salary']);
    bloc.add(const ActivityFilterChanged(ActivityFilter.expenses));
    expect(
      ids(await bloc.stream.first),
      unorderedEquals(['veg', 'dinner', 'petrol']),
    );
    bloc.add(const ActivityFilterChanged(ActivityFilter.payerB));
    expect(ids(await bloc.stream.first), ['veg']);
    bloc.add(const ActivityFilterChanged(ActivityFilter.payerA));
    expect(ids(await bloc.stream.first), ['petrol', 'salary']);
  });

  test('search finds a note', () async {
    expect(ids(await search('swiggy')), ['dinner']);
  });

  test('search finds an amount', () async {
    expect(ids(await search('₹450')), ['veg']);
    expect(ids(await search('480')), ['petrol']);
  });

  test('search finds a payer name', () async {
    expect(ids(await search('sweta')), ['veg']);
    expect(ids(await search('Sumit')), ['petrol', 'salary']);
    expect(ids(await search('joint')), ['dinner']);
  });

  test('search finds a category name', () async {
    expect(ids(await search('transport')), ['petrol']);
  });

  test('a blank search shows everything', () async {
    await search('swiggy');
    final s = await search('   ');
    expect(s.query, '');
    expect(ids(s), hasLength(4));
  });

  test('no match is a no-results state', () async {
    final s = await search('gas');
    expect(s.days, isEmpty);
    expect(s.noResults, isTrue);
  });

  test('typing waits 300 ms and only the last text is applied', () async {
    final seen = <String>[];
    final sub = bloc.stream.listen((s) => seen.add(s.query));
    bloc
      ..add(const ActivityQueryChanged('g'))
      ..add(const ActivityQueryChanged('ga'));
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(bloc.state.query, '');
    bloc.add(const ActivityQueryChanged('gas'));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    // 350 ms after the first key, but only 200 after the last.
    expect(bloc.state.query, '');
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(bloc.state.query, 'gas');
    await sub.cancel();
    expect(seen.where((q) => q.isNotEmpty), ['gas']);
  });

  test('swipe delete removes the row; Undo brings the same id back', () async {
    final veg = bloc.state.entries.firstWhere((e) => e.id == 'veg');
    bloc.add(ActivityEntryDeleted(veg));
    await bloc.stream.firstWhere((s) => !ids(s).contains('veg'));
    expect(toasts.state?.message, 'Deleted ₹450 Vegetables and milk');
    toasts.runAction();
    final back = await bloc.stream.firstWhere((s) => ids(s).contains('veg'));
    expect(back.entries.where((e) => e.id == 'veg'), hasLength(1));
  });

  test('swipe duplicate copies the entry to today with a new id', () async {
    final petrol = bloc.state.entries.firstWhere((e) => e.id == 'petrol');
    bloc.add(ActivityEntryDuplicated(petrol));
    final s = await bloc.stream.firstWhere((s) => s.entries.length == 5);
    final copy = s.entries.firstWhere(
      (e) => e.note == 'Petrol' && e.id != 'petrol',
    );
    expect(copy.occurredOn, DateTime.utc(2026, 12, 3));
    expect(copy.amount, petrol.amount);
    toasts.runAction();
    await bloc.stream.firstWhere((s) => s.entries.length == 4);
  });

  test('a transfer cannot be duplicated', () async {
    await entriesRepo.create(
      expense('settle', categoryId: 'x', rupees: 850).copyWith(
        kind: Kind.transfer,
        categoryId: null,
        paymentMode: null,
        payee: Payer.b,
      ),
    );
    await bloc.stream.firstWhere((s) => s.entries.any((e) => e.id == 'settle'));
    final transfer = bloc.state.entries.firstWhere((e) => e.id == 'settle');
    bloc.add(ActivityEntryDuplicated(transfer));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(
      (await entriesRepo.watchAll().first).where(
        (e) => e.kind == Kind.transfer,
      ),
      hasLength(1),
    );
    expect(toasts.state, isNull);
  });

  test('a day net is income minus spend', () {
    // 3 Dec spends 450 + 850; 1 Dec has only the salary.
    final days = {for (final d in bloc.state.days) d.day: d};
    expect(days[DateTime.utc(2026, 12, 3)]!.net, Paise.fromRupees(-1300));
    expect(days[DateTime.utc(2026, 12)]!.net, Paise.fromRupees(92000));
  });

  test(
    'duplicate is a hand-made app entry whatever the original was',
    () async {
      final groceries = await seeded('Groceries');
      await entriesRepo.create(
        expense(
          'csvrow',
          categoryId: groceries.id,
          rupees: 99,
          note: 'Imported',
        ).copyWith(source: EntrySource.csv),
      );
      await bloc.stream.firstWhere(
        (s) => s.entries.any((e) => e.id == 'csvrow'),
      );
      final csv = bloc.state.entries.firstWhere((e) => e.id == 'csvrow');
      bloc.add(ActivityEntryDuplicated(csv));
      final s = await bloc.stream.firstWhere(
        (s) => s.entries.any((e) => e.note == 'Imported' && e.id != 'csvrow'),
      );
      final copy = s.entries.firstWhere(
        (e) => e.note == 'Imported' && e.id != 'csvrow',
      );
      expect(copy.source, EntrySource.app);
    },
  );
}
