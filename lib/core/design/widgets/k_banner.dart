import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// Look of a [KBanner].
enum KBannerVariant {
  /// A budget is close: triangle on `warning-soft`.
  warning,

  /// A budget or the month is over: circle on `negative-soft`.
  negative,
}

/// Inline notice on Home and Budgets: a bold [title] saying the fact and a
/// [message] line with the number. The glyph differs by variant, so the
/// severity is never colour alone.
class KBanner extends StatelessWidget {
  /// Creates a banner.
  const new({
    required this.title,
    required this.message,
    required this.variant,
    super.key,
  });

  /// The fact, bold.
  final String title;

  /// The number behind it.
  final String message;

  /// Warning or negative.
  final KBannerVariant variant;

  @override
  Widget build(BuildContext context) {
    final (fill, tone, icon) = switch (variant) {
      KBannerVariant.warning => (
        KColors.warningSoft,
        KColors.warning,
        KIcons.exclamationTriangle,
      ),
      KBannerVariant.negative => (
        KColors.negativeSoft,
        KColors.negative,
        KIcons.exclamationCircle,
      ),
    };
    final ink = KColors.ink.resolveFrom(context);
    return Semantics(
      container: true,
      label: '$title. $message',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill.resolveFrom(context),
          borderRadius: BorderRadius.circular(KRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KSpace.s4,
            vertical: KSpace.s3,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KSpace.s3,
            children: [
              KIcon(icon, color: tone),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: KText.subhead.copyWith(
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),
                    Text(message, style: KText.subhead.copyWith(color: ink)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
