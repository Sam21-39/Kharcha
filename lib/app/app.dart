import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/core/design/glass_mode.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_toast_host.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';

/// Root widget.
class App extends StatelessWidget {
  /// Creates the app on [router], with [toasts] drawn over it.
  const new({required this.router, required this.toasts, super.key});

  /// Navigation for the whole app.
  final GoRouter router;

  /// The one toast on screen.
  final ToastCubit toasts;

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
      builder: (context, child) => ReduceTransparencyScope(
        child: KToastHost(toasts: toasts, child: child!),
      ),
    );
  }
}
