import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/budgets/domain/month_status.dart';
import 'package:kharcha/features/budgets/domain/use_cases/compute_month_summary.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/domain/split.dart';
import 'package:kharcha/features/settle_up/domain/use_cases/compute_settle_up.dart';

import '../budgets/top_budgets_test.dart' show cat;

Entry paid(
  String id,
  Payer who,
  int rupees, {
  Split split = Split.both,
  Kind kind = Kind.expense,
  Payer? payee,
}) => Entry(
  id: id,
  householdId: 'h',
  kind: kind,
  amount: Paise.fromRupees(rupees),
  occurredOn: DateTime.utc(2026, 12, 3),
  payer: who,
  payee: payee,
  split: split,
  categoryId: kind == Kind.expense ? 'c' : null,
);

void main() {
  // A is Sumit, B is Sweta.
  final sample = [paid('g', Payer.b, 3200), paid('e', Payer.a, 1500)];

  test('the sample: Sweta 3,200, Sumit 1,500 -> Sumit owes Sweta 850', () {
    final s = computeSettleUp(sample);
    expect(s.balance, Paise.fromRupees(-850)); // negative: A owes B
    expect(s.sharedTotal, Paise.fromRupees(4700));
  });

  test('positive means B owes A', () {
    final s = computeSettleUp([paid('x', Payer.a, 1000)]);
    expect(s.balance, Paise.fromRupees(500));
  });

  test('Joint-paid, just-me and income entries do not count', () {
    final s = computeSettleUp([
      ...sample,
      paid('j', Payer.j, 9000),
      paid('m', Payer.a, 7000, split: Split.self),
      paid('i', Payer.a, 5000, kind: Kind.income),
    ]);
    expect(s.balance, Paise.fromRupees(-850));
    expect(s.sharedTotal, Paise.fromRupees(4700));
  });

  test('a transfer from the debtor nets the balance to zero', () {
    final settled = computeSettleUp([
      ...sample,
      paid('t', Payer.a, 850, kind: Kind.transfer, payee: Payer.b),
    ]);
    expect(settled.balance, Paise.zero);
    // Same the other way round.
    final back = computeSettleUp([
      paid('x', Payer.a, 1000),
      paid('t', Payer.b, 500, kind: Kind.transfer, payee: Payer.a),
    ]);
    expect(back.balance, Paise.zero);
  });

  test('a part payment leaves the rest; an overpayment flips the owner', () {
    final part = computeSettleUp([
      ...sample,
      paid('t', Payer.a, 300, kind: Kind.transfer, payee: Payer.b),
    ]);
    expect(part.balance, Paise.fromRupees(-550));
    final over = computeSettleUp([
      ...sample,
      paid('t', Payer.a, 1000, kind: Kind.transfer, payee: Payer.b),
    ]);
    expect(over.balance, Paise.fromRupees(150));
  });

  group('odd paise difference', () {
    Entry p(String id, Payer who, int paise) =>
        paid(id, who, 0).copyWith(amount: Paise(paise));
    Entry send(Payer from, int paise) =>
        paid('t', from, 0, kind: Kind.transfer).copyWith(
          amount: Paise(paise),
          payee: from == Payer.a ? Payer.b : Payer.a,
        );

    test('1 paise apart is square; 3 apart is 1, the same either way', () {
      Paise ahead(Payer who, int by) => computeSettleUp([
        p('a', who, 10000 + by),
        p('b', who == Payer.a ? Payer.b : Payer.a, 10000),
      ]).balance;
      expect(ahead(Payer.a, 1), Paise.zero);
      expect(ahead(Payer.b, 1), Paise.zero);
      final aAhead = ahead(Payer.a, 3);
      final bAhead = ahead(Payer.b, 3);
      expect(aAhead, const Paise(1));
      expect(bAhead, const Paise(-1));
    });

    test('settling the rounded balance reaches exactly 0', () {
      for (final extra in [1, 3, 101]) {
        final aAhead = [p('a', Payer.a, 20000 + extra), p('b', Payer.b, 20000)];
        final bAhead = [p('a', Payer.a, 20000), p('b', Payer.b, 20000 + extra)];
        final owedToA = computeSettleUp(aAhead).balance;
        final owedToB = computeSettleUp(bAhead).balance;
        expect(owedToA, -owedToB, reason: 'symmetric, $extra');
        expect(
          computeSettleUp([...aAhead, send(Payer.b, owedToA.value.abs())])
              .balance,
          Paise.zero,
          reason: 'B pays A, $extra',
        );
        expect(
          computeSettleUp([...bAhead, send(Payer.a, owedToB.value.abs())])
              .balance,
          Paise.zero,
          reason: 'A pays B, $extra',
        );
      }
    });
  });

  test('settleEntries lists counted spends and transfers only', () {
    final lines = settleEntries([
      ...sample,
      paid('j', Payer.j, 9000),
      paid('m', Payer.a, 7000, split: Split.self),
      paid('t', Payer.a, 850, kind: Kind.transfer, payee: Payer.b),
    ]);
    expect(lines.map((e) => e.id), ['g', 'e', 't']);
  });

  test('transfers are not spend: the month summary ignores them', () {
    const month = MonthKey(2026, 12);
    final c = cat('c', 10000);
    Paise spent(List<Entry> es) => computeMonthSummary(
      monthEntries: es,
      cats: [c],
      today: DateTime.utc(2026, 12, 3),
      month: month,
    ).spent;
    final withTransfer = [
      ...sample,
      paid('t', Payer.a, 850, kind: Kind.transfer, payee: Payer.b),
    ];
    expect(spent(withTransfer), spent(sample));
    expect(
      computeMonthSummary(
        monthEntries: withTransfer,
        cats: [c],
        today: DateTime.utc(2026, 12, 3),
        month: month,
      ).status,
      MonthStatus.onTrack,
    );
  });
}
