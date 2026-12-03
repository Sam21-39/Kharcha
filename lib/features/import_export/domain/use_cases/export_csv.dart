import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';

/// Header of `expenses.csv`: the Sheet's Expenses columns A to G in order
/// (spec §8.2), then what the Sheet has no column for. Transfers (settle-up)
/// are not exported (PRD Q9).
const kExpenseHeader = [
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
];

/// Header of `income.csv`: the Sheet's Income columns A to E in order, then
/// the extras.
const kIncomeHeader = [
  'Date',
  'Source',
  'Received by',
  'Amount (₹)',
  'Notes',
  'Entry source',
  'Kharcha ID',
];

/// Export date format, one the Sheet and a future import both read.
const kCsvDateFormat = 'dd-MMM-yyyy';

/// The two files of one export.
class CsvExport {
  /// Creates the pair.
  const new({required this.expenses, required this.income});

  /// Text of `expenses.csv`.
  final String expenses;

  /// Text of `income.csv`.
  final String income;
}

/// "1450" or "1450.50": plain decimals from integer maths, no ₹ and no
/// grouping, so a spreadsheet reads it as a number.
String csvAmount(Paise amount) {
  final rupees = amount.value ~/ 100;
  final paise = amount.value % 100;
  return paise == 0 ? '$rupees' : '$rupees.${paise.toString().padLeft(2, '0')}';
}

/// Text cell safe for spreadsheets: a leading = + - @ tab or CR gets a `'`
/// prefix so it is never run as a formula. An importer strips it again.
String csvText(String s) =>
    s.isNotEmpty && '=+-@\t\r'.contains(s[0]) ? "'$s" : s;

/// Builds both files for every entry from [from] to [to] (both months
/// included), oldest first. [cats] must include archived and deleted ones so
/// old entries keep their category name.
CsvExport exportCsv({
  required List<Entry> entries,
  required List<Category> cats,
  required PayerNames names,
  required MonthKey from,
  required MonthKey to,
}) {
  final date = DateFormat(kCsvDateFormat, 'en_US');
  final catName = {for (final c in cats) c.id: c.name};
  final first = from.firstDay;
  final last = to.lastDay;
  final inRange =
      entries
          .where(
            (e) => !e.occurredOn.isBefore(first) && !e.occurredOn.isAfter(last),
          )
          .toList()
        ..sort((a, b) {
          final byDate = a.occurredOn.compareTo(b.occurredOn);
          return byDate != 0 ? byDate : a.id.compareTo(b.id);
        });
  String who(Payer p) => csvText(names.name(p));
  final expenses = <List<String>>[kExpenseHeader];
  final income = <List<String>>[kIncomeHeader];
  for (final e in inRange) {
    if (e.kind == Kind.transfer) continue;
    if (e.kind == Kind.income) {
      income.add([
        date.format(e.occurredOn),
        csvText(e.incomeSource ?? ''),
        who(e.payer),
        csvAmount(e.amount),
        csvText(e.note ?? ''),
        e.source.db,
        e.id,
      ]);
    } else {
      expenses.add([
        date.format(e.occurredOn),
        csvText(e.note ?? ''),
        csvAmount(e.amount),
        csvText(catName[e.categoryId] ?? ''),
        who(e.payer),
        csvText(e.paymentMode ?? ''),
        '', // Notes (G): the app writes none, as in the Sheet sync.
        e.split.db,
        '', // Payee: transfers are not exported.
        e.source.db,
        e.id,
      ]);
    }
  }
  return CsvExport(expenses: csv.encode(expenses), income: csv.encode(income));
}
