import 'package:csv/csv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/entry_source.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/domain/split.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';
import 'package:kharcha/features/import_export/domain/use_cases/export_csv.dart';

const _names = PayerNames(nameA: 'Sumit', nameB: 'Sweta');

Category _cat(String id, String name) => Category(
  id: id,
  householdId: 'h',
  name: name,
  shortName: name,
  icon: 'home',
  group: CategoryGroup.essential,
  monthlyBudget: Paise.zero,
  sortOrder: 0,
);

final List<Category> _cats = [
  _cat('c1', 'Groceries & Daily Needs'),
  _cat('c2', 'Eating Out & Fun'),
];

Entry _e(
  String id, {
  Kind kind = Kind.expense,
  int paise = 145000,
  DateTime? on,
  Payer payer = Payer.a,
  String? categoryId = 'c1',
  String? source,
  Payer? payee,
  Split split = Split.both,
  String? mode = 'UPI',
  String? note,
  EntrySource entrySource = EntrySource.app,
}) => Entry(
  id: id,
  householdId: 'h',
  kind: kind,
  amount: Paise(paise),
  occurredOn: on ?? DateTime.utc(2026, 12, 3),
  payer: payer,
  categoryId: categoryId,
  incomeSource: source,
  payee: payee,
  split: split,
  paymentMode: mode,
  note: note,
  source: entrySource,
);

// Reads the files back the way an importer would: by header, names to slots,
// category names to ids.
List<Entry> _parse(CsvExport files) {
  final date = DateFormat(kCsvDateFormat, 'en_US');
  Payer slot(String n) => switch (n) {
    'Sumit' => Payer.a,
    'Sweta' => Payer.b,
    _ => Payer.j,
  };
  Paise amount(String s) {
    final parts = s.split('.');
    return Paise(
      int.parse(parts[0]) * 100 +
          (parts.length > 1 ? int.parse(parts[1].padRight(2, '0')) : 0),
    );
  }

  // Undo the export's formula guard: a leading ' before = + - @ is dropped.
  String unquote(String s) =>
      RegExp(r"^'[=+\-@\t\r]").hasMatch(s) ? s.substring(1) : s;
  String? blank(String s) => s.isEmpty ? null : unquote(s);
  final out = <Entry>[];
  for (final r in csv.decodeWithHeaders(files.expenses)) {
    final cat = r['Category']! as String;
    final payee = r['Payee']! as String;
    out.add(
      Entry(
        id: r['Kharcha ID']! as String,
        householdId: 'h',
        kind: payee.isEmpty ? Kind.expense : Kind.transfer,
        amount: amount(r['Amount (₹)']! as String),
        occurredOn: date.parseUtc(r['Date']! as String),
        payer: slot(r['Who paid']! as String),
        categoryId: _cats
            .where((c) => c.name == cat)
            .map((c) => c.id)
            .firstOrNull,
        payee: payee.isEmpty ? null : slot(payee),
        split: Split.fromDb(r['Split']! as String),
        paymentMode: blank(r['Payment mode']! as String),
        note: blank(r['What was it?']! as String),
        source: EntrySource.fromDb(r['Entry source']! as String),
      ),
    );
  }
  for (final r in csv.decodeWithHeaders(files.income)) {
    out.add(
      Entry(
        id: r['Kharcha ID']! as String,
        householdId: 'h',
        kind: Kind.income,
        amount: amount(r['Amount (₹)']! as String),
        occurredOn: date.parseUtc(r['Date']! as String),
        payer: slot(r['Received by']! as String),
        incomeSource: unquote(r['Source']! as String),
        note: blank(r['Notes']! as String),
        source: EntrySource.fromDb(r['Entry source']! as String),
      ),
    );
  }
  return out;
}

