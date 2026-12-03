import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';

const double _glyph = 16;
const double _repeatGlyph = 14;

/// One entry in a day-grouped list.
///
/// Expenses show in `ink` with no minus sign; income shows "+" in `positive`.
/// Swipe left deletes, swipe right duplicates; both only call back, the row
/// stays until the list rebuilds. Tap edits.
class KTransactionRow extends StatelessWidget {
  /// Creates a row.
  const new({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    super.key,
    this.badge,
    this.income = false,
    this.recurring = false,
    this.onTap,
    this.onDelete,
    this.onDuplicate,
    this.dismissKey,
  });

  /// Category glyph in the circle.
  final KIcons icon;

  /// What it was ("Vegetables and milk").
  final String title;

  /// Category and payment mode ("Groceries · UPI").
  final String subtitle;

  /// Formatted amount, with "+" for income.
  final String amount;

  /// Payer badge shown before [subtitle].
  final Widget? badge;

  /// Draws the amount in `positive`.
  final bool income;

  /// Adds the repeat glyph and "Monthly".
  final bool recurring;

  /// Opens the editor.
  final VoidCallback? onTap;

  /// Swipe left. Null turns the swipe off.
  final VoidCallback? onDelete;

  /// Swipe right. Null turns the swipe off.
  final VoidCallback? onDuplicate;

  /// Identity for the swipe; required when [onDelete] or [onDuplicate] is set.
  final Key? dismissKey;

  @override
  Widget build(BuildContext context) {
    final ink = KColors.ink.resolveFrom(context);
    final muted = KColors.ink2.resolveFrom(context);
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: KSize.row),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: KSpace.s4,
          vertical: KSpace.s2,
        ),
        child: Row(
          spacing: KSpace.s3,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: KColors.surface2.resolveFrom(context),
              ),
              child: SizedBox.square(
                dimension: KSize.badge,
                child: Center(child: KIcon(icon, size: _glyph)),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KText.body.copyWith(color: ink),
                  ),
                  Row(
                    spacing: KSpace.s2,
                    children: [
                      // Shrinks rather than overflows when the amount takes
                      // the width at large text.
                      if (badge case final b?)
                        Flexible(
                          child: FittedBox(fit: BoxFit.scaleDown, child: b),
                        ),
                      Flexible(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KText.subhead.copyWith(color: muted),
                        ),
                      ),
                      if (recurring) ...[
                        const KIcon(
                          KIcons.arrowPathRoundedSquare,
                          size: _repeatGlyph,
                          color: KColors.ink2,
                        ),
                        Text(
                          'Monthly',
                          style: KText.subhead.copyWith(color: muted),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Text(
              amount,
              maxLines: 1,
              style: KText.amountMd.copyWith(
                color: income ? KColors.positive.resolveFrom(context) : ink,
              ),
            ),
          ],
        ),
      ),
    );

    final tappable = onTap == null
        ? content
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: content,
          );
    final swipe = onDelete != null || onDuplicate != null;
    final body = !swipe
        ? tappable
        : Dismissible(
            key: dismissKey ?? ValueKey(title),
            direction: onDelete != null && onDuplicate != null
                ? DismissDirection.horizontal
                : onDelete != null
                ? DismissDirection.endToStart
                : DismissDirection.startToEnd,
            confirmDismiss: (direction) async {
              if (direction == DismissDirection.endToStart) {
                onDelete?.call();
              } else {
                onDuplicate?.call();
              }
              return false;
            },
            background: const _SwipeAction(
              color: KColors.accent,
              icon: KIcons.squaresPlus,
              alignment: Alignment.centerLeft,
            ),
            secondaryBackground: const _SwipeAction(
              color: KColors.negative,
              icon: KIcons.trash,
              alignment: Alignment.centerRight,
            ),
            child: ColoredBox(
              color: KColors.surface.resolveFrom(context),
              child: tappable,
            ),
          );
    return Semantics(
      container: true,
      button: onTap != null,
      label: '$title, $subtitle${recurring ? ', monthly' : ''}, $amount',
      excludeSemantics: true,
      onTap: onTap,
      customSemanticsActions: {
        const CustomSemanticsAction(label: 'Delete'): ?onDelete,
        const CustomSemanticsAction(label: 'Duplicate'): ?onDuplicate,
      },
      child: body,
    );
  }
}

class _SwipeAction extends StatelessWidget {
  const new({required this.color, required this.icon, required this.alignment});

  final CupertinoDynamicColor color;
  final KIcons icon;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color.resolveFrom(context),
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: KSpace.s5),
          child: KIcon(icon, color: KColors.onAccent),
        ),
      ),
    );
  }
}
