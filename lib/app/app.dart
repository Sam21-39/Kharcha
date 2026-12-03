import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/core/design/glass_mode.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// Root widget.
class App extends StatelessWidget {
  /// Creates the app on [router].
  const new({required this.router, super.key});

  /// Navigation for the whole app.
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return CupertinoApp.router(
      title: 'Kharcha',
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      theme: CupertinoThemeData(
        primaryColor: KColors.accent,
        scaffoldBackgroundColor: KColors.bg,
        textTheme: CupertinoTextThemeData(
          // Colour is explicit: a bare Text must not fall back to black on
          // the dark background.
          textStyle: KText.body.copyWith(color: KColors.ink),
          primaryColor: KColors.accent,
        ),
      ),
      builder: (context, child) => ReduceTransparencyScope(child: child!),
    );
  }
}
