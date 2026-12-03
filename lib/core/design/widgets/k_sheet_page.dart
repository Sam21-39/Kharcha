import 'package:cupertino_ui/cupertino_ui.dart';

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
  Route<T> createRoute(BuildContext context) => CupertinoSheetRoute<T>(
    settings: this,
    enableDrag: enableDrag,
    scrollableBuilder: (context, _) => child,
  );
}
