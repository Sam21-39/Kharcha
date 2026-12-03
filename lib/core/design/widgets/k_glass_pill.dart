import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_glass.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';

// Opacity of a disabled pill; `ink-3` text would vanish on glass.
const double _dimmed = 0.4;

/// Text action on glass: a capsule 44 high, for nav bar actions that are words
/// ("Cancel", "Done", "‹ Nov"). With [tinted] it is the sheet's confirm action
/// in `accent`. `KGlassButton` is the icon-only round version.
class KGlassPill extends StatelessWidget {
  /// Creates a pill with [label].
  const new({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.tinted = false,
    this.semanticLabel,
  });

  /// Text on the pill.
  final String label;

  /// Called on tap; null dims the pill and ignores taps.
  final VoidCallback? onPressed;

  /// Optional glyph before the label.
  final KIcons? icon;

  /// Burgundy tinted glass.
  final bool tinted;

  /// Spoken label when the text alone is not enough.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ink = tinted ? KColors.onAccent : KColors.ink;
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      onTap: onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Opacity(
          opacity: enabled ? 1 : _dimmed,
          child: KGlass(
            tint: tinted,
            // At least 44 high; grows with large text instead of clipping it.
            // Inside the glass: its Stack would loosen a constraint outside.
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: KSize.tap),
              child: Center(
                widthFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: KSpace.s1,
                    children: [
                      if (icon != null) KIcon(icon!, color: ink),
                      Text(
                        label,
                        maxLines: 1,
                        style: KText.body.copyWith(
                          fontWeight: tinted
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: ink.resolveFrom(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
