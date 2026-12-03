import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/time/date_labels.dart';

void main() {
  final today = DateTime.utc(2026, 12, 3);
  test('dayHeading adds the date to Today and Yesterday', () {
    expect(dayHeading(today, today), 'Today, 3 Dec');
    expect(dayHeading(DateTime.utc(2026, 12, 2), today), 'Yesterday, 2 Dec');
    expect(dayHeading(DateTime.utc(2026, 12), today), '1 Dec');
    expect(dayHeading(DateTime.utc(2025, 12), today), '1 Dec 2025');
  });

  test('savedAtLabel is "3 Dec, 9:42 pm" with lowercase am/pm', () {
    expect(savedAtLabel(DateTime(2026, 12, 3, 21, 42)), '3 Dec, 9:42 pm');
    expect(savedAtLabel(DateTime(2026, 12, 3, 9, 5)), '3 Dec, 9:05 am');
    expect(savedAtLabel(DateTime(2026, 12, 3, 12)), '3 Dec, 12:00 pm');
    expect(savedAtLabel(DateTime(2026, 12, 3)), '3 Dec, 12:00 am');
  });
}
