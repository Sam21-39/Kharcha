import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_donut_chart.dart';
import 'package:kharcha/core/design/widgets/k_month_bars.dart';
import 'package:kharcha/core/money/paise.dart';

import '../../../support/pump_k.dart';

KDonutSlice slice(String label, int value, int percent) =>
    (label: label, value: value, percent: percent, amountLabel: '₹$value');

KMonthBar bar(
  String label, {
  int income = 0,
  int spent = 0,
  bool tracked = true,
  bool current = false,
}) => (
  label: label,
  income: Paise.fromRupees(income),
  spent: Paise.fromRupees(spent),
  tracked: tracked,
  current: current,
);

void main() {
  void phone(WidgetTester t) {
    t.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  group('KDonutChart', () {
    final five = [
      slice('Loan', 50, 50),
      slice('Rent', 20, 20),
      slice('Food', 15, 15),
      slice('Fuel', 10, 10),
      slice('Other', 5, 5),
    ];

    for (final b in Brightness.values) {
      testWidgets('biggest slice is chart1, then chart2..4, then a fifth grey '
          '(${b.name})', (t) async {
        phone(t);
        await pumpK(
          t,
          KDonutChart(slices: five, title: 'Spending', emptyLabel: 'None'),
          brightness: b,
        );
        final pie = t.widget<PieChart>(find.byType(PieChart));
        final colors = [for (final s in pie.data.sections) s.color];
        final ctx = t.element(find.byType(PieChart));
        expect(colors, [
          KColors.chart1.resolveFrom(ctx),
          KColors.chart2.resolveFrom(ctx),
          KColors.chart3.resolveFrom(ctx),
          KColors.chart4.resolveFrom(ctx),
          KColors.surface3.resolveFrom(ctx),
        ]);
        expect(pie.data.sections.map((s) => s.value), [
          50.0,
          20.0,
          15.0,
          10.0,
          5.0,
        ]);
      });
    }

    testWidgets('legend writes names and percentages; one spoken summary', (
      t,
    ) async {
      phone(t);
      final h = t.ensureSemantics();
      await pumpK(
        t,
        KDonutChart(slices: five, title: 'Spending', emptyLabel: 'None'),
      );
      expect(find.text('Loan'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Spending: Loan, 50 percent, ₹50; Rent, 20 percent, ₹20; '
          'Food, 15 percent, ₹15; Fuel, 10 percent, ₹10; '
          'Other, 5 percent, ₹5',
        ),
        findsOneWidget,
      );
      h.dispose();
    });

    testWidgets('empty: a ring and its words, no pie', (t) async {
      phone(t);
      final h = t.ensureSemantics();
      await pumpK(
        t,
        const KDonutChart(slices: [], title: 'Spending', emptyLabel: 'None'),
      );
      expect(find.byType(PieChart), findsNothing);
      expect(find.text('None'), findsOneWidget);
      expect(find.bySemanticsLabel('Spending: None'), findsOneWidget);
      h.dispose();
    });

    testWidgets('Reduce Motion draws without animation', (t) async {
      phone(t);
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await pumpK(
        t,
        KDonutChart(slices: five, title: 'Spending', emptyLabel: 'None'),
      );
      expect(t.widget<PieChart>(find.byType(PieChart)).duration, Duration.zero);
    });

    testWidgets('2x text at 390 wide: no overflow, legend under the ring', (
      t,
    ) async {
      phone(t);
      await pumpK(
        t,
        KDonutChart(slices: five, title: 'Spending', emptyLabel: 'None'),
        textScale: 2,
      );
      expect(t.takeException(), isNull);
      expect(
        t.getTopLeft(find.text('Loan')).dy,
        greaterThan(t.getBottomLeft(find.byType(PieChart)).dy),
      );
    });
  });

  group('KMonthBars', () {
    final bars = [
      bar('Sep', tracked: false),
      bar('Oct', income: 90, spent: 40),
      bar('Nov', income: 100, spent: 60),
      bar('Dec', income: 100, spent: 41, current: true),
    ];

    testWidgets('income chart3, spent chart2, current spent chart1', (t) async {
      phone(t);
      await pumpK(t, KMonthBars(bars: bars, title: 'Income versus spent'));
      final chart = t.widget<BarChart>(find.byType(BarChart));
      final ctx = t.element(find.byType(BarChart));
      final groups = chart.data.barGroups;
      expect(groups[0].barRods, hasLength(1), reason: 'untracked: hairline');
      expect(groups[0].barRods.single.color, KColors.surface2.resolveFrom(ctx));
      expect(groups[1].barRods.map((r) => r.color), [
        KColors.chart3.resolveFrom(ctx),
        KColors.chart2.resolveFrom(ctx),
      ]);
      expect(groups[3].barRods.map((r) => r.color), [
        KColors.chart3.resolveFrom(ctx),
        KColors.chart1.resolveFrom(ctx),
      ]);
      expect(groups[3].barRods[1].toY, Paise.fromRupees(41).value.toDouble());
    });

    testWidgets('month labels, legend, note, spoken summary', (t) async {
      phone(t);
      final h = t.ensureSemantics();
      await pumpK(
        t,
        KMonthBars(
          bars: bars,
          title: 'Income versus spent',
          note: 'Tracking began in Oct',
        ),
      );
      for (final m in ['Sep', 'Oct', 'Nov', 'Dec', 'Income', 'Spent']) {
        expect(find.text(m), findsOneWidget);
      }
      expect(find.text('Tracking began in Oct'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Income versus spent, last 4 months. Sep: not tracked; '
          'Oct: income ₹90, spent ₹40; Nov: income ₹100, spent ₹60; '
          'Dec: income ₹100, spent ₹41. Tracking began in Oct.',
        ),
        findsOneWidget,
      );
      h.dispose();
    });

    testWidgets('all zero does not divide by zero', (t) async {
      phone(t);
      await pumpK(
        t,
        KMonthBars(
          bars: [bar('Sep', tracked: false), bar('Oct', tracked: false)],
          title: 'x',
        ),
      );
      expect(t.takeException(), isNull);
    });

    testWidgets('2x text at 390 wide: no overflow', (t) async {
      phone(t);
      await pumpK(
        t,
        KMonthBars(bars: bars, title: 'x', note: 'Tracking began in Oct'),
        textScale: 2,
      );
      expect(t.takeException(), isNull);
    });
  });
}
