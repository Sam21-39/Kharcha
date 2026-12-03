import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// Default badge diameter.
const double kPayerBadgeSize = 20;
const double _ring = 1.5;

/// Who paid, told apart by shape so it works in monochrome: A is a solid
/// disc, B an outlined disc, Joint a half-filled disc with a "J".
class KPayerBadge extends StatelessWidget {
  /// Creates a badge with [initials] inside.
  const new({
    required this.shape,
    required this.initials,
    super.key,
    this.size = kPayerBadgeSize,
  });

  /// Which of the three shapes to draw.
  final KPayerShape shape;

  /// One or two letters.
  final String initials;

  /// Diameter.
  final double size;

  @override
  Widget build(BuildContext context) {
    final ink = KColors.ink.resolveFrom(context);
    final surface = KColors.surface.resolveFrom(context);
    final decoration = switch (shape) {
      KPayerShape.solid => BoxDecoration(shape: BoxShape.circle, color: ink),
      KPayerShape.outlined => BoxDecoration(
        shape: BoxShape.circle,
        color: surface,
        border: Border.all(color: ink, width: _ring),
      ),
      KPayerShape.half => BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [ink, ink, surface, surface],
          stops: const [0, 0.5, 0.5, 1],
        ),
        border: Border.all(color: ink, width: _ring),
      ),
    };
    final text = shape == KPayerShape.solid
        ? KColors.onInk.resolveFrom(context)
        : ink;
    final label = Text(
      initials,
      maxLines: 1,
      style: KText.caption.copyWith(fontWeight: FontWeight.w600, color: text),
    );
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: decoration,
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(KSpace.s1 / 2),
              child: FittedBox(
                child: shape == KPayerShape.half
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(KRadius.pill),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: KSpace.s1 / 2,
                          ),
                          child: label,
                        ),
                      )
                    : label,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The three badge shapes.
enum KPayerShape {
  /// Person A.
  solid,

  /// Person B.
  outlined,

  /// Joint.
  half,
}
