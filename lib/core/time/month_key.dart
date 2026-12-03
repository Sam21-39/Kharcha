import 'package:freezed_annotation/freezed_annotation.dart' show immutable;
import 'package:kharcha/core/time/date_labels.dart';

/// A calendar month. Value type, ordered, printed as "2026-12".
@immutable
final class MonthKey implements Comparable<MonthKey> {
  /// [month] is 1-12.
  const new(this.year, this.month)
    : assert(month >= 1 && month <= 12, 'month must be 1-12');

  /// The month containing [d].
  factory fromDate(DateTime d) => MonthKey(d.year, d.month);

  /// Parses "YYYY-MM". Throws [FormatException] for anything else.
  factory parse(String s) {
    final m = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(s);
    final month = m == null ? 0 : int.parse(m[2]!);
    if (month < 1 || month > 12) {
      throw FormatException('Not a YYYY-MM month', s);
    }
    return MonthKey(int.parse(m![1]!), month);
  }

  /// Calendar year.
  final int year;

  /// Month number, 1-12.
  final int month;

  /// First day of the month.
  DateTime get firstDay => DateTime.utc(year, month);

  /// Last day of the month.
  DateTime get lastDay => DateTime.utc(year, month + 1, 0);

  /// Following month.
  MonthKey get next => MonthKey(month == 12 ? year + 1 : year, month % 12 + 1);

  /// Preceding month.
  MonthKey get previous =>
      MonthKey(month == 1 ? year - 1 : year, month == 1 ? 12 : month - 1);

  /// Stored text of the first day, inclusive range start.
  String get startIso => toIsoDate(firstDay);

  /// Stored text of the next month's first day, exclusive range end.
  String get endIso => toIsoDate(next.firstDay);

  /// Whether [today] falls inside this month.
  bool isCurrent(DateTime today) => this == MonthKey.fromDate(today);

  @override
  int compareTo(MonthKey other) =>
      year != other.year ? year - other.year : month - other.month;

  @override
  bool operator ==(Object other) =>
      other is MonthKey && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';
}
