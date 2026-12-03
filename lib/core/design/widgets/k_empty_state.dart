import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_button.dart';

const double _glyphCircle = 64;

/// What a list shows before it has data, with at most one way forward.
class KEmptyState extends StatelessWidget {
  /// Creates the state. [actionLabel] and [onAction] go together.
  const new({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
    this.actionLabel,
    this.onAction,
  });

  /// Glyph in the circle.
  final KIcons icon;

  /// Short headline.
  final String title;

  /// One sentence.
  final String message;

  /// Label of the secondary button, if any.
  final String? actionLabel;

  /// Called when the button is tapped.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KSpace.s2,
        vertical: KSpace.s6,
      ),
      child: Column(
        spacing: KSpace.s2,
        children: [
          ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: KColors.surface2.resolveFrom(context),
              ),
              child: SizedBox.square(
                dimension: _glyphCircle,
                child: Center(child: KIcon(icon, color: KColors.ink2)),
              ),
            ),
          ),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: KText.title3.copyWith(
                color: KColors.ink.resolveFrom(context),
              ),
            ),
          ),
          Text(
            message,
            textAlign: TextAlign.center,
            style: KText.subhead.copyWith(
              color: KColors.ink2.resolveFrom(context),
            ),
          ),
          if (actionLabel != null)
            Padding(
              padding: const EdgeInsets.only(top: KSpace.s2),
              child: KButton(
                label: actionLabel!,
                onPressed: onAction,
                variant: KButtonVariant.secondary,
              ),
            ),
        ],
      ),
    );
  }
}
