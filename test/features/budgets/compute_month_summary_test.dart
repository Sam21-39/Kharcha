import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/budgets/domain/month_status.dart';
import 'package:kharcha/features/budgets/domain/month_summary.dart';
import 'package:kharcha/features/budgets/domain/use_cases/compute_month_summary.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';

const dec = MonthKey(2026, 12);
final today = DateTime(2026, 12, 3);

Category cat(String id, CategoryGroup g, int budgetPaise) => Category(
  id: id,
  householdId: 'h',
  name: id,
  shortName: id,
  icon: 'home',
  group: g,
  monthlyBudget: Paise(budgetPaise),
  sortOrder: 0,
);

Entry exp(int paise, {String cat = 'need', Kind kind = Kind.expense}) => Entry(
  id: '$paise$cat${kind.db}',
  householdId: 'h',
  kind: kind,
  amount: Paise(paise),
  occurredOn: DateTime.utc(2026, 12, 2),
  payer: Payer.a,
  categoryId: kind == Kind.expense ? cat : null,
);

MonthSummary run(
  List<Entry> es, {
  List<Category>? cats,
  DateTime? now,
  MonthKey month = dec,
}) {
  return computeMonthSummary(
    monthEntries: es,
    cats: cats ?? [cat('need', CategoryGroup.essential, 1000000)],
    today: now ?? today,
    month: month,
  );
}

void main() {
  test('no budget', () {
    final s = run([exp(5000)], cats: [cat('need', CategoryGroup.essential, 0)]);
    expect(s.status, MonthStatus.noBudget);
    expect(s.spent, const Paise(5000));
    expect(s.left, const Paise(-5000));
    expect(s.okPerDay, Paise.zero);
  });

  test('no categories at all', () {
    expect(run([], cats: []).status, MonthStatus.noBudget);
  });

  test('84.9% is on track, 85% is almost', () {
    expect(run([exp(849999)]).status, MonthStatus.onTrack);
    expect(run([exp(850000)]).status, MonthStatus.almost);
  });

  test('100% is still almost, one paise over is over', () {
    expect(run([exp(1000000)]).status, MonthStatus.almost);
    final over = run([exp(1000001)]);
    expect(over.status, MonthStatus.over);
    expect(over.left, const Paise(-1));
    expect(over.okPerDay, Paise.zero);
  });

  test('nothing spent', () {
    final s = run([]);
    expect(s.status, MonthStatus.onTrack);
    expect(s.left, const Paise(1000000));
  });

  test('okPerDay counts today: Dec 3 leaves 29 days', () {
    final s = run([exp(100000)]);
    expect(s.left, const Paise(900000));
    expect(s.okPerDay, const Paise(900000 ~/ 29));
  });

  test('last day of month has one day left', () {
    final s = run([], now: DateTime(2026, 12, 31));
    expect(s.okPerDay, const Paise(1000000));
  });

  test('past and future months have no per-day figure', () {
    expect(run([], month: dec.previous).okPerDay, Paise.zero);
    expect(run([], month: dec.next).okPerDay, Paise.zero);
    expect(run([exp(50)], month: dec.previous).status, MonthStatus.onTrack);
  });

  test('savings excluded from spent and budget, counted as saved', () {
    final cats = [
      cat('need', CategoryGroup.essential, 1000000),
      cat('want', CategoryGroup.lifestyle, 500000),
      cat('sip', CategoryGroup.savings, 800000),
    ];
    final s = run([exp(200000), exp(700000, cat: 'sip')], cats: cats);
    expect(s.spent, const Paise(200000));
    expect(s.saved, const Paise(700000));
    expect(s.left, const Paise(1300000));
    expect(s.status, MonthStatus.onTrack);
  });

  test('income and transfers do not count as spending', () {
    final s = run([
      exp(900000),
      exp(9200000, kind: Kind.income),
      exp(85000, kind: Kind.transfer),
    ]);
    expect(s.income, const Paise(9200000));
    expect(s.spent, const Paise(900000));
    expect(s.saved, Paise.zero);
  });

  test('expense in an unknown category counts as spending', () {
    expect(run([exp(100, cat: 'gone')]).spent, const Paise(100));
  });

  test(
    'archived categories add no budget but their group still classifies',
    () {
      final cats = [
        cat('need', CategoryGroup.essential, 1000000),
        cat('old', CategoryGroup.lifestyle, 400000).copyWith(archived: true),
        cat('oldsip', CategoryGroup.savings, 0).copyWith(archived: true),
      ];
      final s = run([
        exp(100000, cat: 'old'),
        exp(50000, cat: 'oldsip'),
      ], cats: cats);
      expect(s.spent, const Paise(100000));
      expect(s.saved, const Paise(50000));
      expect(s.left, const Paise(900000));
    },
  );
}
