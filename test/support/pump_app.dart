import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/app.dart';
import 'package:kharcha/app/app_state.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/app_router.dart';

import 'test_env.dart';

/// Lets database streams and animations finish.
Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await t.pump(const Duration(milliseconds: 50));
  }
  await t.pumpAndSettle();
}

/// The whole app on a [width] x 932 screen, at [textScale], opened at
/// [location]. Needs [setUpEnv].
Future<GoRouter> pumpApp(
  WidgetTester tester,
  String location, {
  double width = 430,
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = Size(width, 932)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final router = buildRouter(getIt<AppState>());
  addTearDown(router.dispose);
  unmountAfter(tester);
  addTearDown(toasts.dismiss);
  await tester.pumpWidget(App(router: router, toasts: toasts));
  await tester.pumpAndSettle();
  router.go(location);
  await settle(tester);
  return router;
}

/// Current location of [r].
String pathOf(GoRouter r) =>
    r.routerDelegate.currentConfiguration.last.matchedLocation;
