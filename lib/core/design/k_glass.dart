import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/glass_mode.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// Frosted glass surface for controls that float above content (tab bar,
/// add button, nav bar buttons). Solid `surface` (`accent` when [tint]) with a
/// `separator` outline and no blur when Reduce Transparency is on.
class KGlass extends StatelessWidget {
  /// Creates a glass surface around [child].
  const new({
    required this.child,
    super.key,
    this.tint = false,
    this.radius = KRadius.pill,
  });

  /// Content drawn on the glass.
  final Widget child;

  /// Burgundy `glassTint` fill, used by the add button.
  final bool tint;

  /// Corner radius; `KRadius.pill` makes a capsule or circle.
  final double radius;

  @override
  Widget build(BuildContext context) {
    Color c(CupertinoDynamicColor color) =>
        CupertinoDynamicColor.resolve(color, context);
    final reduce = reduceTransparencyOf(context);
    final shape = BorderRadius.circular(radius);

    if (reduce) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: c(tint ? KColors.accent : KColors.surface),
          borderRadius: shape,
          border: Border.all(color: c(KColors.separator), width: 0.5),
          boxShadow: [KShadows.glass.of(context)],
        ),
        child: child,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [KShadows.glass.of(context)],
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c(tint ? KColors.glassTint : KColors.glassFill),
              borderRadius: shape,
              border: Border.all(color: c(KColors.glassEdge), width: 0.5),
            ),
            child: Stack(
              children: [
                child,
                Positioned(
                  top: 0,
                  left: KSpace.s4,
                  right: KSpace.s4,
                  height: 1,
                  child: ColoredBox(color: c(KColors.glassHighlight)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
