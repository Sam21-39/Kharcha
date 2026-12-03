import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// Heroicons outline glyph tinted with a token colour. The only place
/// `flutter_svg` is imported.
class KIcon extends StatelessWidget {
  /// Creates a glyph of [icon] at [size] tinted [color].
  const new(
    this.icon, {
    super.key,
    this.size = KSize.icon,
    this.color,
    this.semanticLabel,
  });

  /// Which Heroicon to draw.
  final KIcons icon;

  /// Width and height in logical pixels.
  final double size;

  /// Defaults to [KColors.ink].
  final Color? color;

  /// Spoken label; the glyph is hidden from accessibility when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final resolved = CupertinoDynamicColor.resolve(
      color ?? KColors.ink,
      context,
    );
    return SvgPicture.asset(
      icon.asset,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(resolved, BlendMode.srcIn),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
