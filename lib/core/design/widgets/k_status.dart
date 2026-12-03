import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// Budget state. Always shown with an icon and words, never colour alone.
enum KStatus {
  /// Under 85% of budget.
  onTrack(KIcons.checkCircle, 'On track'),

  /// 85% up to and including 100%.
  almost(KIcons.exclamationCircle, 'Almost there'),

  /// Over 100%.
  over(KIcons.exclamationTriangle, 'Over');

  new(this.icon, this.label);

  /// Glyph that carries the state without colour.
  final KIcons icon;

  /// Words for the state.
  final String label;

  /// Colour of the status text and icon.
  CupertinoDynamicColor get color => switch (this) {
    KStatus.onTrack => KColors.positive,
    KStatus.almost => KColors.warning,
    KStatus.over => KColors.negative,
  };

  /// Colour of a progress fill in this state.
  CupertinoDynamicColor get barColor => switch (this) {
    KStatus.onTrack => KColors.accent,
    KStatus.almost => KColors.warning,
    KStatus.over => KColors.negative,
  };
}
