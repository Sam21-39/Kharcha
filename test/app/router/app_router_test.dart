import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/app.dart';
import 'package:kharcha/app/app_state.dart';
import 'package:kharcha/app/router/app_router.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/k_glass.dart';

Finder _tab(String label) =>
    find.descendant(of: find.byType(KGlass).first, matching: find.text(label));

double _scroll(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;

void main() {
  late AppState appState;

  setUp(() => appState = AppState());
  tearDown(() => appState.dispose());

  Future<GoRouter> pumpApp(
    WidgetTester tester, {
    List<RouteBase> homeSubRoutes = const [],
  }) async {
    final router = buildRouter(appState, homeSubRoutes: homeSubRoutes);
    addTearDown(router.dispose);
    await tester.pumpWidget(App(router: router));
    await tester.pumpAndSettle();
    return router;
  }

  String path(GoRouter r) =>
      r.routerDelegate.currentConfiguration.last.matchedLocation;

  testWidgets('shows four tabs and starts on Home', (tester) async {
    await pumpApp(tester);
    for (final label in ['Home', 'Activity', 'Insights', 'Settings']) {
      expect(_tab(label), findsOneWidget);
    }
    expect(find.text('Home row 1'), findsOneWidget);
  });

  testWidgets('each tab keeps its own scroll position', (tester) async {
    await pumpApp(tester);
    await tester.drag(find.byType(Scrollable), const Offset(0, -300));
    await tester.pumpAndSettle();
    final homeOffset = _scroll(tester);
    expect(homeOffset, greaterThan(0));

    await tester.tap(_tab('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Activity row 1'), findsOneWidget);
    expect(_scroll(tester), 0);

    await tester.tap(_tab('Home'));
    await tester.pumpAndSettle();
    expect(_scroll(tester), homeOffset);
  });

  testWidgets('add button opens a sheet above the tab bar', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Add expense'));
    await tester.pumpAndSettle();
    expect(find.text('Show alert'), findsOneWidget);
  });

  testWidgets('bare / redirects to Home', (tester) async {
    final router = await pumpApp(tester);
    router.go(Routes.root);
    await tester.pumpAndSettle();
    expect(path(router), Routes.home);
  });

  testWidgets('two fast taps on add open one sheet', (tester) async {
    final router = await pumpApp(tester);
    final add = find.bySemanticsLabel('Add expense');
    await tester.tap(add);
    await tester.tap(add, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(path(router), Routes.add);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    // One pop returns to Home; a stacked second sheet would still be open.
    expect(find.text('Show alert'), findsNothing);
    expect(path(router), Routes.home);
  });

  testWidgets('sheet blocks taps on the tab bar', (tester) async {
    final router = await pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Add expense'));
    await tester.pumpAndSettle();
    await tester.tap(_tab('Activity'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(path(router), Routes.add);
    expect(find.text('Show alert'), findsOneWidget);
  });

  testWidgets('re-tapping the current tab pops to its root', (tester) async {
    final router = await pumpApp(
      tester,
      homeSubRoutes: [
        GoRoute(
          path: 'detail',
          builder: (context, state) => const Text('Detail page'),
        ),
      ],
    );
    router.go('${Routes.home}/detail');
    await tester.pumpAndSettle();
    expect(find.text('Detail page'), findsOneWidget);

    await tester.tap(_tab('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Detail page'), findsNothing);
    expect(path(router), Routes.home);
  });
}
