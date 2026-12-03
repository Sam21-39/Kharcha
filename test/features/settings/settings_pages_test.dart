import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/app.dart';
import 'package:kharcha/app/app_state.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/app_router.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/widgets/k_chip.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/share/file_sharer.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';

import '../../support/test_env.dart';

class _Sharer extends FileSharer {
  new(this.log);

  final List<Map<String, String>> log;

  @override
  Future<void> share(Map<String, String> files, {Rect? origin}) async =>
      log.add(files);
}

void main() {
  setUp(() => setUpEnv(nameA: 'Sumit', nameB: 'Sweta'));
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

  Future<GoRouter> pumpApp(WidgetTester tester, String location) async {
    tester.view
      ..physicalSize = const Size(430, 932)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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

  String path(GoRouter r) =>
      r.routerDelegate.currentConfiguration.last.matchedLocation;

  testWidgets('Settings shows the profile, counts and dimmed unbuilt rows', (
    t,
  ) async {
    await pumpApp(t, Routes.settings);
    expect(find.text('Sumit'), findsOneWidget);
    expect(find.text('Household with Sweta'), findsOneWidget);
    expect(find.text('₹79,000'), findsOneWidget);
    expect(find.text('13'), findsOneWidget);
    for (final label in ['Google Sheet sync', 'Import CSV']) {
      final flags = t
          .getSemantics(find.bySemanticsLabel(RegExp('^$label')).first)
          .getSemanticsData()
          .flagsCollection;
      expect(flags.isEnabled, Tristate.isFalse, reason: label);
    }
    // Tapping a dimmed row does nothing.
    await t.tap(find.text('Import CSV'));
    await settle(t);
    expect(path(await _routerOf(t)), Routes.settings);
  });

  testWidgets('Recurring row shows the live count and opens the page', (
    t,
  ) async {
    final rules = getIt<RecurringRepository>();
    await t.runAsync(() async {
      final cat = await seeded('Rent');
      for (final (id, deleted) in [('a', false), ('b', false), ('c', true)]) {
        await rules.upsert(
          RecurringRule(
            id: id,
            householdId: 'h',
            template: RecurringTemplate(
              kind: Kind.expense,
              amount: Paise.fromRupees(100),
              payer: Payer.a,
              categoryId: cat.id,
            ),
            dayOfMonth: 1,
            startsOn: DateTime.utc(2027),
          ),
        );
        if (deleted) await rules.softDelete(id);
      }
    });
    final router = await pumpApp(t, Routes.settings);
    expect(
      find.bySemanticsLabel(RegExp(r'^Recurring, 2$')),
      findsOneWidget,
      reason: 'deleted rules are not counted',
    );
    await t.tap(find.text('Recurring'));
    await settle(t);
    expect(path(router), Routes.settingsRecurring);
  });

  testWidgets('Settings toggles are stored', (t) async {
    await pumpApp(t, Routes.settings);
    await t.ensureVisible(find.text('Daily reminder'));
    await t.tap(find.byType(CupertinoSwitch).first);
    await settle(t);
    expect((await t.runAsync(profile))!.faceIdLock, isFalse);
  });

  testWidgets('Household rename flows to the add sheet hint', (t) async {
    final router = await pumpApp(t, Routes.settings);
    await t.tap(find.text('Household with Sweta'));
    await settle(t);
    expect(path(router), Routes.household);
    final yours = find.byType(CupertinoTextField).first;
    expect(
      t.widget<CupertinoTextField>(yours).controller!.text,
      'Sumit',
      reason: 'filled from the profile',
    );
    await t.enterText(yours, 'Sam');
    await settle(t);
    expect((await t.runAsync(profile))!.nameA, 'Sam');

    router.go(Routes.home);
    await settle(t);
    await t.tap(find.bySemanticsLabel('Add expense'));
    await settle(t);
    expect(find.textContaining('Sam'), findsWidgets);
    expect(find.textContaining('Sumit'), findsNothing);
  });

  testWidgets('Renaming a category updates the chips and the rows', (t) async {
    await t.runAsync(() async {
      final c = await seeded('Groceries');
      await entriesRepo.create(
        expense('e1', categoryId: c.id, rupees: 450, note: 'Vegetables'),
      );
    });
    final router = await pumpApp(t, Routes.categories);
    expect(find.text('Needs'.toUpperCase()), findsOneWidget);
    await t.tap(find.text('Groceries'));
    await settle(t);
    expect(find.text('Edit category'), findsOneWidget);
    final fields = find.byType(CupertinoTextField);
    await t.enterText(fields.first, 'Food and milk');
    await t.enterText(fields.last, 'Food');
    await t.pump();
    await t.tap(find.text('Save'));
    await settle(t);
    expect(find.text('Edit category'), findsNothing);
    expect(find.text('Food'), findsOneWidget);

    // Rows: Home and Activity subtitles carry the chip label.
    router.go(Routes.activity);
    await settle(t);
    expect(find.textContaining('Food ·'), findsOneWidget);

    // Chips on the add sheet.
    router.go(Routes.home);
    await settle(t);
    await t.tap(find.bySemanticsLabel('Add expense'));
    await settle(t);
    expect(find.widgetWithText(KChip, 'Food'), findsOneWidget);
    expect(find.widgetWithText(KChip, 'Groceries'), findsNothing);
  });

  testWidgets('An archived category leaves the add sheet chips', (t) async {
    await pumpApp(t, Routes.categories);
    await t.tap(find.text('Rent'));
    await settle(t);
    await t.ensureVisible(find.text('Archive category'));
    await t.tap(find.text('Archive category'));
    await settle(t);
    expect(find.text('ARCHIVED'), findsOneWidget);

    final router = await _routerOf(t);
    router.go(Routes.home);
    await settle(t);
    await t.tap(find.bySemanticsLabel('Add expense'));
    await settle(t);
    expect(find.widgetWithText(KChip, 'Rent'), findsNothing);
  });

  testWidgets('Export: Save as CSV file shares both files', (t) async {
    final log = <Map<String, String>>[];
    await getIt.unregister<FileSharer>();
    getIt.registerSingleton<FileSharer>(_Sharer(log));
    await t.runAsync(() async {
      final c = await seeded('Groceries');
      await entriesRepo.create(
        expense('e1', categoryId: c.id, rupees: 450, note: 'Vegetables'),
      );
    });
    await pumpApp(t, Routes.settings);
    await t.ensureVisible(find.text('Export'));
    await t.tap(find.text('Export'));
    await t.pumpAndSettle();
    expect(find.text('Export December 2026'), findsOneWidget);
    expect(find.text('Save as CSV file'), findsOneWidget);
    expect(find.text('Choose months…'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    await t.tap(find.text('Save as CSV file'));
    await settle(t);
    expect(log, hasLength(1));
    expect(log.single['kharcha-expenses-2026-12.csv'], contains('Vegetables'));
    expect(log.single.keys, contains('kharcha-income-2026-12.csv'));
  });

  testWidgets('Export: Choose months opens the range wheels', (t) async {
    final log = <Map<String, String>>[];
    await getIt.unregister<FileSharer>();
    getIt.registerSingleton<FileSharer>(_Sharer(log));
    await pumpApp(t, Routes.settings);
    await t.ensureVisible(find.text('Export'));
    await t.tap(find.text('Export'));
    await t.pumpAndSettle();
    await t.tap(find.text('Choose months…'));
    await t.pumpAndSettle();
    expect(find.text('From'), findsOneWidget);
    expect(find.text('To'), findsOneWidget);
    await t.tap(find.text('Export').last);
    await settle(t);
    expect(log, hasLength(1));
  });
}

Future<GoRouter> _routerOf(WidgetTester t) async =>
    GoRouter.of(t.element(find.byType(CupertinoPageScaffold).first));
