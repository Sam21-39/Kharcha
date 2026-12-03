import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_button.dart';

const double _arrow = 18;
const double _dash = KSpace.s1;
const double _weight = 1.5;

/// The balance between the two people. The direction is told in words
/// ([title], "Sumit owes Sweta"); the badges and arrow only support it.
///
/// Pass both badges (about 32 across) for a balance, or neither when square.
/// Give [onSettle] to show the "Mark as settled" button; null hides it.
class KSettleUpCard extends StatelessWidget {
  /// Creates the card. All text is passed in formatted.
  const new({
    required this.label,
    required this.amount,
    required this.title,
    required this.detail,
    super.key,
    this.fromBadge,
    this.toBadge,
    this.onSettle,
  });

  /// Line above the amount ("December shared spends").
  final String label;

  /// The balance ("₹850").
  final String amount;

  /// Direction in words ("Sumit owes Sweta", "All settled up").
  final String title;

  /// Line under the title ("Shared spends ₹4,700 · each pays ₹2,350").
  final String detail;

  /// Badge of the one who owes, left end of the line.
  final Widget? fromBadge;

  /// Badge of the one who is owed, right end of the line.
  final Widget? toBadge;

  /// Called by "Mark as settled"; null hides the button.
  final VoidCallback? onSettle;

  @override
  Widget build(BuildContext context) {
    final ink = KColors.ink.resolveFrom(context);
    final muted = KColors.ink2.resolveFrom(context);
    final faint = KColors.ink3.resolveFrom(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: KColors.surface.resolveFrom(context),
        borderRadius: BorderRadius.circular(KRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(KSpace.s5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              container: true,
              label: '$label, $amount. $title. $detail',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: KText.subhead.copyWith(color: muted),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: KSpace.s3,
                      bottom: KSpace.s1,
                    ),
                    child: Text(
                      amount,
                      textAlign: TextAlign.center,
                      style: KText.amountLg.copyWith(color: ink),
                    ),
                  ),
                  if (fromBadge != null && toBadge != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: KSpace.s6,
                        vertical: KSpace.s3,
                      ),
                      child: Row(
                        spacing: KSpace.s3,
                        children: [
                          fromBadge!,
                          Expanded(child: _Dashes(color: faint)),
                          const KIcon(
                            KIcons.chevronRight,
                            size: _arrow,
                            color: KColors.ink3,
                          ),
                          toBadge!,
                        ],
                      ),
                    ),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: KText.headline.copyWith(color: ink),
                  ),
                  Text(
                    detail,
                    textAlign: TextAlign.center,
                    style: KText.subhead.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            if (onSettle != null)
              Padding(
                padding: const EdgeInsets.only(top: KSpace.s4),
                child: KButton(
                  label: 'Mark as settled',
                  icon: KIcons.check,
                  onPressed: onSettle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A dashed horizontal line; Flutter has no dashed border.
class _Dashes extends StatelessWidget {
  const new({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < box.maxWidth ~/ (2 * _dash); i++)
            SizedBox(
              width: _dash,
              height: _weight,
              child: ColoredBox(color: color),
            ),
        ],
      ),
    );
  }
}
