import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/app.dart';
import 'package:kharcha/app/app_state.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/app_router.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/bootstrap.dart';

import '../../support/test_env.dart';

void main() {
  setUp(() async {
    await setUpEnv();
    getIt<AppState>().onboarded = false;
  });
  tearDown(tearDownEnv);

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.pumpAndSettle();
  }

  Future<GoRouter> pumpApp(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(430, 932)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = buildRouter(getIt<AppState>());
    addTearDown(router.dispose);
    unmountAfter(tester);
    await tester.pumpWidget(App(router: router, toasts: toasts));
    await settle(tester);
    return router;
  }

  String path(GoRouter r) =>
      r.routerDelegate.currentConfiguration.last.matchedLocation;

  testWidgets('fresh install lands on /onboarding, not Home', (t) async {
    final router = await pumpApp(t);
    expect(path(router), Routes.onboarding);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Left to spend in December'), findsNothing);
    // No sign-in or join path exists yet.
    expect(find.text('I already have a household'), findsNothing);
  });

  testWidgets('a deep link cannot skip onboarding', (t) async {
    final router = await pumpApp(t);
    router.go(Routes.settings);
    await settle(t);
    expect(path(router), Routes.onboarding);
  });

  testWidgets('the full local path ends on Home and never returns', (t) async {
    final router = await pumpApp(t);
    await t.tap(find.text('Get started'));
    await settle(t);
    expect(find.text('Your household'), findsOneWidget);

    // Continue stays off until both names are filled.
    final continueButton = find.widgetWithText(CupertinoButton, 'Continue');
    expect(t.widget<CupertinoButton>(continueButton).onPressed, isNull);
    await t.enterText(find.byType(CupertinoTextField).first, 'Sumit');
    await t.pump();
    expect(t.widget<CupertinoButton>(continueButton).onPressed, isNull);
    await t.enterText(find.byType(CupertinoTextField).last, 'Sweta');
    await t.pump();
    expect(t.widget<CupertinoButton>(continueButton).onPressed, isNotNull);
    await t.tap(continueButton);
    await settle(t);

    expect(find.text('Monthly budgets'), findsOneWidget);
    expect(find.text('Family'), findsOneWidget); // Q5: can be set now
    await t.tap(find.text('Looks good'));
    await settle(t);

    expect(find.text('Two last things'), findsOneWidget);
    await t.tap(find.text('Start using Kharcha'));
    await settle(t);

    expect(path(router), Routes.home);
    expect(find.text('Left to spend in December'), findsOneWidget);
    final p = await profile();
    expect((p.nameA, p.nameB, p.onboarded), ('Sumit', 'Sweta', true));

    router.go(Routes.onboarding);
    await settle(t);
    expect(path(router), Routes.home);
  });

  testWidgets('invalid budget text blocks Looks good', (t) async {
    await pumpApp(t);
    await t.tap(find.text('Get started'));
    await settle(t);
    await t.enterText(find.byType(CupertinoTextField).first, 'Sumit');
    await t.enterText(find.byType(CupertinoTextField).last, 'Sweta');
    await t.pump();
    await t.tap(find.text('Continue'));
    await settle(t);
    await t.enterText(find.byType(CupertinoTextField).first, '12x');
    await t.pump();
    expect(find.text('Check the amounts'), findsOneWidget);
    expect(find.text('Looks good'), findsNothing);
  });

  testWidgets('budget typed in setup is stored', (t) async {
    await pumpApp(t);
    await t.tap(find.text('Get started'));
    await settle(t);
    await t.enterText(find.byType(CupertinoTextField).first, 'Sumit');
    await t.enterText(find.byType(CupertinoTextField).last, 'Sweta');
    await t.pump();
    await t.tap(find.text('Continue'));
    await settle(t);
    await t.enterText(find.byType(CupertinoTextField).first, '12000');
    await t.pump();
    await t.tap(find.text('Looks good'));
    await settle(t);
    final rent = (await t.runAsync(() => seeded('Rent')))!;
    expect(rent.monthlyBudget.value, 1200000);
  });

  testWidgets('the recovery alert still shows over /onboarding', (t) async {
    final router = await pumpApp(t);
    showRecoveryAlertWhenReady(router.routerDelegate.navigatorKey);
    // In the app, runApp has a frame pending; a settled test tree has none.
    t.binding.scheduleFrame();
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Saved data could not be opened'), findsOneWidget);
    expect(path(router), Routes.onboarding);
    await t.tap(find.text('OK'));
    await settle(t);
    expect(find.text('Get started'), findsOneWidget);
  });
}
