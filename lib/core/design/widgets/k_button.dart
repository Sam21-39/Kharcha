import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// Look of a [KButton].
enum KButtonVariant {
  /// `ink` fill: the main action on onboarding and sheets.
  primary,

  /// `accent` fill: Save on the add sheet.
  accent,

  /// `surface-2` fill: second actions.
  secondary,

  /// Accent text, no fill: Cancel and nav bar actions.
  plain,

  /// `negative` text on `surface-2`: delete, always followed by an alert.
  destructive,
}

const double _height = 50;

/// Capsule button, 50 high. A null [onPressed] disables it; say what is
/// happening in [label] ("Saving…") rather than greying out silently.
class KButton extends StatelessWidget {
  /// Creates a button.
  const new({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = KButtonVariant.primary,
    this.icon,
  });

  /// Text on the button.
  final String label;

  /// Called on tap; null disables the button.
  final VoidCallback? onPressed;

  /// Look of the button.
  final KButtonVariant variant;

  /// Optional glyph before the label.
  final KIcons? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final (fill, ink) = switch (variant) {
      KButtonVariant.primary => (KColors.ink, KColors.onInk),
      KButtonVariant.accent => (KColors.accent, KColors.onAccent),
      KButtonVariant.secondary => (KColors.surface2, KColors.ink),
      KButtonVariant.plain => (null, KColors.accent),
      KButtonVariant.destructive => (KColors.surface2, KColors.negative),
    };
    final disabledFill = variant == KButtonVariant.plain
        ? null
        : KColors.surface2;
    final labelColor = enabled ? ink : KColors.ink3;
    return CupertinoButton(
      onPressed: onPressed,
      color: fill?.resolveFrom(context),
      disabledColor:
          disabledFill?.resolveFrom(context) ?? CupertinoColors.transparent,
      borderRadius: BorderRadius.circular(KRadius.pill),
      padding: const EdgeInsets.symmetric(horizontal: KSpace.s5),
      minimumSize: Size(
        variant == KButtonVariant.plain ? KSize.tap : 0,
        variant == KButtonVariant.plain ? KSize.tap : _height,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: KSpace.s2,
        children: [
          if (icon != null) KIcon(icon!, color: labelColor),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KText.headline.copyWith(
                color: labelColor.resolveFrom(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