void main() {
  const from = MonthKey(2026, 11);
  const to = MonthKey(2026, 12);

  CsvExport run(List<Entry> entries, {MonthKey? a, MonthKey? b}) => exportCsv(
    entries: entries,
    cats: _cats,
    names: _names,
    from: a ?? from,
    to: b ?? to,
  );

  test('exported files re-parse to the same entries', () {
    final entries = [
      _e('1', note: 'Vegetables and milk'),
      _e('2', paise: 85050, payer: Payer.j, categoryId: 'c2', mode: 'Card'),
      // Commas, quotes, a line break and non-ASCII must survive quoting.
      _e(
        '3',
        note: 'Dinner, "Swiggy"\nFriday ₹ café',
        split: Split.self,
        entrySource: EntrySource.csv,
        on: DateTime.utc(2026, 11, 30),
      ),
      _e('4', categoryId: null, mode: null),
      _e(
        '5',
        kind: Kind.income,
        paise: 9200000,
        payer: Payer.b,
        categoryId: null,
        source: 'Salary',
        mode: null,
        note: 'Dec, salary',
      ),
    ];
    final back = _parse(run(entries));
    expect(back, hasLength(entries.length));
    for (final e in entries) {
      expect(back.singleWhere((b) => b.id == e.id), e, reason: 'entry ${e.id}');
    }
  });

  test('transfers are left out of both files (PRD Q9)', () {
    final files = run([
      _e('1'),
      _e(
        '2',
        kind: Kind.transfer,
        payee: Payer.b,
        categoryId: null,
        note: 'Settled up',
      ),
    ]);
    expect(csv.decode(files.expenses).skip(1).map((r) => r.last), ['1']);
    expect(csv.decode(files.income), hasLength(1));
    expect(files.expenses, isNot(contains('Settled up')));
  });

  test('formula starters get a leading quote and round-trip back', () {
    final entries = [
      _e('1', note: '=SUM(A1)'),
      _e('2', note: '-cmd'),
      _e('3', note: '+1', mode: '@x'),
      _e(
        '4',
        kind: Kind.income,
        categoryId: null,
        mode: null,
        source: '=HYPERLINK("x")',
        note: '-5',
      ),
    ];
    final files = run(entries);
    final row = csv.decode(files.expenses)[1];
    expect(row[1], "'=SUM(A1)");
    expect(csv.decode(files.expenses)[2][1], "'-cmd");
    expect(row[2], '1450', reason: 'amounts stay plain numbers');
    expect(csv.decode(files.income)[1][1], "'=HYPERLINK(\"x\")");
    final back = _parse(files);
    for (final e in entries) {
      expect(back.singleWhere((b) => b.id == e.id), e, reason: 'entry ${e.id}');
    }
  });

  test('columns follow the Sheet, extras after', () {
    final files = run([_e('1')]);
    expect(csv.decode(files.expenses).first, [
      'Date',
      'What was it?',
      'Amount (₹)',
      'Category',
      'Who paid',
      'Payment mode',
      'Notes',
      'Split',
      'Payee',
      'Entry source',
      'Kharcha ID',
    ]);
    expect(csv.decode(files.income).first, [
      'Date',
      'Source',
      'Received by',
      'Amount (₹)',
      'Notes',
      'Entry source',
      'Kharcha ID',
    ]);
    final row = csv.decode(files.expenses)[1];
    expect(row.take(6), [
      '03-Dec-2026',
      '',
      '1450',
      'Groceries & Daily Needs',
      'Sumit',
      'UPI',
    ]);
  });

  test('amounts are plain decimals: paise only when present', () {
    expect(csvAmount(const Paise(145000)), '1450');
    expect(csvAmount(const Paise(145050)), '1450.50');
    expect(csvAmount(const Paise(5)), '0.05');
    expect(csvAmount(const Paise(9200000)), '92000');
  });

  test('only the chosen months, oldest first', () {
    final files = run([
      _e('dec', on: DateTime.utc(2026, 12, 3)),
      _e('oct', on: DateTime.utc(2026, 10, 31)),
      _e('nov', on: DateTime.utc(2026, 11)),
      _e('jan', on: DateTime.utc(2027)),
    ]);
    final ids = csv.decode(files.expenses).skip(1).map((r) => r.last).toList();
    expect(ids, ['nov', 'dec']);
    expect(
      csv.decode(run([_e('x')], a: to, b: to).income),
      hasLength(1), // header only
    );
  });

  test('an archived category keeps its name on old entries', () {
    final files = exportCsv(
      entries: [_e('1')],
      cats: [_cat('c1', 'Gone').copyWith(archived: true)],
      names: _names,
      from: from,
      to: to,
    );
    expect(csv.decode(files.expenses)[1][3], 'Gone');
  });
}
