import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/import_export/domain/use_cases/export_csv.dart';
import 'package:kharcha/features/settle_up/presentation/cubit/settle_up_cubit.dart';
import 'package:kharcha/features/settle_up/presentation/cubit/settle_up_state.dart';

import '../../support/test_env.dart';

void main() {
  late SettleUpCubit cubit;

  setUp(() async {
    await setUpEnv(nameA: 'Sumit', nameB: 'Sweta');
    cubit = getIt<SettleUpCubit>();
  });
  tearDown(() async {
    await cubit.close();
    await tearDownEnv();
  });

  // Sweta (B) paid 3,200 for both, Sumit (A) 1,500.
  Future<void> seedSample() async {
    final groceries = await seeded('Groceries');
    final bills = await seeded('Bills');
    await entriesRepo.create(
      expense('g', categoryId: groceries.id, rupees: 3200, payer: Payer.b),
    );
    await entriesRepo.create(
      expense(
        'e',
        categoryId: bills.id,
        rupees: 1500,
        note: 'Electricity bill',
      ),
    );
  }

  Future<SettleUpState> until(bool Function(SettleUpState) test) =>
      cubit.stream.firstWhere((s) => s.loaded && test(s));

  test('empty month: square, nothing to settle', () async {
    cubit.start();
    final s = await until((_) => true);
    expect(s.settle.balance, Paise.zero);
    expect(s.debtor, isNull);
    expect(s.lines, isEmpty);
    await cubit.markSettled();
    expect(await entriesRepo.watchAll().first, isEmpty);
    expect(toasts.state, isNull);
  });

  test(
    'the sample: Sumit owes Sweta ₹850, lines and names from profile',
    () async {
      await seedSample();
      cubit.start();
      final s = await until((s) => s.lines.length == 2);
      expect(s.settle.balance, Paise.fromRupees(-850));
      expect(s.settle.sharedTotal, Paise.fromRupees(4700));
      expect(s.debtor, Payer.a);
      expect(s.creditor, Payer.b);
      expect(s.names.name(s.debtor!), 'Sumit');
      expect(s.names.name(s.creditor!), 'Sweta');
      expect(s.lines.first.category?.shortName, 'Groceries');
    },
  );

  test(
    'Mark as settled writes the transfer; balance 0; Undo restores 850',
    () async {
      await seedSample();
      cubit.start();
      await until((s) => s.lines.length == 2);

      await cubit.markSettled();
      final settled = await until((s) => s.settle.balance == Paise.zero);
      expect(settled.lines.map((l) => l.entry.kind), contains(Kind.transfer));

      final transfers = (await entriesRepo.watchAll().first)
          .where((e) => e.kind == Kind.transfer)
          .toList();
      expect(transfers, hasLength(1));
      final t = transfers.single;
      expect(t.amount, Paise.fromRupees(850));
      expect(t.payer, Payer.a); // Sumit, who owed, sent it
      expect(t.payee, Payer.b); // to Sweta
      expect(t.categoryId, isNull);
      expect(t.occurredOn, DateTime.utc(2026, 12, 3));

      expect(toasts.state?.message, 'Marked settled. ₹850 transfer added.');
      expect(toasts.state?.actionLabel, 'Undo');
      toasts.runAction();
      final restored = await until(
        (s) => s.settle.balance == Paise.fromRupees(-850),
      );
      expect(restored.lines, hasLength(2));
    },
  );

  test('two taps in a row write one transfer', () async {
    await seedSample();
    cubit.start();
    await until((s) => s.lines.length == 2);
    await Future.wait([cubit.markSettled(), cubit.markSettled()]);
    final n = (await entriesRepo.watchAll().first)
        .where((e) => e.kind == Kind.transfer)
        .length;
    expect(n, 1);
  });

  Future<int> transfers() async => (await entriesRepo.watchAll().first)
      .where((e) => e.kind == Kind.transfer)
      .length;

  test('two taps one after the other write one transfer', () async {
    await seedSample();
    cubit.start();
    await until((s) => s.lines.length == 2);
    await cubit.markSettled();
    await cubit.markSettled();
    expect(await transfers(), 1);
    bool done(SettleUpState s) => s.settle.balance == Paise.zero && !s.settling;
    if (!done(cubit.state)) await until(done);
    await cubit.markSettled();
    expect(await transfers(), 1);
  });

  test('past the last day of the month, the transfer stays in it', () async {
    var now = DateTime(2026, 12, 31, 23, 30);
    final late = SettleUpCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      toasts,
      Clock(() => now),
    );
    addTearDown(late.close);
    await seedSample();
    late.start();
    await late.stream.firstWhere((s) => s.loaded && s.lines.length == 2);
    now = DateTime(2027, 1, 1, 0, 5);
    await late.markSettled();
    final t = (await entriesRepo.watchAll().first).firstWhere(
      (e) => e.kind == Kind.transfer,
    );
    expect(t.occurredOn, DateTime.utc(2026, 12, 31));
  });

  test('B owes A: the transfer goes from B to A', () async {
    final groceries = await seeded('Groceries');
    await entriesRepo.create(
      expense('x', categoryId: groceries.id, rupees: 1000),
    );
    cubit.start();
    await until((s) => s.settle.balance == Paise.fromRupees(500));
    await cubit.markSettled();
    final t = (await entriesRepo.watchAll().first).firstWhere(
      (e) => e.kind == Kind.transfer,
    );
    expect((t.payer, t.payee), (Payer.b, Payer.a));
    expect(t.amount, Paise.fromRupees(500));
  });

  test('transfers stay out of the CSV export (Q9)', () async {
    await seedSample();
    cubit.start();
    await until((s) => s.lines.length == 2);
    await cubit.markSettled();
    await until((s) => s.settle.balance == Paise.zero);
    final out = exportCsv(
      entries: await entriesRepo.watchAll().first,
      cats: await categoriesRepo.watchAll(includeDeleted: true).first,
      names: cubit.state.names,
      from: const MonthKey(2026, 12),
      to: const MonthKey(2026, 12),
    );
    // Header plus the two real spends.
    expect(out.expenses.trim().split('\r\n'), hasLength(3));
    expect(out.expenses, isNot(contains('850')));
  });
}
