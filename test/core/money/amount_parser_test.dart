import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/money/amount_parser.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/result/result.dart';

Paise? ok(String s) => switch (parseAmount(s)) {
  Ok(:final value) => value,
  Err() => null,
};

void main() {
  test('accepts rupees, symbols, commas, decimals', () {
    expect(ok('1450'), const Paise(145000));
    expect(ok('₹ 1,49,000'), const Paise(14900000));
    expect(ok('12.5'), const Paise(1250));
    expect(ok('12.05'), const Paise(1205));
    expect(ok('12.'), const Paise(1200));
    expect(ok('0.01'), const Paise(1));
  });

  test('rejects junk, zero, negatives, third decimal', () {
    for (final s in ['', 'abc', '0', '0.00', '-5', '1.234', '1.2.3', '1e5']) {
      expect(parseAmount(s), isA<Err<Paise>>(), reason: s);
    }
  });

  test('accepts Indian and western grouping, prefixes, bare decimals', () {
    expect(ok('1,450'), const Paise(145000));
    expect(ok('14,50,000'), const Paise(145000000));
    expect(ok('1,450,000'), const Paise(145000000));
    expect(ok('1,00,00,000.50'), const Paise(1000000050));
    expect(ok('.5'), const Paise(50));
    expect(ok('.50'), const Paise(50));
    expect(ok('.05'), const Paise(5));
    expect(ok('Rs 1,450'), const Paise(145000));
    expect(ok('Rs.1450'), const Paise(145000));
    expect(ok('rs. 12.5'), const Paise(1250));
    expect(ok('INR 99'), const Paise(9900));
    expect(ok('inr99'), const Paise(9900));
    expect(ok('₹1,450'), const Paise(145000));
    expect(ok('  ₹ 5  '), const Paise(500));
  });

  test('rejects misplaced commas, inner spaces, third decimal, junk', () {
    for (final s in [
      '1,2,3',
      '12,34',
      '1,4500',
      ',100',
      '100,',
      '1,,000',
      '1,00,000,000',
      '1 450',
      '1, 450',
      '₹₹5',
      'Rs',
      '.',
      ',',
      '₹',
      '.123',
      '1.005',
      '12.345',
      '1234567890123',
      '5 INR',
    ]) {
      expect(parseAmount(s), isA<Err<Paise>>(), reason: s);
    }
  });
}
