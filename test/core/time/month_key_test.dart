import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/core/time/month_key.dart';

void main() {
  test('MonthKey navigation and ranges', () {
    const dec = MonthKey(2026, 12);
    expect(dec.next, const MonthKey(2027, 1));
    expect(dec.previous, const MonthKey(2026, 11));
    expect(const MonthKey(2027, 1).previous, dec);
    expect(dec.lastDay, DateTime.utc(2026, 12, 31));
    expect(const MonthKey(2028, 2).lastDay.day, 29);
    expect(dec.startIso, '2026-12-01');
    expect(dec.endIso, '2027-01-01');
    expect(dec.toString(), '2026-12');
    expect(MonthKey.parse('2026-12'), dec);
    expect(dec.hashCode, const MonthKey(2026, 12).hashCode);
    expect(dec.compareTo(const MonthKey(2027, 1)), lessThan(0));
  });

  test('isCurrent', () {
    const dec = MonthKey(2026, 12);
    expect(dec.isCurrent(DateTime(2026, 12, 31)), isTrue);
    expect(dec.isCurrent(DateTime(2027)), isFalse);
  });

  test('iso date round trip', () {
    expect(toIsoDate(DateTime.utc(2026, 1, 5)), '2026-01-05');
    expect(fromIsoDate('2026-01-05'), DateTime.utc(2026, 1, 5));
  });

  test('day labels', () {
    final today = DateTime.utc(2026, 12, 3);
    expect(dayLabel(DateTime.utc(2026, 12, 3), today), 'Today');
    expect(dayLabel(DateTime.utc(2026, 12, 2), today), 'Yesterday');
    expect(dayLabel(DateTime.utc(2026, 11, 3), today), '3 Nov');
    expect(dayLabel(DateTime.utc(2025, 12, 3), today), '3 Dec 2025');
  });

  test('month must be 1-12', () {
    int m(int v) => v;
    expect(() => MonthKey(2026, m(0)), throwsA(isA<AssertionError>()));
    expect(() => MonthKey(2026, m(13)), throwsA(isA<AssertionError>()));
  });

  test('parse throws FormatException on anything but YYYY-MM', () {
    for (final s in [
      '',
      '2026',
      '2026-13',
      '2026-00',
      '2026-1',
      '26-12',
      '2026-12-01',
      'abcd-ef',
      ' 2026-12',
    ]) {
      expect(() => MonthKey.parse(s), throwsFormatException, reason: s);
    }
    expect(MonthKey.parse('2026-01'), const MonthKey(2026, 1));
  });

  test('dateOnly: local keeps its date, UTC instant takes the phone date', () {
    expect(dateOnly(DateTime(2026, 12, 3, 23, 59)), DateTime.utc(2026, 12, 3));
    expect(dateOnly(DateTime.utc(2026, 12, 3)), DateTime.utc(2026, 12, 3));
    // 03:00 on Dec 4 in India is 21:30 on Dec 3 in UTC.
    final nowUtc = DateTime.utc(2026, 12, 3, 21, 30);
    final local = nowUtc.toLocal();
    expect(dateOnly(nowUtc), DateTime.utc(local.year, local.month, local.day));
    if (nowUtc.toLocal().timeZoneOffset ==
        const Duration(hours: 5, minutes: 30)) {
      expect(dateOnly(nowUtc), DateTime.utc(2026, 12, 4));
    }
  });
}
