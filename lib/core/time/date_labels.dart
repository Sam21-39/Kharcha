import 'package:intl/intl.dart';

/// Calendar date at UTC midnight. Entry dates carry no time or zone.
///
/// A local [d] gives its own date. A UTC [d] with a time of day is an instant
/// (for example `clock.now().toUtc()`), so it gives the date on this phone's
/// calendar; before 05:30 in India its UTC date would be yesterday. A UTC
/// midnight is already a date and is kept.
// ponytail: an instant at exactly 00:00:00.000 UTC reads as a date.
DateTime dateOnly(DateTime d) {
  final isInstant =
      d.isUtc &&
      (d.hour != 0 ||
          d.minute != 0 ||
          d.second != 0 ||
          d.millisecond != 0 ||
          d.microsecond != 0);
  final day = isInstant ? d.toLocal() : d;
  return DateTime.utc(day.year, day.month, day.day);
}

/// "YYYY-MM-DD", the stored form of `occurred_on`.
String toIsoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Inverse of [toIsoDate].
DateTime fromIsoDate(String s) {
  final p = s.split('-');
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

/// "Today", "Yesterday", "3 Dec", or "3 Dec 2025" outside [today]'s year.
String dayLabel(DateTime date, DateTime today) {
  final days = dateOnly(today).difference(dateOnly(date)).inDays;
  if (days == 0) return 'Today';
  if (days == 1) return 'Yesterday';
  return DateFormat(date.year == today.year ? 'd MMM' : 'd MMM y').format(date);
}

/// "Today, 3 Dec", "Yesterday, 2 Dec", otherwise "1 Dec" (year added outside
/// [today]'s year). For list headings and date rows.
String dayHeading(DateTime date, DateTime today) {
  final label = dayLabel(date, today);
  return label == 'Today' || label == 'Yesterday'
      ? '$label, ${DateFormat('d MMM').format(date)}'
      : label;
}

/// "3 Dec, 9:42 pm": an instant on this phone's clock, lowercase am/pm, for
/// "Saved ..." footers.
String savedAtLabel(DateTime at) {
  final local = at.toLocal();
  return '${DateFormat('d MMM, h:mm').format(local)} '
      '${local.hour < 12 ? 'am' : 'pm'}';
}

/// "1st", "2nd", "3rd", "4th", "11th", "22nd" for a day of the month.
String ordinal(int n) {
  final teen = n % 100 >= 11 && n % 100 <= 13;
  final suffix = teen
      ? 'th'
      : switch (n % 10) {
          1 => 'st',
          2 => 'nd',
          3 => 'rd',
          _ => 'th',
        };
  return '$n$suffix';
}
