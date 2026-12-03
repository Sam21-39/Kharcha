import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/app.dart';
import 'package:kharcha/app/app_state.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/app_router.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_banner.dart';
import 'package:kharcha/core/design/widgets/k_glass_button.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/budgets/presentation/pages/budgets_page.dart';
import 'package:kharcha/features/budgets/presentation/widgets/budget_edit_sheet.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/presentation/widgets/entry_row.dart';
import 'package:kharcha/features/home/presentation/pages/home_page.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/settle_up/presentation/pages/settle_up_page.dart';

import '../support/pump_k.dart';
import '../support/test_env.dart';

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

  Finder glass(String label) => find.byWidgetPredicate(
    (w) => w is KGlassButton && w.semanticLabel == label,
  );

  String path(GoRouter r) =>
      r.routerDelegate.currentConfiguration.last.matchedLocation;

  Future<List<String>> ids(WidgetTester t) async =>
      (await t.runAsync(() => entriesRepo.watchAll().first))!
          .map((e) => e.id)
          .toList();

  Future<void> spend(WidgetTester t, Map<String, int> byShortName) =>
      t.runAsync(() async {
        var i = 0;
        for (final MapEntry(:key, :value) in byShortName.entries) {
          final c = await seeded(key);
          await entriesRepo.create(
            expense('s${i++}', categoryId: c.id, rupees: value),
          );
        }
      });

  // Board 34: the month is over, Shopping is the worst category.
  const overMonth = {
    'Loan': 45000,
    'Rent': 10000,
    'Groceries': 6000,
    'Bills': 6000,
    'Transport': 1000,
    'House help': 1000,
    'Health': 2000,
    'Shopping': 5900,
    'Eating out': 4600,
  };

  group('Home', () {
    testWidgets('HomeOver: negative banner names the worst category', (
      t,
    ) async {
      await spend(t, overMonth);
      await pumpApp(t, Routes.home);
      expect(find.text('Over budget in December'), findsOneWidget);
      expect(find.text('Over budget by ₹2,500'), findsOneWidget);
      expect(
        find.text('Shopping & Personal Care went ₹2,900 past its ₹3,000.'),
        findsOneWidget,
      );
      expect(find.byType(KBanner), findsOneWidget);
      expect(find.text('Over by ₹2,900'), findsOneWidget);
      expect(find.text('Almost there · ₹400 left'), findsOneWidget);
    });

    testWidgets('one banner: almost-only month shows the warning', (t) async {
      await spend(t, {'Eating out': 4450});
      await pumpApp(t, Routes.home);
      expect(find.byType(KBanner), findsOneWidget);
      expect(find.text('Eating out is at 89%'), findsOneWidget);
      expect(find.text('₹550 left for the next 29 days.'), findsOneWidget);
    });

    testWidgets('a quiet month has no banner', (t) async {
      await spend(t, {'Groceries': 3200});
      await pumpApp(t, Routes.home);
      expect(find.byType(KBanner), findsNothing);
    });

    testWidgets('glass buttons and See all open Budgets and Settle up', (
      t,
    ) async {
      await spend(t, {'Groceries': 3200});
      final router = await pumpApp(t, Routes.home);
      await t.tap(glass('Settle up'));
      await settle(t);
      expect(path(router), Routes.settleUp);
      expect(find.text('Sweta owes Sumit'), findsOneWidget);
      router.pop();
      await settle(t);
      expect(path(router), Routes.home);

      await t.tap(glass('Budgets'));
      await settle(t);
      expect(path(router), Routes.budgets);
      router.pop();
      await settle(t);

      await t.tap(find.text('See all').first);
      await settle(t);
      expect(path(router), Routes.budgets);
    });
  });

  group('Budgets', () {
    testWidgets('groups, paid state, banner, total in the subtitle', (t) async {
      await spend(t, {'Rent': 10000, 'Eating out': 4450});
      await pumpApp(t, Routes.budgets);
      expect(find.text('December · ₹79,000 a month'), findsOneWidget);
      expect(find.text('NEEDS'), findsOneWidget);
      expect(find.text('WANTS'), findsOneWidget);
      expect(find.text('SAVINGS'), findsOneWidget);
      expect(find.text('Paid for the month'), findsOneWidget);
      expect(find.text('Almost there · ₹550 left'), findsOneWidget);
      expect(find.text('Eating out is at 89%'), findsOneWidget);
      // Unbudgeted and unspent categories are listed too.
      expect(find.text('Family Support'), findsOneWidget);
    });

    testWidgets('Edit opens the editor; Done stores the new total', (t) async {
      final router = await pumpApp(t, Routes.budgets);
      await t.tap(find.text('Edit'));
      await settle(t);
      expect(path(router), Routes.budgetsEdit);
      expect(find.text('Edit budgets'), findsOneWidget);
      expect(find.text('₹79,000'), findsOneWidget);
      expect(
        find.text('Plus ₹8,000 to savings. Total ₹87,000.'),
        findsOneWidget,
      );
      expect(
        find.text('Leave a category at 0 to track it without a budget.'),
        findsOneWidget,
      );

      // First field is Rent: 10,000 -> 12,000 moves the total live.
      await t.enterText(find.byType(CupertinoTextField).first, '12000');
      await t.pump();
      expect(find.text('₹81,000'), findsOneWidget);
      await t.tap(find.text('Done'));
      await settle(t);
      expect(path(router), Routes.budgets);
      expect(find.text('December · ₹81,000 a month'), findsOneWidget);
      final rent = await t.runAsync(() => seeded('Rent'));
      expect(rent!.monthlyBudget, Paise.fromRupees(12000));
    });

    testWidgets('0 means track without a budget; Cancel asks first', (t) async {
      final router = await pumpApp(t, Routes.budgets);
      await t.tap(find.text('Edit'));
      await settle(t);
      await t.enterText(find.byType(CupertinoTextField).first, '0');
      await t.pump();
      expect(find.text('₹69,000'), findsOneWidget);
      await t.tap(find.text('Cancel'));
      await settle(t);
      expect(find.text('Discard changes?'), findsOneWidget);
      await t.tap(find.text('Keep editing'));
      await settle(t);
      expect(path(router), Routes.budgetsEdit);
      await t.tap(find.text('Cancel'));
      await settle(t);
      await t.tap(find.text('Discard'));
      await settle(t);
      expect(path(router), Routes.budgets);
      final rent = await t.runAsync(() => seeded('Rent'));
      expect(rent!.monthlyBudget, Paise.fromRupees(10000));
    });

    testWidgets('total is amountMd and its label stays on one line', (t) async {
      await pumpApp(t, Routes.budgetsEdit);
      final total = t.widget<Text>(find.text('₹79,000'));
      expect(total.style?.fontSize, KText.amountMd.fontSize);
      expect(
        t.getSize(find.text('Monthly spending budget')).height,
        lessThan(KText.subhead.fontSize! * 2),
      );
    });

    testWidgets('junk in a field says so in words and in semantics', (t) async {
      await pumpApp(t, Routes.budgetsEdit);
      expect(find.text('Not an amount'), findsNothing);
      await t.enterText(find.byType(CupertinoTextField).first, 'abc');
      await t.pump();
      expect(find.text('Not an amount'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('monthly budget in rupees')),
        findsWidgets,
      );
      expect(
        t
            .getSemantics(
              find.bySemanticsLabel(RegExp('^Rent.*monthly budget in rupees')),
            )
            .value,
        'not an amount',
      );
      expect(find.textContaining('Done is off until'), findsOneWidget);
    });

    testWidgets('junk in a field disables Done', (t) async {
      await pumpApp(t, Routes.budgetsEdit);
      await t.enterText(find.byType(CupertinoTextField).first, 'abc');
      await t.pump();
      final done = t.getSemantics(find.bySemanticsLabel('Done'));
      expect(done.getSemanticsData().flagsCollection.isEnabled.name, 'isFalse');
    });

    testWidgets('Settings Budgets row opens the page', (t) async {
      final router = await pumpApp(t, Routes.settings);
      expect(find.text('₹79,000'), findsOneWidget);
      await t.tap(find.text('Budgets'));
      await settle(t);
      expect(path(router), Routes.settingsBudgets);
      expect(find.text('Edit'), findsOneWidget);
      // Back returns to Settings, not to Home.
      await t.tap(find.widgetWithText(KGlassPill, 'Settings'));
      await settle(t);
      expect(path(router), Routes.settings);
    });
  });

  group('Transfers', () {
    Future<void> seedTransfer(WidgetTester t) => t.runAsync(() async {
      final c = await seeded('Groceries');
      await entriesRepo.create(expense('x', categoryId: c.id));
      await entriesRepo.create(
        expense('t1', categoryId: c.id, rupees: 850).copyWith(
          kind: Kind.transfer,
          categoryId: null,
          paymentMode: null,
          payee: Payer.b,
        ),
      );
    });

    void expectReadOnly() {
      expect(find.text('Transfer'), findsWidgets);
      expect(find.text('Sumit'), findsOneWidget);
      expect(find.text('Sweta'), findsOneWidget);
      expect(find.text('Delete transfer'), findsOneWidget);
      expect(find.text('Save'), findsNothing);
      expect(find.byType(CupertinoTextField), findsNothing);
      expect(find.text('Who paid'), findsNothing);
    }

    testWidgets('opening one from Home Today shows it read-only', (t) async {
      await seedTransfer(t);
      final router = await pumpApp(t, Routes.home);
      await t.tap(find.text('Settled up'));
      await settle(t);
      expect(path(router), Routes.entry('t1'));
      expectReadOnly();
    });

    testWidgets('Activity: no Duplicate on a transfer, still on a spend', (
      t,
    ) async {
      await seedTransfer(t);
      await pumpApp(t, Routes.activity);
      EntryRow row(String id) => t.widget<EntryRow>(
        find.byWidgetPredicate((w) => w is EntryRow && w.entry.id == id),
      );
      expect(row('t1').onDuplicate, isNull);
      expect(row('t1').onDelete, isNotNull);
      expect(row('x').onDuplicate, isNotNull);
    });

    testWidgets('Delete asks, deletes, offers Undo', (t) async {
      await seedTransfer(t);
      final router = await pumpApp(t, Routes.home);
      unawaited(router.push<void>(Routes.entry('t1')));
      await settle(t);
      expectReadOnly();
      await t.tap(find.text('Delete transfer'));
      await settle(t);
      expect(find.text('Delete this transfer?'), findsOneWidget);
      expect(
        find.textContaining('You can undo this right after.'),
        findsOneWidget,
      );
      await t.tap(find.text('Delete'));
      await settle(t);
      expect(path(router), isNot(Routes.entry('t1')));
      expect(await ids(t), isNot(contains('t1')));
      expect(find.text('Undo'), findsOneWidget);
      await t.tap(find.text('Undo'));
      await settle(t);
      expect(await ids(t), contains('t1'));
    });
  });

  group('Settle up', () {
    Future<void> sample(WidgetTester t) => t.runAsync(() async {
      final g = await seeded('Groceries');
      final b = await seeded('Bills');
      await entriesRepo.create(
        expense('g', categoryId: g.id, rupees: 3200, payer: Payer.b),
      );
      await entriesRepo.create(
        expense('e', categoryId: b.id, rupees: 1500, note: 'Electricity bill'),
      );
    });

    testWidgets('board 15: ₹850, Sumit owes Sweta, what makes it up', (
      t,
    ) async {
      await sample(t);
      await pumpApp(t, Routes.settleUp);
      expect(find.text('December shared spends'), findsOneWidget);
      expect(find.text('₹850'), findsOneWidget);
      expect(find.text('Sumit owes Sweta'), findsOneWidget);
      expect(
        find.text('Shared spends ₹4,700 · each pays ₹2,350'),
        findsOneWidget,
      );
      expect(find.text('Sweta paid'), findsOneWidget);
      expect(find.text('Groceries for both'), findsOneWidget);
      expect(find.text('Sumit paid'), findsOneWidget);
      expect(find.text('Electricity bill'), findsOneWidget);
      expect(find.text('WHAT MAKES IT UP'), findsOneWidget);
    });

    testWidgets('board 16: settle, toast, balance 0, Undo restores ₹850', (
      t,
    ) async {
      await sample(t);
      await pumpApp(t, Routes.settleUp);
      await t.tap(find.text('Mark as settled'));
      await settle(t);
      expect(find.text('Marked settled. ₹850 transfer added.'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
      expect(find.text('All settled up'), findsOneWidget);
      expect(find.text('Mark as settled'), findsNothing);
      expect(find.text('Sumit paid Sweta'), findsOneWidget);

      await t.tap(find.text('Undo'));
      await settle(t);
      expect(find.text('Sumit owes Sweta'), findsOneWidget);
      expect(find.text('₹850'), findsOneWidget);
      expect(find.text('Mark as settled'), findsOneWidget);
    });
  });

  group('Dynamic Type', () {
    // The pages alone: Home beneath the router has its own M1 layout.
    final pages = <String, Widget Function()>{
      'Home': HomePage.new,
      'Budgets': BudgetsPage.new,
      'BudgetEdit': BudgetEditSheet.new,
      'SettleUp': SettleUpPage.new,
    };
    for (final MapEntry(:key, :value) in pages.entries) {
      testWidgets('$key at 2x text does not overflow', (t) async {
        t.view
          ..physicalSize = const Size(390, 844)
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await spend(t, overMonth);
        unmountAfter(t);
        await pumpK(t, value(), textScale: 2);
        await settle(t);
        expect(t.takeException(), isNull);
      });
    }

    for (final w in [390.0, 375.0]) {
      testWidgets(
        'Home at 2x text, ${w.toInt()} wide: past month, long names',
        (t) async {
          t.view
            ..physicalSize = Size(w, 844)
            ..devicePixelRatio = 1;
          addTearDown(t.view.reset);
          await t.runAsync(() async {
            final p = await profile();
            await getIt<ProfileRepository>().save(
              p.copyWith(nameA: 'Sumitabh', nameB: 'Swetambara'),
            );
          });
          await spend(t, overMonth);
          unmountAfter(t);
          await pumpK(t, const HomePage(), textScale: 2);
          await settle(t);
          expect(t.takeException(), isNull);
          // Back a month: the next-month button joins the bar.
          await t.tap(find.bySemanticsLabel(RegExp('^Previous month')));
          await settle(t);
          expect(find.bySemanticsLabel('Next month'), findsOneWidget);
          expect(t.takeException(), isNull);
        },
      );
    }
  });
}
