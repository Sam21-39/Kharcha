import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/money/paise.dart';

void main() {
  test('lakh grouping', () {
    expect(formatInr(Paise.fromRupees(149000)), '₹1,49,000');
    expect(formatInr(Paise.fromRupees(1450)), '₹1,450');
    expect(formatInr(Paise.zero), '₹0');
  });

  test('paise shown only when present', () {
    expect(formatInr(const Paise(145050)), '₹1,450.50');
    expect(formatInr(const Paise(5)), '₹0.05');
  });

  test('Paise maths', () {
    expect(const Paise(100) + const Paise(50), const Paise(150));
    expect(const Paise(100) - const Paise(150), const Paise(-50));
    expect(const Paise(1000) ~/ 3, const Paise(333));
    expect([const Paise(1), const Paise(2)].sum, const Paise(3));
    expect(<Paise>[].sum, Paise.zero);
    expect(const Paise(1) < const Paise(2), isTrue);
  });

  test('negative amounts keep the sign before the symbol', () {
    expect(formatInr(const Paise(-500000)), '-₹5,000');
    expect(formatInr(const Paise(-1490000050)), '-₹1,49,00,000.50');
    expect(formatInr(const Paise(-5)), '-₹0.05');
  });

  test('formatInrWhole drops paise without rounding up', () {
    expect(formatInrWhole(const Paise(272413)), '₹2,724');
    expect(formatInrWhole(const Paise(77499)), '₹774');
    expect(formatInrWhole(const Paise(14900000)), '₹1,49,000');
  });
}
