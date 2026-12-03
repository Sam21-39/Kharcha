import 'dart:ui' show Tristate;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_budget_row.dart';
import 'package:kharcha/core/design/widgets/k_empty_state.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_form_row.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/design/widgets/k_payer_badge.dart';
import 'package:kharcha/core/design/widgets/k_progress_bar.dart';
import 'package:kharcha/core/design/widgets/k_status.dart';
import 'package:kharcha/core/design/widgets/k_step_dots.dart';
import 'package:kharcha/core/design/widgets/k_summary_card.dart';
import 'package:kharcha/core/design/widgets/k_transaction_row.dart';
import 'package:kharcha/core/money/paise.dart';

import '../../../support/pump_k.dart';

Paise r(int rupees) => Paise.fromRupees(rupees);

void main() {
  group('KPayerBadge', () {
    for (final shape in KPayerShape.values) {
      for (final b in Brightness.values) {
        testWidgets('${shape.name}, ${b.name}', (tester) async {
          await pumpK(
            tester,
            KPayerBadge(shape: shape, initials: 'Sw'),
            brightness: b,
          );
          expect(find.text('Sw'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('KTransactionRow', () {
    testWidgets('expense is ink with no minus; semantics read it whole', (
      tester,
    ) async {
      await pumpK(
        tester,
        const KTransactionRow(
          icon: KIcons.shoppingCart,
          title: 'Vegetables and milk',
          subtitle: 'Groceries · UPI',
          amount: '₹450',
        ),
      );
      expect(find.text('₹450'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('₹450')).style?.color,
        isNot(KColors.positive),
      );
      expect(
        find.bySemanticsLabel('Vegetables and milk, Groceries · UPI, ₹450'),
        findsOneWidget,
      );
      expect(
        tester.getSize(find.byType(KTransactionRow)).height,
        greaterThanOrEqualTo(KSize.row),
      );
    });

    testWidgets('income shows + in positive; recurring adds Monthly', (
      tester,
    ) async {
      await pumpK(
        tester,
        const KTransactionRow(
          icon: KIcons.wallet,
          title: 'Salary',
          subtitle: 'Income',
          amount: '+₹92,000',
          income: true,
          recurring: true,
        ),
      );
      expect(find.text('+₹92,000'), findsOneWidget);
      expect(find.text('Monthly'), findsOneWidget);
      final color = tester.widget<Text>(find.text('+₹92,000')).style?.color;
      expect(color, isNotNull);
      expect(
        CupertinoDynamicColor.resolve(
          color!,
          tester.element(find.text('Salary')),
        ),
        CupertinoDynamicColor.resolve(
          KColors.positive,
          tester.element(find.text('Salary')),
        ),
      );
    });

    testWidgets('tap, swipe left deletes, swipe right duplicates', (
      tester,
    ) async {
      final calls = <String>[];
      await pumpK(
        tester,
        KTransactionRow(
          dismissKey: const ValueKey('r'),
          icon: KIcons.cake,
          title: 'Swiggy dinner',
          subtitle: 'Eating out · Card',
          amount: '₹850',
          onTap: () => calls.add('tap'),
          onDelete: () => calls.add('delete'),
          onDuplicate: () => calls.add('duplicate'),
        ),
      );
      await tester.tap(find.text('Swiggy dinner'));
      await tester.drag(find.text('Swiggy dinner'), const Offset(-600, 0));
      await tester.pumpAndSettle();
      await tester.drag(find.text('Swiggy dinner'), const Offset(600, 0));
      await tester.pumpAndSettle();
      expect(calls, ['tap', 'delete', 'duplicate']);
      // The row stays; the list decides what to do.
      expect(find.text('Swiggy dinner'), findsOneWidget);
    });

    testWidgets('swipes are also offered as accessibility actions', (
      tester,
    ) async {
      await pumpK(
        tester,
        KTransactionRow(
          dismissKey: const ValueKey('r'),
          icon: KIcons.cake,
          title: 'x',
          subtitle: 'y',
          amount: '₹1',
          onDelete: () {},
          onDuplicate: () {},
        ),
      );
      final data = tester
          .getSemantics(find.byType(KTransactionRow))
          .getSemanticsData();
      expect(data.customSemanticsActionIds, hasLength(2));
    });
  });

  group('KProgressBar and KStatus', () {
    testWidgets('fills to the value, clamped', (tester) async {
      await pumpK(
        tester,
        const SizedBox(
          width: 200,
          child: Column(
            children: [
              KProgressBar(value: 0.5),
              KProgressBar(value: 2, status: KStatus.over),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final fills = tester.widgetList<FractionallySizedBox>(
        find.byType(FractionallySizedBox),
      );
      expect(fills.map((f) => f.widthFactor), [0.5, 1.0]);
    });

    test('every status has words and an icon, never colour alone', () {
      for (final s in KStatus.values) {
        expect(s.label, isNotEmpty);
        expect(s.icon, isA<KIcons>());
      }
    });
  });

  group('KSummaryCard', () {
    KSummaryCard card({KStatus? status, String? statusLabel}) => KSummaryCard(
      label: 'Left to spend in December',
      hero: '₹22,450',
      progress: 0.73,
      detail: '₹61,550 spent of ₹84,000',
      status: status,
      statusLabel: statusLabel,
      stats: const [
        KStat(value: '₹774', label: 'OK per day'),
        KStat(value: '+₹1,49,000', label: 'Income', positive: true),
        KStat(value: '₹8,000', label: 'Saved'),
      ],
    );

    for (final (status, label) in [
      (KStatus.onTrack, 'On track'),
      (KStatus.almost, 'Almost there'),
      (KStatus.over, 'Over by ₹3,600'),
    ]) {
      for (final b in Brightness.values) {
        testWidgets('${status.name} says "$label", ${b.name}', (tester) async {
          await pumpK(
            tester,
            card(status: status, statusLabel: label),
            brightness: b,
          );
          expect(find.text(label), findsOneWidget);
          expect(find.text('₹22,450'), findsOneWidget);
          expect(find.text('OK per day'), findsOneWidget);
          expect(find.text('+₹1,49,000'), findsOneWidget);
          expect(
            find.bySemanticsLabel('Left to spend in December, ₹22,450'),
            findsOneWidget,
          );
        });
      }
    }

    testWidgets('no budget: no status row', (tester) async {
      await pumpK(tester, card());
      expect(find.text('On track'), findsNothing);
    });
  });

  group('KBudgetRow', () {
    Future<void> row(WidgetTester t, int spent, int budget) => pumpK(
      t,
      KBudgetRow(
        icon: KIcons.cake,
        name: 'Eating Out & Fun',
        spent: r(spent),
        budget: r(budget),
      ),
    );

    testWidgets('under 85%: bar, no status line', (tester) async {
      await row(tester, 3200, 6000);
      expect(find.text('Almost there · ₹2,800 left'), findsNothing);
      expect(find.textContaining('Over by'), findsNothing);
      expect(find.textContaining('₹3,200', findRichText: true), findsOneWidget);
    });

    testWidgets('85 to 100%: Almost there with what is left', (tester) async {
      await row(tester, 4450, 5000);
      expect(find.text('Almost there · ₹550 left'), findsOneWidget);
    });

    testWidgets('over: Over by the overage', (tester) async {
      await row(tester, 5900, 3000);
      expect(find.text('Over by ₹2,900'), findsOneWidget);
    });

    testWidgets('spent exactly the budget: Paid for the month', (tester) async {
      await row(tester, 10000, 10000);
      expect(find.text('Paid for the month'), findsOneWidget);
    });

    testWidgets('no budget: spent only, no bar', (tester) async {
      await row(tester, 500, 0);
      expect(find.byType(KProgressBar), findsNothing);
    });

    test('boundaries: 84.99% on track, 85% almost, 100% almost, over', () {
      expect(
        KBudgetRow.statusOf(const Paise(8499), const Paise(10000)),
        KStatus.onTrack,
      );
      expect(
        KBudgetRow.statusOf(const Paise(8500), const Paise(10000)),
        KStatus.almost,
      );
      expect(
        KBudgetRow.statusOf(const Paise(10000), const Paise(10000)),
        KStatus.almost,
      );
      expect(
        KBudgetRow.statusOf(const Paise(10001), const Paise(10000)),
        KStatus.over,
      );
      expect(KBudgetRow.statusOf(const Paise(500), Paise.zero), isNull);
    });
  });

  group('KFormList and KFormRow', () {
    testWidgets('header is uppercase, footer follows, rows are tappable', (
      tester,
    ) async {
      var taps = 0;
      await pumpK(
        tester,
        KFormList(
          header: 'Details',
          footer: 'Explains the section.',
          children: [
            KFormRow(
              label: 'Category',
              value: 'Eating out',
              chevron: true,
              onTap: () => taps++,
            ),
            const KFormRow(label: 'Delete', destructive: true),
          ],
        ),
      );
      expect(find.text('DETAILS'), findsOneWidget);
      expect(find.text('Explains the section.'), findsOneWidget);
      expect(find.bySemanticsLabel('Category, Eating out'), findsOneWidget);
      await tester.tap(find.text('Category'));
      expect(taps, 1);
      expect(tester.getSize(find.text('Category')).height, lessThan(KSize.row));
      expect(
        tester.getSize(find.byType(KFormRow).first).height,
        greaterThanOrEqualTo(KSize.row),
      );
    });

    testWidgets('a disabled row ignores taps and says it is unavailable', (
      tester,
    ) async {
      var taps = 0;
      await pumpK(
        tester,
        KFormList(
          children: [
            KFormRow(
              label: 'Recurring',
              value: 'Soon',
              enabled: false,
              leading: const SizedBox.square(dimension: 8),
              onTap: () => taps++,
            ),
          ],
        ),
      );
      await tester.tap(find.text('Recurring'));
      expect(taps, 0);
      expect(find.bySemanticsLabel('Recurring, Soon'), findsOneWidget);
      expect(
        flagsOf(tester, find.bySemanticsLabel('Recurring, Soon')).isEnabled,
        Tristate.isFalse,
      );
    });
  });

  group('KEmptyState', () {
    testWidgets('title, line and one button', (tester) async {
      var taps = 0;
      await pumpK(
        tester,
        KEmptyState(
          icon: KIcons.magnifyingGlass,
          title: 'Nothing matches “gas”',
          message: 'Try a category name, an amount, or who paid.',
          actionLabel: 'Clear search',
          onAction: () => taps++,
        ),
      );
      expect(find.text('Nothing matches “gas”'), findsOneWidget);
      await tester.tap(find.text('Clear search'));
      expect(taps, 1);
    });

    testWidgets('no button without a label', (tester) async {
      await pumpK(
        tester,
        const KEmptyState(
          icon: KIcons.wallet,
          title: 'No spends yet this month',
          message: 'Tap + to add your first expense.',
        ),
      );
      expect(find.byType(CupertinoButton), findsNothing);
    });
  });

  group('KNavBar', () {
    testWidgets('large title with subtitle and actions', (tester) async {
      await pumpK(
        tester,
        const KNavBar(
          title: 'December',
          subtitle: '2026 · Sumit & Sweta',
          leading: Text('lead'),
          trailing: Text('trail'),
        ),
      );
      expect(find.text('December'), findsOneWidget);
      expect(find.text('2026 · Sumit & Sweta'), findsOneWidget);
      expect(find.text('lead'), findsOneWidget);
      expect(find.text('trail'), findsOneWidget);
    });

    testWidgets('inline title is centred between the actions', (tester) async {
      await pumpK(
        tester,
        const KNavBar(
          large: false,
          title: 'Edit expense',
          leading: Text('Cancel'),
          trailing: Text('Save'),
        ),
      );
      final title = tester.getCenter(find.text('Edit expense')).dx;
      final screen = tester.getSize(find.byType(KNavBar)).width / 2;
      expect((title - screen).abs(), lessThan(1));
    });
  });

  group('KStepDots', () {
    testWidgets('reads "Step 2 of 4"', (tester) async {
      await pumpK(tester, const KStepDots(current: 2, count: 4));
      expect(find.bySemanticsLabel('Step 2 of 4'), findsOneWidget);
    });
  });
}
