import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/tokens.g.dart';

const double _width = 300;
const double _buttonHeight = 48;

/// Centred decision dialog with the iOS 27 look: a `radius-xl` card, a
/// left-aligned title and message, and two capsule buttons side by side. The
/// safe choice is on the left; [destructive] fills the right one `negative`.
/// Returns true for the right button, false for the left, null if dismissed.
///
/// Fallback path only: `kNativeGlassEnabled` is off, so the native
/// `AdaptiveAlertDialog` path is not wired.
///
/// Leave [cancelLabel] null for a notice with one button.
Future<bool?> showKAlert(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel = 'Cancel',
  bool destructive = false,
}) {
  return showCupertinoDialog<bool>(
    context: context,
    builder: (context) => _KAlert(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      destructive: destructive,
    ),
  );
}

class _KAlert extends StatelessWidget {
  const new({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String? cancelLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        label: title,
        explicitChildNodes: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _width),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: KColors.surface.resolveFrom(context),
              borderRadius: BorderRadius.circular(KRadius.xl),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                KSpace.s5,
                KSpace.s5,
                KSpace.s5,
                KSpace.s5,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    style: KText.headline.copyWith(
                      color: KColors.ink.resolveFrom(context),
                      decoration: TextDecoration.none,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: KSpace.s2,
                      bottom: KSpace.s5,
                    ),
                    child: Text(
                      message,
                      style: KText.subhead.copyWith(
                        color: KColors.ink2.resolveFrom(context),
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  Row(
                    spacing: KSpace.s2,
                    children: [
                      if (cancelLabel != null)
                        Expanded(
                          child: _Button(
                            label: cancelLabel!,
                            fill: KColors.surface2,
                            ink: KColors.ink,
                            onTap: () => Navigator.of(context).pop(false),
                          ),
                        ),
                      Expanded(
                        child: _Button(
                          label: confirmLabel,
                          fill: destructive ? KColors.negative : KColors.ink,
                          ink: destructive ? KColors.onAccent : KColors.onInk,
                          onTap: () => Navigator.of(context).pop(true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Button extends StatelessWidget {
  const new({
    required this.label,
    required this.fill,
    required this.ink,
    required this.onTap,
  });

  final String label;
  final CupertinoDynamicColor fill;
  final CupertinoDynamicColor ink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      onPressed: onTap,
      padding: EdgeInsets.zero,
      color: fill.resolveFrom(context),
      borderRadius: BorderRadius.circular(KRadius.pill),
      minimumSize: const Size.fromHeight(_buttonHeight),
      child: Text(
        label,
        maxLines: 1,
        style: KText.headline.copyWith(color: ink.resolveFrom(context)),
      ),
    );
  }
}
