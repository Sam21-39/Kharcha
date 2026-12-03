import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// A go_router page shown as an iOS sheet over the whole app, tab bar
/// included. cupertino_ui has `CupertinoSheetRoute` but no page for it.
class KSheetPage<T> extends Page<T> {
  /// Creates a sheet page around [child].
  const new({
    required this.child,
    super.key,
    super.name,
    this.enableDrag = true,
  });

  /// Sheet content.
  final Widget child;

  /// Whether a downward drag dismisses the sheet. A drag pops the route
  /// directly, past any `PopScope`, so a sheet with unsaved edits turns it off.
  final bool enableDrag;

  @override
  Route<T> createRoute(BuildContext context) => _KSheetRoute<T>(
    settings: this,
    enableDrag: enableDrag,
    scrollableBuilder: (context, _) => child,
  );
}

/// A sheet that leaves the page behind in place and dims it with `scrim`,
/// as the boards draw it, instead of shrinking it onto black.
class _KSheetRoute<T> extends CupertinoSheetRoute<T> {
  new({
    required super.settings,
    required super.enableDrag,
    required super.scrollableBuilder,
  });

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      (context, animation, secondaryAnimation, allowSnapshotting, child) =>
          Stack(
            fit: StackFit.passthrough,
            children: [
              ?child,
              Positioned.fill(
                child: IgnorePointer(
                  child: FadeTransition(
                    opacity: secondaryAnimation,
                    child: ColoredBox(
                      color: KColors.scrim.resolveFrom(context),
                    ),
                  ),
                ),
              ),
            ],
          );
}
