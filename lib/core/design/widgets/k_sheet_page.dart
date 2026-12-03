import 'package:cupertino_ui/cupertino_ui.dart';

/// A go_router page shown as an iOS sheet over the whole app, tab bar
/// included. cupertino_ui has `CupertinoSheetRoute` but no page for it.
class KSheetPage<T> extends Page<T> {
  /// Creates a sheet page around [child].
  const new({required this.child, super.key, super.name});

  /// Sheet content.
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => CupertinoSheetRoute<T>(
    settings: this,
    scrollableBuilder: (context, _) => child,
  );
}
