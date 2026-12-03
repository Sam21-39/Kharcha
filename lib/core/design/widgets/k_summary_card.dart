import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_progress_bar.dart';
import 'package:kharcha/core/design/widgets/k_status.dart';

/// One figure under the summary card's bar.
class KStat {
  /// Creates a figure.
  const new({required this.value, required this.label, this.positive = false});

  /// The number, already formatted.
  final String value;

  /// What it is.
  final String label;

  /// Draws the value in `positive` (income).
  final bool positive;
}

/// First card on Home: "how much can we still spend this month?".
///
/// All text is passed in formatted, so the card has no money logic.
class KSummaryCard extends StatelessWidget {
  /// Creates the card.
  const new({
    required this.label,
    required this.hero,
    required this.progress,
    required this.detail,
    required this.stats,
    super.key,
    this.status,
    this.statusLabel,
  });

  /// Line above the hero number ("Left to spend in December").
  final String label;

  /// The hero number.
  final String hero;

  /// Share of the budget spent, 0 to 1.
  final double progress;

  /// Left of the status row ("₹61,550 spent of ₹84,000").
  final String detail;

  /// Colour and icon of the status; null draws no status (no budget set).
  final KStatus? status;

  /// Words of the status ("On track", "Over by ₹3,600").
  final String? statusLabel;

  /// The three figures at the bottom.
  final List<KStat> stats;

  @override
  Widget build(BuildContext context) {
    final ink = KColors.ink.resolveFrom(context);
    final muted = KColors.ink2.resolveFrom(context);
    final s = status;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: KColors.surface.resolveFrom(context),
        borderRadius: BorderRadius.circular(KRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(KSpace.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: KText.subhead.copyWith(color: muted)),
            Padding(
              padding: const EdgeInsets.only(
                top: KSpace.s1 / 2,
                bottom: KSpace.s3,
              ),
              child: Semantics(
                label: '$label, $hero',
                excludeSemantics: true,
                // Over budget the amount itself turns `negative` (HomeOver).
                child: Text(
                  hero,
                  style: KText.amountLg.copyWith(
                    color: s == KStatus.over
                        ? KColors.negative.resolveFrom(context)
                        : ink,
                  ),
                ),
              ),
            ),
            KProgressBar(value: progress, status: s ?? KStatus.onTrack),
            Padding(
              padding: const EdgeInsets.only(top: KSpace.s2),
              // Wraps to two lines at large text instead of overflowing.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: KSpace.s2,
                runSpacing: KSpace.s1,
                children: [
                  Text(
                    detail,
                    style: KText.footnote.copyWith(
                      color: muted,
                      fontFeatures: KText.amountMd.fontFeatures,
                    ),
                  ),
                  if (s != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: KSpace.s1,
                      children: [
                        KIcon(s.icon, size: _statusIcon, color: s.color),
                        Flexible(
                          child: Text(
                            statusLabel ?? s.label,
                            style: KText.footnote.copyWith(
                              fontWeight: FontWeight.w600,
                              color: s.color.resolveFrom(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: KSpace.s4),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: KColors.separator.resolveFrom(context),
                      width: 0.5,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: KSpace.s3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: KSpace.s3,
                    children: [
                      for (final stat in stats)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  stat.value,
                                  style: KText.amountMd.copyWith(
                                    color: stat.positive
                                        ? KColors.positive.resolveFrom(context)
                                        : ink,
                                  ),
                                ),
                              ),
                              Text(
                                stat.label,
                                style: KText.caption.copyWith(
                                  fontWeight: FontWeight.w400,
                                  color: muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Status glyph size next to the 13 pt status text.
const double _statusIcon = 16;
