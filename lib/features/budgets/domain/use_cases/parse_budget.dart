import 'package:kharcha/core/money/amount_parser.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/result/result.dart';

/// Budget text to paise: empty or "0" is no budget; anything else must be a
/// valid amount. Null for text that is neither.
Paise? parseBudget(String text) {
  final t = text.trim();
  if (t.isEmpty ||
      RegExp(
        r'^(₹|rs\.?|inr)?\s*0+(\.0{0,2})?$',
        caseSensitive: false,
      ).hasMatch(t)) {
    return Paise.zero;
  }
  return switch (parseAmount(t)) {
    Ok(:final value) => value,
    Err() => null,
  };
}
