import 'dart:async';

import 'package:adaptive_platform_ui/adaptive_platform_ui.dart'
    show AdaptiveButton, AdaptiveButtonStyle;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:kharcha/core/design/glass_mode.dart';
import 'package:kharcha/core/design/k_glass.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// Round glass button: nav bar actions ([size] `KSize.tap`) and, with
/// [tinted] and `KSize.add`, the add button beside the tab bar.
///
/// Native path (iOS 26+, `kNativeGlassEnabled`): `AdaptiveButton` with a
/// glass style. Fallback: [KGlass].
class KGlassButton extends StatelessWidget {
  /// Creates a glass button showing [icon].
  const new({
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    super.key,
    this.tinted = false,
    this.size = KSize.tap,
    this.onLongPress,
  });

  /// Glyph drawn on the button.
  final KIcons icon;

  /// Called on tap.
  final VoidCallback onPressed;

  /// Accessibility label; icon-only buttons need one.
  final String semanticLabel;

  /// Burgundy tinted glass instead of clear glass.
  final bool tinted;

  /// Width and height.
  final double size;

  /// Called on long press (fallback path only).
  final VoidCallback? onLongPress;

  void _tap() {
    // Light impact on the add button only (design README).
    if (tinted && size == KSize.add) unawaited(HapticFeedback.lightImpact());
    onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final glyph = KIcon(icon, color: tinted ? KColors.onAccent : KColors.ink);
    final Widget button;
    if (useNativeGlass(context)) {
      button = AdaptiveButton.child(
        onPressed: _tap,
        style: tinted
            ? AdaptiveButtonStyle.prominentGlass
            : AdaptiveButtonStyle.glass,
        color: tinted
            ? CupertinoDynamicColor.resolve(KColors.accent, context)
            : null,
        minSize: Size.square(size),
        child: glyph,
      );
    } else {
      button = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        onLongPress: onLongPress,
        child: KGlass(
          tint: tinted,
          child: Center(child: glyph),
        ),
      );
    }
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: _tap,
      onLongPress: onLongPress,
      child: SizedBox.square(dimension: size, child: button),
    );
  }
}
