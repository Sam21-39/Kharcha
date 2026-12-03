import 'package:intl/intl.dart';
import 'package:kharcha/core/money/paise.dart';

final _whole = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);
final _fraction = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 2,
);

/// "₹1,49,000"; paise are shown only when present ("₹1,450.50").
String formatInr(Paise amount) {
  final hasPaise = amount.value % 100 != 0;
  final rupees = amount.value / 100;
  return (hasPaise ? _fraction : _whole).format(rupees);
}

/// "₹774": whole rupees, paise dropped. For derived figures such as OK per
/// day, where paise are noise; entry amounts use [formatInr].
String formatInrWhole(Paise amount) => _whole.format(amount.value ~/ 100);
