import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/time/month_key.dart';

void main() {
  final ids = IdGenerator();

  test('v7 ids are unique and version 7', () {
    final a = ids.newId();
    final b = ids.newId();
    expect(a, isNot(b));
    expect(a[14], '7');
  });

  test('recurring id is deterministic v5', () {
    const dec = MonthKey(2026, 12);
    final a = ids.recurringId('rule-1', dec);
    expect(IdGenerator().recurringId('rule-1', dec), a);
    expect(a[14], '5');
    expect(ids.recurringId('rule-1', dec.next), isNot(a));
    expect(ids.recurringId('rule-2', dec), isNot(a));
    // Pinned so a namespace edit is caught.
    expect(a, 'ff8dce93-0070-530a-a9b2-6f906e81c6ea');
  });
}
