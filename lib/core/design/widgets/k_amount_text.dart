import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// The amount on the add sheet: a quiet ₹ and the digits in `amount-hero`.
/// Shrinks to fit rather than wrapping.
class KAmountText extends StatelessWidget {
  /// Creates the display for [text], already grouped ("1,450").
  const new({required this.text, super.key});

  /// Digits as shown, without the ₹.
  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Amount ₹$text',
      excludeSemantics: true,
      liveRegion: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: KSpace.s2,
          children: [
            Text(
              '₹',
              style: KText.amountLg.copyWith(
                fontWeight: FontWeight.w500,
                color: KColors.ink2.resolveFrom(context),
              ),
            ),
            Text(
              text,
              style: KText.amountHero.copyWith(
                color: KColors.ink.resolveFrom(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
