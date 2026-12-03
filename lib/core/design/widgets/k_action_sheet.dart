import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// One choice in a [showKActionSheet].
class KActionSheetAction<T> {
  /// Creates an action that closes the sheet with [value].
  const new({
    required this.label,
    required this.value,
    this.destructive = false,
  });

  /// Text of the action.
  final String label;

  /// Returned by [showKActionSheet] when chosen.
  final T value;

  /// Draws the label in `negative`. Put it last.
  final bool destructive;
}

/// Bottom list of 2 to 4 actions plus a separate Cancel. Returns the chosen
/// value, or null when cancelled or dismissed.
Future<T?> showKActionSheet<T>(
  BuildContext context, {
  required List<KActionSheetAction<T>> actions,
  String? title,
  String cancelLabel = 'Cancel',
}) {
  return showCupertinoModalPopup<T>(
    context: context,
    builder: (context) => CupertinoActionSheet(
      title: title == null ? null : Text(title),
      actions: [
        for (final a in actions)
          CupertinoActionSheetAction(
            isDestructiveAction: a.destructive,
            onPressed: () => Navigator.of(context).pop(a.value),
            child: Text(
              a.label,
              style: KText.body.copyWith(
                color: (a.destructive ? KColors.negative : KColors.ink)
                    .resolveFrom(context),
              ),
            ),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(
          cancelLabel,
          style: KText.headline.copyWith(
            color: KColors.accent.resolveFrom(context),
          ),
        ),
      ),
    ),
  );
}
