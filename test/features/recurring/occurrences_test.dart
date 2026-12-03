import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/entry_source.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/recurring/data/recurring_mapper.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';
import 'package:kharcha/features/recurring/domain/use_cases/occurrences.dart';

RecurringRule rule({
  int day = 10,
  DateTime? startsOn,
  DateTime? endsOn,
  List<MonthKey> skipped = const [],
  bool paused = false,
  Kind kind = Kind.expense,
}) => RecurringRule(
  id: 'r1',
  householdId: 'h',
  template: RecurringTemplate(
    kind: kind,
    amount: Paise.fromRupees(1199),
    payer: Payer.b,
    categoryId: 'c',
  ),
  dayOfMonth: day,
  startsOn: startsOn ?? DateTime.utc(2026, 10),
  endsOn: endsOn,
  skippedMonths: skipped,
  paused: paused,
);

List<String> due(RecurringRule r, DateTime today) =>
    dueMonths(r, today).map((m) => '$m').toList();

void main() {
  group('dueMonths', () {
    test('nothing before the day, the month on the day', () {
      final r = rule(startsOn: DateTime.utc(2026, 12));
      expect(due(r, DateTime.utc(2026, 12, 9)), isEmpty);
      expect(due(r, DateTime.utc(2026, 12, 10)), ['2026-12']);
      expect(due(r, DateTime.utc(2026, 12, 31)), ['2026-12']);
    });

    test('backfills every month from starts_on, oldest first', () {
      expect(due(rule(), DateTime.utc(2026, 12, 3)), ['2026-10', '2026-11']);
      expect(due(rule(), DateTime.utc(2026, 12, 10)), [
        '2026-10',
        '2026-11',
        '2026-12',
      ]);
    });

    test('rolls over the year', () {
      final r = rule(startsOn: DateTime.utc(2026, 11, 5));
      expect(due(r, DateTime.utc(2027, 2, 10)), [
        '2026-11',
        '2026-12',
        '2027-01',
        '2027-02',
      ]);
    });

    test('starts_on later in the month than the day waits a month', () {
      final r = rule(startsOn: DateTime.utc(2026, 10, 11));
      expect(due(r, DateTime.utc(2026, 12, 10)), ['2026-11', '2026-12']);
    });

    test('day 28 reaches every month, February of a leap year too', () {
      final r = rule(day: 28, startsOn: DateTime.utc(2027, 12));
      expect(due(r, DateTime.utc(2028, 2, 27)), ['2027-12', '2028-01']);
      expect(due(r, DateTime.utc(2028, 2, 28)), [
        '2027-12',
        '2028-01',
        '2028-02',
      ]);
      expect(
        occurrenceDate(r, const MonthKey(2028, 2)),
        DateTime.utc(2028, 2, 28),
      );
    });

    test('skipped months are left out', () {
      final r = rule(skipped: [const MonthKey(2026, 11)]);
      expect(due(r, DateTime.utc(2026, 12, 10)), ['2026-10', '2026-12']);
    });

    test('a paused rule has nothing due', () {
      expect(due(rule(paused: true), DateTime.utc(2026, 12, 10)), isEmpty);
    });

    test('ends_on is inclusive', () {
      final r = rule(endsOn: DateTime.utc(2026, 11, 10));
      expect(due(r, DateTime.utc(2026, 12, 20)), ['2026-10', '2026-11']);
      final before = rule(endsOn: DateTime.utc(2026, 11, 9));
      expect(due(before, DateTime.utc(2026, 12, 20)), ['2026-10']);
    });

    test('starts_on in the future has nothing yet', () {
      final r = rule(startsOn: DateTime.utc(2027));
      expect(due(r, DateTime.utc(2026, 12, 31)), isEmpty);
    });
  });

  group('nextDue', () {
    test('later this month, else next month, today excluded', () {
      final r = rule(startsOn: DateTime.utc(2026, 10));
      expect(nextDue(r, DateTime.utc(2026, 12, 3)), DateTime.utc(2026, 12, 10));
      expect(nextDue(r, DateTime.utc(2026, 12, 10)), DateTime.utc(2027, 1, 10));
      expect(nextDue(r, DateTime.utc(2026, 12, 31)), DateTime.utc(2027, 1, 10));
    });

    test('skips skipped months', () {
      final r = rule(skipped: [const MonthKey(2026, 12)]);
      expect(nextDue(r, DateTime.utc(2026, 12, 3)), DateTime.utc(2027, 1, 10));
    });

    test('none when paused or finished', () {
      expect(nextDue(rule(paused: true), DateTime.utc(2026, 12, 3)), isNull);
      final done = rule(endsOn: DateTime.utc(2026, 12));
      expect(nextDue(done, DateTime.utc(2026, 12, 3)), isNull);
    });

    test('waits for starts_on', () {
      final r = rule(startsOn: DateTime.utc(2027, 3));
      expect(nextDue(r, DateTime.utc(2026, 12, 3)), DateTime.utc(2027, 3, 10));
    });
  });

  group('ruleFromEntry', () {
    Entry entry(DateTime on, {Kind kind = Kind.expense}) => Entry(
      id: 'e',
      householdId: 'h',
      kind: kind,
      amount: Paise.fromRupees(500),
      occurredOn: on,
      payer: Payer.a,
      categoryId: 'c',
      note: 'Rent',
    );

    test('starts next month, same day, template from the entry', () {
      final r = ruleFromEntry(entry(DateTime.utc(2026, 12, 3)), 'rid');
      expect(r.id, 'rid');
      expect(r.dayOfMonth, 3);
      expect(r.startsOn, DateTime.utc(2027));
      expect(r.template.amount, Paise.fromRupees(500));
      expect(r.template.note, 'Rent');
      expect(r.template.paymentMode, kAutoDebit);
    });

    test('days 29 to 31 become 28; December rolls to January', () {
      final r = ruleFromEntry(entry(DateTime.utc(2026, 12, 31)), 'rid');
      expect(r.dayOfMonth, 28);
      expect(r.startsOn, DateTime.utc(2027));
    });

    test('income keeps no payment mode', () {
      final r = ruleFromEntry(
        entry(DateTime.utc(2026, 12), kind: Kind.income),
        'rid',
      );
      expect(r.template.kind, Kind.income);
      expect(r.template.paymentMode, isNull);
    });

    test('a transfer cannot repeat', () {
      expect(
        () => ruleFromEntry(
          entry(DateTime.utc(2026, 12), kind: Kind.transfer),
          'rid',
        ),
        throwsArgumentError,
      );
    });
  });

  test('occurrenceEntry is a recurring entry of the rule, template kind', () {
    final r = rule(kind: Kind.income);
    final e = occurrenceEntry(r, const MonthKey(2026, 12), 'oid');
    expect(e.id, 'oid');
    expect(e.kind, Kind.income);
    expect(e.source, EntrySource.recurring);
    expect(e.recurringRuleId, 'r1');
    expect(e.occurredOn, DateTime.utc(2026, 12, 10));
    expect(e.amount, Paise.fromRupees(1199));
  });

  group('mapper', () {
    test('template and skipped months round-trip', () {
      final r = rule(
        skipped: [const MonthKey(2027, 1), const MonthKey(2026, 11)],
      );
      expect(templateFromJson(templateToJson(r.template)), r.template);
      expect(skippedToJson(r.skippedMonths), '["2026-11-01","2027-01-01"]');
      expect(skippedFromJson('["2026-11-01"]'), [const MonthKey(2026, 11)]);
    });
  });
}
