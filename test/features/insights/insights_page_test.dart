import 'package:cupertino_ui/cupertino_ui.dart' show Scrollable;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/features/entries/domain/payer.dart';

import '../../support/pump_app.dart';
import '../../support/test_env.dart';

// Today is Thursday 3 Dec 2026.
void main() {
  setUp(() => setUpEnv(nameA: 'Sumit', nameB: 'Sweta'));
  tearDown(tearDownEnv);

  Future<void> seedMonth(WidgetTester t) => t.runAsync(() async {
    final loan = await seeded('Loan');
    final rent = await seeded('Rent');
    final groceries = await seeded('Groceries');
    final e = entriesRepo;
    await e.create(
      expense(
        'loan',
        categoryId: loan.id,
        rupees: 45000,
        on: DateTime.utc(2026, 12),
      ),
    );
    await e.create(
      expense(
        'rent',
        categoryId: rent.id,
        rupees: 10000,
        payer: Payer.j,
        on: DateTime.utc(2026, 12),
      ),
    );
    await e.create(
      expense('veg', categoryId: groceries.id, rupees: 3200, payer: Payer.b),
    );
    await e.create(
      expense(
        'old',
        categoryId: groceries.id,
        rupees: 500,
        on: DateTime.utc(2026, 11, 20),
      ),
    );
  });

  testWidgets('board 11: heading, total, donut, bars, who paid', (t) async {
    final h = t.ensureSemantics();
    await seedMonth(t);
    await pumpApp(t, Routes.insights);
    expect(find.text('Insights'), findsWidgets);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Spent in December'), findsOneWidget);
    expect(find.text('₹58,200'), findsOneWidget);
    // Legend: names and whole percentages that sum to 100.
    for (final s in ['Loan', 'Rent', 'Groceries']) {
      expect(find.text(s), findsOneWidget);
    }
    expect(find.text('77%'), findsOneWidget);
    expect(find.text('17%'), findsOneWidget);
    expect(find.text('6%'), findsOneWidget);
    expect(find.text('Income vs spent'), findsOneWidget);
    expect(find.text('Last 4 months'), findsOneWidget);
    expect(find.text('Tracking began in Nov'), findsOneWidget);
    expect(find.text('Who paid'), findsOneWidget);
    expect(find.text('₹45,000'), findsOneWidget);
    expect(find.text('₹3,200'), findsOneWidget);
    expect(find.text('₹10,000'), findsOneWidget);
    expect(find.text('Joint'), findsOneWidget);
    // Charts are spoken, not drawn for the screen reader.
    expect(
      find.bySemanticsLabel(RegExp('^Spending by category: Loan, 77 percent')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        RegExp(r'^Income versus spent, last 4 months\. Sep: not tracked'),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Sumit paid ₹45,000, 77 percent'),
      findsOneWidget,
    );
    expect(find.byType(PieChart), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
    h.dispose();
  });

  testWidgets('Week, Month and Year switch the heading and the numbers', (
    t,
  ) async {
    await seedMonth(t);
    await pumpApp(t, Routes.insights);
    await t.tap(find.text('Week'));
    await settle(t);
    expect(find.text('Spent this week'), findsOneWidget);
    expect(find.text('30 Nov – 6 Dec'), findsOneWidget);
    expect(find.text('₹58,200'), findsOneWidget);
    await t.tap(find.text('Year'));
    await settle(t);
    expect(find.text('Spent in 2026'), findsOneWidget);
    expect(find.text('₹58,700'), findsOneWidget);
    await t.tap(find.text('Month'));
    await settle(t);
    expect(find.text('Spent in December'), findsOneWidget);
  });

  testWidgets('empty: zero, an empty ring with words, nothing tracked', (
    t,
  ) async {
    await pumpApp(t, Routes.insights);
    expect(find.text('₹0'), findsWidgets);
    expect(find.text('No spending yet'), findsOneWidget);
    expect(find.byType(PieChart), findsNothing);
    expect(find.text('Nothing tracked yet'), findsOneWidget);
    expect(find.text('0%'), findsNothing);
  });

  for (final width in [390.0, 375.0]) {
    testWidgets('2x text at $width wide: every period lays out', (t) async {
      await seedMonth(t);
      await pumpApp(t, Routes.insights, width: width, textScale: 2);
      for (final p in ['Week', 'Month', 'Year']) {
        await t.ensureVisible(find.text(p));
        await t.tap(find.text(p));
        await settle(t);
        expect(t.takeException(), isNull, reason: p);
        await t.scrollUntilVisible(
          find.text('Who paid'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(t.takeException(), isNull, reason: p);
      }
    });
  }
}
