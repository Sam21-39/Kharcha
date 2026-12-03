import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/app.dart';
import 'package:kharcha/app/app_state.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/app_router.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/widgets/k_chip.dart';
import 'package:kharcha/core/design/widgets/k_payer_badge.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/categories/presentation/widgets/category_picker_sheet.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/presentation/pages/edit_entry_page.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';

import '../support/test_env.dart';

void main() {
  late AppState appState;

  setUp(() async {
    appState = AppState();
    await setUpEnv();
  });
  tearDown(() async {
    appState.dispose();
    await tearDownEnv();
  });

  // Drift answers on real time: let it, then draw.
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
    final router = buildRouter(appState);
    addTearDown(router.dispose);
    unmountAfter(tester);
    addTearDown(toasts.dismiss);
    await tester.pumpWidget(App(router: router, toasts: toasts));
    await tester.pumpAndSettle();
    if (location == Routes.add || location.startsWith('/entry/')) {
      unawaited(router.push<void>(location));
    } else {
      router.go(location);
    }
    await settle(tester);
    return router;
  }

  Future<List<String>> ids(WidgetTester t) async =>
      (await t.runAsync(() => entriesRepo.watchAll().first))!
          .map((e) => e.id)
          .toList();

  Future<void> seedGroceries(WidgetTester t, {int rupees = 450}) async {
    await t.runAsync(() async {
      final c = await seeded('Groceries');
      await entriesRepo.create(
        expense('e1', categoryId: c.id, rupees: rupees, note: 'Vegetables'),
      );
    });
  }

  testWidgets('Home: empty month shows the empty state', (t) async {
    await pumpApp(t, Routes.home);
    expect(find.text('Left to spend in December'), findsOneWidget);
    expect(find.text('No spends yet this month'), findsOneWidget);
  });

  testWidgets('Home: spend lowers the hero and lists the row', (t) async {
    await seedGroceries(t);
    await pumpApp(t, Routes.home);
    expect(find.text('₹78,550'), findsOneWidget);
    expect(find.textContaining('Vegetables'), findsOneWidget);
  });

  testWidgets('Activity: no match shows the empty state', (t) async {
    await seedGroceries(t);
    await pumpApp(t, Routes.activity);
    await t.enterText(find.byType(CupertinoTextField), 'zzz');
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(find.text('Nothing matches “zzz”'), findsOneWidget);
  });

  testWidgets('Add: Save says Enter an amount at 0, double Save gives one', (
    t,
  ) async {
    await pumpApp(t, Routes.add);
    expect(find.text('Enter an amount'), findsOneWidget);
    for (final d in ['4', '5', '0']) {
      await t.tap(find.text(d).first);
      await t.pump();
    }
    expect(find.text('Choose a category'), findsOneWidget);
    await t.tap(find.text('Groceries').first);
    await settle(t);
    expect(find.text('Save · ₹450'), findsOneWidget);
    final save = find.text('Save · ₹450');
    await t.tap(save);
    await t.tap(save, warnIfMissed: false);
    await settle(t);
    expect(await ids(t), hasLength(1));
  });

  testWidgets('Category picker: search filters across groups, tap chooses', (
    t,
  ) async {
    await pumpApp(t, Routes.add);
    await t.tap(find.text('4').first);
    await t.ensureVisible(find.text('More'));
    await t.tap(find.text('More'));
    await t.pumpAndSettle();
    final picker = find.byType(CategoryPickerSheet);
    Finder inPicker(String text) =>
        find.descendant(of: picker, matching: find.text(text));
    // Before searching, every group and category is listed.
    expect(inPicker('Needs'), findsOneWidget);
    expect(inPicker('Groceries'), findsOneWidget);

    await t.enterText(find.byType(CupertinoTextField).last, 'sav');
    await t.pumpAndSettle();
    // Savings is the only match: its group stays, the others go.
    expect(inPicker('Savings'), findsNWidgets(2)); // group title and chip
    expect(inPicker('Groceries'), findsNothing);
    expect(inPicker('Needs'), findsNothing);
    expect(inPicker('Wants'), findsNothing);

    await t.tap(
      find.descendant(of: picker, matching: find.byType(KChip)).first,
    );
    await t.pumpAndSettle();
    expect(picker, findsNothing);
    expect(find.text('Save · ₹4'), findsOneWidget);
    final chosen = t.widget<KChip>(find.widgetWithText(KChip, 'Savings'));
    expect(chosen.selected, isTrue);
  });

  testWidgets('Edit: Cancel without changes closes', (t) async {
    await seedGroceries(t);
    await pumpApp(t, Routes.entry('e1'));
    expect(find.text('Edit expense'), findsOneWidget);

    await t.tap(find.text('Cancel'));
    await settle(t);
    expect(find.text('Edit expense'), findsNothing);
  });

  testWidgets('Edit: Cancel after a change asks before discarding', (t) async {
    await seedGroceries(t);
    await pumpApp(t, Routes.entry('e1'));
    await t.enterText(find.byType(CupertinoTextField).first, 'Changed');
    await t.pump();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await t.tap(find.text('Keep editing'));
    await t.pumpAndSettle();
    expect(find.text('Edit expense'), findsOneWidget);
  });

  testWidgets('Edit: Discard closes the sheet and leaves the row alone', (
    t,
  ) async {
    await seedGroceries(t);
    await pumpApp(t, Routes.entry('e1'));
    await t.enterText(find.byType(CupertinoTextField).last, 'Changed');
    await t.pump();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    await t.tap(find.text('Discard'));
    await settle(t);
    expect(find.text('Edit expense'), findsNothing);
    final row = (await t.runAsync(() => entriesRepo.watchById('e1').first))!;
    expect(row.note, 'Vegetables');
  });

  testWidgets('Edit: the sheet cannot be swiped away past its discard prompt', (
    t,
  ) async {
    await seedGroceries(t);
    await pumpApp(t, Routes.entry('e1'));
    // A drag pops the route straight away, past PopScope, so it is off.
    final route = ModalRoute.of(t.element(find.text('Edit expense')))!;
    expect((route as CupertinoSheetRoute<void>).enableDrag, isFalse);

    await t.enterText(find.byType(CupertinoTextField).last, 'Changed');
    await t.pump();
    await t.flingFrom(const Offset(215, 300), const Offset(0, 600), 6000);
    await settle(t);
    expect(find.text('Edit expense'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is EditableText && w.controller.text == 'Changed',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Add: the sheet can still be swiped away', (t) async {
    await pumpApp(t, Routes.add);
    final route = ModalRoute.of(t.element(find.text('Enter an amount')))!;
    expect((route as CupertinoSheetRoute<void>).enableDrag, isTrue);
  });

  testWidgets('Edit: delete shows undo copy, Undo restores the same id', (
    t,
  ) async {
    await seedGroceries(t);
    await pumpApp(t, Routes.entry('e1'));
    await t.ensureVisible(find.text('Delete expense'));
    await t.tap(find.text('Delete expense'));
    await t.pumpAndSettle();
    expect(
      find.textContaining('You can undo this right after.'),
      findsOneWidget,
    );
    await t.tap(find.text('Delete').last);
    await t.pumpAndSettle();
    expect(await ids(t), isEmpty);
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(await ids(t), ['e1']);
  });

  group('Board polish', () {
    Future<void> named(WidgetTester t) => t.runAsync(() async {
      final p = await profile();
      await getIt<ProfileRepository>().save(
        p.copyWith(nameA: 'Sumit', nameB: 'Sweta'),
      );
    });

    testWidgets('Home: OK per day is whole rupees', (t) async {
      await pumpApp(t, Routes.home);
      // ₹79,000 over 29 days left (3 to 31 Dec) is ₹2,724.13 a day.
      expect(find.text('₹2,724'), findsOneWidget);
      expect(find.textContaining('2,724.'), findsNothing);
    });

    testWidgets('Activity: day headings are uppercase', (t) async {
      await seedGroceries(t);
      await pumpApp(t, Routes.activity);
      expect(find.text('TODAY, 3 DEC'), findsOneWidget);
    });

    testWidgets('Edit: short category name, payer badge, Added by footer', (
      t,
    ) async {
      await named(t);
      await seedGroceries(t);
      await pumpApp(t, Routes.entry('e1'));
      final page = find.byType(EditEntryPage);
      Finder onPage(String text) =>
          find.descendant(of: page, matching: find.text(text));
      expect(onPage('Groceries'), findsOneWidget);
      expect(onPage('Groceries & Daily Needs'), findsNothing);
      // Who paid: the badge sits beside the name.
      final row = find.ancestor(
        of: find.text('Sumit'),
        matching: find.byType(Row),
      );
      expect(
        find.descendant(of: row.first, matching: find.byType(KPayerBadge)),
        findsOneWidget,
      );
      await t.ensureVisible(find.textContaining('Added by'));
      expect(find.textContaining('Added by Sumit · 3 Dec,'), findsOneWidget);
      expect(find.textContaining('Saved '), findsNothing);
    });

    testWidgets('Edit: no payer name falls back to Saved footer', (t) async {
      await seedGroceries(t);
      await pumpApp(t, Routes.entry('e1'));
      await t.ensureVisible(find.textContaining('Saved '));
      expect(find.textContaining('Added by'), findsNothing);
    });

    testWidgets('Edit: generated entry shows no footer', (t) async {
      await t.runAsync(() async {
        final c = await seeded('Groceries');
        await entriesRepo.createAbsent([
          expense('g1', categoryId: c.id, rupees: 450, note: 'Rent'),
        ]);
      });
      await pumpApp(t, Routes.entry('g1'));
      expect(find.textContaining('Saved '), findsNothing);
      expect(find.textContaining('Added by'), findsNothing);
      expect(find.textContaining('1970'), findsNothing);
    });

    testWidgets('Edit: amount header is centred', (t) async {
      await seedGroceries(t);
      await pumpApp(t, Routes.entry('e1'));
      final header = t.getCenter(
        find
            .descendant(
              of: find.byType(EditEntryPage),
              matching: find.text('₹450'),
            )
            .first,
      );
      expect(header.dx, closeTo(215, 1));
    });

    testWidgets('Add: the page behind is dimmed, not hidden', (t) async {
      await pumpApp(t, Routes.add);
      // Home is still in the tree under the sheet.
      expect(
        find.text('Left to spend in December', skipOffstage: false),
        findsOneWidget,
      );
    });
  });

  group('Home status', () {
    Future<void> spend(WidgetTester t, {required int groceries}) async {
      await t.runAsync(() async {
        final budgets = {
          'Rent': 10000,
          'Bills': 6000,
          'Transport': 1000,
          'House help': 1000,
          'Health': 2000,
          'Loan': 45000,
          'Eating out': 5000,
          'Shopping': 3000,
          'Groceries': groceries,
        };
        for (final MapEntry(:key, :value) in budgets.entries) {
          final c = await seeded(key);
          await entriesRepo.create(
            expense('e$key', categoryId: c.id, rupees: value),
          );
        }
      });
    }

    testWidgets('over budget: card and category row say Over by', (t) async {
      await spend(t, groceries: 7000);
      await pumpApp(t, Routes.home);
      expect(find.text('Over budget in December'), findsOneWidget);
      expect(find.text('Over by ₹1,000'), findsNWidgets(2)); // card and row
    });

    testWidgets('85% spent: Almost there, still Left to spend', (t) async {
      await t.runAsync(() async {
        for (final (name, rupees) in [('Loan', 45000), ('Rent', 10000)]) {
          final c = await seeded(name);
          await entriesRepo.create(
            expense('e$name', categoryId: c.id, rupees: rupees),
          );
        }
        final g = await seeded('Groceries');
        await entriesRepo.create(expense('g', categoryId: g.id, rupees: 6000));
        final b = await seeded('Bills');
        await entriesRepo.create(expense('b', categoryId: b.id, rupees: 6000));
        final tr = await seeded('Transport');
        await entriesRepo.create(expense('t', categoryId: tr.id, rupees: 1000));
      });
      await pumpApp(t, Routes.home);
      expect(find.text('Left to spend in December'), findsOneWidget);
      expect(find.text('Almost there'), findsOneWidget);
    });
  });

  testWidgets('Activity: a day heading shows the day net', (t) async {
    await t.runAsync(() async {
      final c = await seeded('Groceries');
      await entriesRepo.create(expense('x', categoryId: c.id, rupees: 3200));
      await entriesRepo.create(
        expense(
          'y',
          categoryId: c.id,
          rupees: 60200,
        ).copyWith(kind: Kind.income, categoryId: null, incomeSource: 'Salary'),
      );
      await entriesRepo.create(
        expense(
          'z',
          categoryId: c.id,
          rupees: 450,
          on: DateTime.utc(2026, 12, 2),
        ),
      );
    });
    await pumpApp(t, Routes.activity);
    expect(find.text('+${formatInr(Paise.fromRupees(57000))}'), findsOneWidget);
    // A spend-only day shows what was spent, unsigned.
    expect(find.text('₹450'), findsWidgets);
  });

  group('Haptics', () {
    late List<String> buzzes;
    setUp(() => buzzes = []);

    void listen(WidgetTester t) {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (c) async {
          if (c.method == 'HapticFeedback.vibrate') {
            buzzes.add((c.arguments as String).split('.').last);
          }
          return null;
        },
      );
      addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
    }

    Future<void> saveGroceries(WidgetTester t, String digits) async {
      await pumpApp(t, Routes.add);
      for (final d in digits.split('')) {
        await t.tap(find.text(d).first);
        await t.pump();
      }
      await t.tap(find.text('Groceries').first);
      await settle(t);
      await t.tap(find.textContaining('Save ·'));
      await settle(t);
    }

    testWidgets('Save buzzes success', (t) async {
      listen(t);
      await saveGroceries(t, '450');
      expect(buzzes.where((b) => b.endsWith('Notification')), [
        'successNotification',
      ]);
    });

    testWidgets('a save that pushes a budget over buzzes warning', (t) async {
      listen(t);
      await saveGroceries(t, '9000'); // Groceries budget is ₹6,000
      expect(buzzes.where((b) => b.endsWith('Notification')), [
        'warningNotification',
      ]);
    });
  });
}
