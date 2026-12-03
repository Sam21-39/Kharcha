import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';

const double _chevron = 16;

/// One row of a KFormList: a label on the left and, on the right, either a
/// [value] (picker row), a [trailing] widget (text field, switch) or nothing
/// (button row). Give [onTap] to make the row tappable; [chevron] shows the
/// picker arrow.
class KFormRow extends StatelessWidget {
  /// Creates a row.
  const new({
    required this.label,
    super.key,
    this.value,
    this.trailing,
    this.onTap,
    this.chevron = false,
    this.destructive = false,
    this.leading,
    this.enabled = true,
  });

  /// Text on the left.
  final String label;

  /// Current value, drawn in `ink-2`.
  final String? value;

  /// Replaces [value]; it gets the free width on the right.
  final Widget? trailing;

  /// Makes the whole row a button.
  final VoidCallback? onTap;

  /// Shows the chevron after the value.
  final bool chevron;

  /// Draws the label in `negative`.
  final bool destructive;

  /// Glyph or tile before the label.
  final Widget? leading;

  /// False draws the row dimmed and tells VoiceOver it is unavailable; for a
  /// feature that has not been built yet. A disabled row ignores [onTap].
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: KSize.row),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
        child: Row(
          spacing: KSpace.s3,
          children: [
            if (leading != null) ExcludeSemantics(child: leading),
            Text(
              label,
              style: KText.body.copyWith(
                color:
                    (!enabled
                            ? KColors.ink3
                            : destructive
                            ? KColors.negative
                            : KColors.ink)
                        .resolveFrom(context),
              ),
            ),
            Expanded(
              child:
                  trailing ??
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      value ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KText.body.copyWith(
                        color: KColors.ink2.resolveFrom(context),
                      ),
                    ),
                  ),
            ),
            if (chevron)
              const ExcludeSemantics(
                child: KIcon(
                  KIcons.chevronRight,
                  size: _chevron,
                  color: KColors.ink3,
                ),
              ),
          ],
        ),
      ),
    );
    final spoken = value == null ? label : '$label, $value';
    if (!enabled) {
      return Semantics(
        enabled: false,
        label: spoken,
        excludeSemantics: true,
        child: row,
      );
    }
    if (onTap == null) return row;
    return Semantics(
      button: true,
      label: spoken,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: row,
      ),
    );
  }
}
