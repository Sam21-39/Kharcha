import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/day_ticker.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';
import 'package:kharcha/features/recurring/domain/use_cases/generate_recurring.dart';
import 'package:kharcha/features/recurring/presentation/cubit/recurring_cubit.dart';
import 'package:kharcha/features/recurring/presentation/cubit/recurring_state.dart';

import '../../support/test_env.dart';

void main() {
  late RecurringCubit cubit;
  late RecurringRepository repo;

  setUp(() async {
    await setUpEnv(nameA: 'Sumit', nameB: 'Sweta');
    repo = getIt<RecurringRepository>();
    cubit = getIt<RecurringCubit>();
  });
  tearDown(() async {
    await cubit.close();
    await tearDownEnv();
  });

  Future<RecurringRule> add(
    String id, {
    required int day,
    String? note,
    Kind kind = Kind.expense,
    int rupees = 1199,
    DateTime? startsOn,
    bool paused = false,
  }) async {
    final cat = await seeded('Bills');
    final r = RecurringRule(
      id: id,
      householdId: 'h',
      template: RecurringTemplate(
        kind: kind,
        amount: Paise.fromRupees(rupees),
        payer: Payer.b,
        categoryId: kind == Kind.expense ? cat.id : null,
        incomeSource: kind == Kind.income ? 'Salary' : null,
        note: note,
      ),
      dayOfMonth: day,
      startsOn: startsOn ?? DateTime.utc(2026, 10),
      paused: paused,
    );
    await repo.upsert(r);
    return r;
  }

  Future<RecurringState> until(bool Function(RecurringState) test) =>
      cubit.stream.firstWhere((s) => s.loaded && test(s));

  test('empty: loaded, no rules, no next', () async {
    cubit.start();
    final s = await until((_) => true);
    expect(s.rules, isEmpty);
    expect(s.next, isNull);
  });

  test('Next is the nearest due rule; titles from note or category', () async {
    await add('loan', day: 1, note: 'Home loan EMI', rupees: 45000);
    await add('bill', day: 10, note: 'Mobile + broadband');
    await add('pay', day: 25, kind: Kind.income, rupees: 92000);
    cubit.start();
    final s = await until((s) => s.rules.length == 3);
    // Today is 3 Dec 2026.
    expect(s.next!.rule.id, 'bill');
    expect(s.next!.date, DateTime.utc(2026, 12, 10));
    expect(s.titleOf(s.next!.rule), 'Mobile + broadband');
    expect(s.expenses.map((r) => r.id), ['loan', 'bill']);
    expect(s.income.map((r) => r.id), ['pay']);
    expect(s.titleOf(s.income.single), 'Salary');
    expect(s.names.name(Payer.b), 'Sweta');
  });

  test('a paused rule is not the Next one', () async {
    await add('bill', day: 10, paused: true);
    await add('other', day: 20);
    cubit.start();
    final s = await until((s) => s.rules.length == 2);
    expect(s.next!.rule.id, 'other');
  });

  test('Skip adds the month of the next entry; Undo removes it', () async {
    final r = await add('bill', day: 10, note: 'Mobile');
    cubit.start();
    await until((s) => s.rules.length == 1);
    expect(cubit.skipTarget(r), const MonthKey(2026, 12));
    await cubit.skipNext(r);
    final skipped = await until((s) => s.rules.single.skippedMonths.isNotEmpty);
    expect(skipped.rules.single.skippedMonths, [const MonthKey(2026, 12)]);
    expect(skipped.next!.date, DateTime.utc(2027, 1, 10));
    expect(toasts.state?.message, 'Skipping December for Mobile');
    await toasts.state!.onAction!();
    await until((s) => s.rules.single.skippedMonths.isEmpty);
  });

  test('Skip when today is past the day skips next month', () async {
    final r = await add('bill', day: 2);
    cubit.start();
    await until((s) => s.rules.length == 1);
    expect(cubit.skipTarget(r), const MonthKey(2027, 1));
  });

  test('Pause stops generation; Resume does not catch up', () async {
    final r = await add('bill', day: 10, startsOn: DateTime.utc(2026, 8));
    final gen = getIt<GenerateRecurring>();
    await gen();
    // Aug to Nov 2026 added when today was 3 Dec? Only up to this month's day.
    cubit.start();
    await until((s) => s.rules.length == 1);
    await cubit.togglePause(r);
    final paused = await until((s) => s.rules.single.paused);
    expect(await gen(), 0);
    // The user deletes November's entry, then resumes: it is not brought back
    // (the generator leaves a deleted id alone), and need not be skipped.
    await entriesRepo.softDelete(
      getIt<IdGenerator>().recurringId('bill', const MonthKey(2026, 11)),
    );
    await cubit.togglePause(paused.rules.single);
    final resumed = await until((s) => !s.rules.single.paused);
    expect(resumed.rules.single.skippedMonths, isEmpty);
    expect(await gen(), 0);
    expect(await entriesRepo.watchAll().first, hasLength(3));
  });

  test('Resume skips months with no row; repeats do not grow it', () async {
    // Nothing generated yet: Aug to Nov have no row at all.
    var rule = await add('bill', day: 10, startsOn: DateTime.utc(2026, 8));
    cubit.start();
    await until((s) => s.rules.length == 1);
    for (var i = 0; i < 2; i++) {
      await cubit.togglePause(rule);
      rule = (await until((s) => s.rules.single.paused)).rules.single;
      await cubit.togglePause(rule);
      rule = (await until((s) => !s.rules.single.paused)).rules.single;
      expect(rule.skippedMonths, hasLength(4), reason: 'cycle $i');
    }
  });

  test('a new day republishes today', () async {
    await cubit.close();
    var now = kNow;
    await getIt.unregister<Clock>();
    getIt.registerSingleton<Clock>(Clock(() => now));
    cubit = getIt<RecurringCubit>()..start();
    final first = await until((s) => s.loaded);
    expect(first.today, DateTime.utc(2026, 12, 3));
    now = DateTime(2026, 12, 4, 0, 0, 5);
    getIt<DayTicker>().fire();
    final next = await until((s) => s.today == DateTime.utc(2026, 12, 4));
    expect(next.today, DateTime.utc(2026, 12, 4));
  });

  test('Delete removes the rule, keeps its entries, Undo restores', () async {
    final r = await add('bill', day: 2, note: 'Mobile');
    await getIt<GenerateRecurring>()();
    cubit.start();
    await until((s) => s.rules.length == 1);
    await cubit.delete(r);
    await until((s) => s.rules.isEmpty);
    expect(await entriesRepo.watchAll().first, isNotEmpty);
    expect(toasts.state?.message, 'Deleted Mobile');
    await toasts.state!.onAction!();
    await until((s) => s.rules.length == 1);
  });

  test('save writes an edited rule', () async {
    final r = await add('bill', day: 10);
    cubit.start();
    await until((s) => s.rules.length == 1);
    expect(await cubit.save(r.copyWith(dayOfMonth: 12)), isTrue);
    final s = await until((s) => s.rules.single.dayOfMonth == 12);
    expect(s.rules.single.dayOfMonth, 12);
  });

  test('a failing write toasts and returns false', () async {
    final r = await add('bill', day: 10);
    // A rule with an impossible day is refused by the table's check.
    expect(await cubit.save(r.copyWith(dayOfMonth: 31)), isFalse);
    expect(toasts.state?.kind, ToastKind.failed);
  });
}
