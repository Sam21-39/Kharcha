import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';

const double _chipHeight = 36;
const double _ring = 1.5;

/// Capsule choice: a category, income source, payer, split, payment mode or
/// filter. Selected is `accent-soft` with an `accent` ring, so it reads
/// without colour too.
class KChip extends StatelessWidget {
  /// Creates a chip.
  const new({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
    this.icon,
    this.leading,
  });

  /// Text on the chip.
  final String label;

  /// Whether this is the chosen option.
  final bool selected;

  /// Called on tap.
  final VoidCallback onTap;

  /// Optional glyph before the label.
  final KIcons? icon;

  /// Optional widget before the label (a payer badge). Wins over [icon].
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final ink = selected ? KColors.accent : KColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // The chip is 36 high; the touch target is 44.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: KSize.tap),
          child: Center(
            widthFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: (selected ? KColors.accentSoft : KColors.surface2)
                    .resolveFrom(context),
                borderRadius: BorderRadius.circular(KRadius.pill),
                border: Border.all(
                  color: selected
                      ? KColors.accent.resolveFrom(context)
                      : CupertinoColors.transparent,
                  width: _ring,
                ),
              ),
              // At least 36 high; grows with large text instead of clipping.
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _chipHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: KSpace.s3),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: KSpace.s2,
                    children: [
                      if (leading != null)
                        leading!
                      else if (icon != null)
                        KIcon(icon!, size: _iconSize, color: ink),
                      Text(
                        label,
                        maxLines: 1,
                        style: KText.subhead.copyWith(
                          fontWeight: FontWeight.w500,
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

// Glyph size inside a chip (design README: 16 px in small circles).
const double _iconSize = 16;
