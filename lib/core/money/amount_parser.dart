import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/result/failure.dart';
import 'package:kharcha/core/result/result.dart';

// Optional "₹", "Rs", "Rs." or "INR"; whole part plain, western (1,450,000) or
// Indian (14,50,000) grouping; up to two decimals; ".5" is fine.
final _amount = RegExp(
  r'^(?:₹|rs\.?|inr)?\s*'
  r'(\d+|\d{1,3}(?:,\d{3})+|\d{1,2}(?:,\d{2})+,\d{3})?'
  r'(?:\.(\d{0,2}))?$',
  caseSensitive: false,
);

/// Parses user or file text ("₹1,450", "Rs. 12.5", ".5") to paise with
/// integer maths. Zero and negative amounts, a third decimal, and misplaced
/// commas or spaces are rejected, not rounded or guessed.
Result<Paise> parseAmount(String text) {
  final m = _amount.firstMatch(text.trim());
  final whole = (m?.group(1) ?? '').replaceAll(',', '');
  final fraction = m?.group(2) ?? '';
  if (m == null || whole.length > 12 || (whole.isEmpty && fraction.isEmpty)) {
    return const Err(ValidationFailure('Not a valid amount'));
  }
  final paise =
      int.parse(whole.isEmpty ? '0' : whole) * 100 +
      int.parse(fraction.padRight(2, '0'));
  if (paise <= 0) {
    return const Err(ValidationFailure('Amount must be more than zero'));
  }
  return Ok(Paise(paise));
}
