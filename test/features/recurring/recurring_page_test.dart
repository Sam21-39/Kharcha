import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/widgets/k_glass_button.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';
import 'package:kharcha/features/recurring/domain/use_cases/generate_recurring.dart';

import '../../support/pump_app.dart';
import '../../support/test_env.dart';

// Today is Thursday 3 Dec 2026.
void main() {
  setUp(() => setUpEnv(nameA: 'Sumit', nameB: 'Sweta'));
  tearDown(tearDownEnv);

  RecurringRule rule(
    String id, {
    required String note,
    required int day,
    required int rupees,
    String? category,
    Payer payer = Payer.a,
    Kind kind = Kind.expense,
  }) => RecurringRule(
    id: id,
    householdId: 'h',
    template: RecurringTemplate(
      kind: kind,
      amount: Paise.fromRupees(rupees),
      payer: payer,
      categoryId: category,
      incomeSource: kind == Kind.income ? 'Salary' : null,
      note: note,
    ),
    dayOfMonth: day,
    startsOn: DateTime.utc(2026, 12),
  );

  // The board's four expenses and one income.
  Future<void> seedBoard(WidgetTester t) => t.runAsync(() async {
    final loan = await seeded('Loan');
    final rent = await seeded('Rent');
    final bills = await seeded('Bills');
    final savings = await seeded('Savings');
    final repo = getIt<RecurringRepository>();
    await repo.upsert(
      rule(
        'loan',
        note: 'Home loan EMI',
        day: 1,
        rupees: 45000,
        category: loan.id,
      ),
    );
    await repo.upsert(
      rule(
        'rent',
        note: 'Rent',
        day: 1,
        rupees: 10000,
        category: rent.id,
        payer: Payer.j,
      ),
    );
    await repo.upsert(
      rule('sip', note: 'SIP', day: 1, rupees: 8000, category: savings.id),
    );
    await repo.upsert(
      rule(
        'bill',
        note: 'Mobile + broadband',
        day: 10,
        rupees: 1199,
        category: bills.id,
        payer: Payer.b,
      ),
    );
    await repo.upsert(
      rule('pay', note: 'Salary', day: 1, rupees: 92000, kind: Kind.income),
    );
  });

  testWidgets('board 14: Next card, Expenses and Income, footer', (t) async {
    final h = t.ensureSemantics();
    await seedBoard(t);
    await pumpApp(t, Routes.settingsRecurring);
    expect(find.text('Recurring'), findsWidgets);
    expect(find.text('Added for you each month'), findsOneWidget);
    expect(find.text('Next: Mobile + broadband'), findsOneWidget);
    expect(find.text('₹1,199 on 10 Dec · added automatically'), findsOneWidget);
    expect(find.text('EXPENSES'), findsOneWidget);
    expect(find.text('INCOME'), findsOneWidget);
    for (final s in [
      'Home loan EMI',
      'Rent',
      'SIP',
      'Mobile + broadband',
      'Salary',
    ]) {
      expect(find.text(s), findsWidgets);
    }
    expect(find.text('Every month on the 1st'), findsNWidgets(4));
    expect(find.text('Every month on the 10th'), findsOneWidget);
    expect(find.text('₹45,000'), findsOneWidget);
    expect(find.text('+₹92,000'), findsOneWidget);
    expect(
      find.text(
        'Each entry is added on its day. Edit or skip one month from its row.',
      ),
      findsOneWidget,
    );
    // Rows read whole; the add button is labelled.
    expect(
      find.bySemanticsLabel(
        'Mobile + broadband, Sweta, Every month on the 10th, ₹1,199',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Add recurring entry'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'Next: Mobile + broadband, ₹1,199 on 10 Dec · added automatically',
      ),
      findsOneWidget,
    );
    h.dispose();
  });

  testWidgets('empty: a message and an Add button', (t) async {
    final router = await pumpApp(t, Routes.settingsRecurring);
    expect(find.text('Nothing repeats yet'), findsOneWidget);
    expect(find.textContaining('Next:'), findsNothing);
    await t.tap(find.text('Add recurring entry'));
    await settle(t);
    expect(pathOf(router), Routes.add);
  });

  testWidgets('the + button opens Add with Repeat already on', (t) async {
    await seedBoard(t);
    await pumpApp(t, Routes.settingsRecurring);
    await t.tap(
      find.byWidgetPredicate(
        (w) => w is KGlassButton && w.semanticLabel == 'Add recurring entry',
      ),
    );
    await settle(t);
    await t.tap(find.textContaining('Today'));
    await settle(t);
    expect(
      t.widget<CupertinoSwitch>(find.byType(CupertinoSwitch)).value,
      isTrue,
    );
  });

  Future<void> openActions(WidgetTester t, String title) async {
    await t.tap(find.text(title).first);
    await settle(t);
  }

  testWidgets('row action sheet: Edit, Skip this month, Pause, Delete', (
    t,
  ) async {
    await seedBoard(t);
    await pumpApp(t, Routes.settingsRecurring);
    await openActions(t, 'Mobile + broadband');
    for (final a in ['Edit', 'Skip this month', 'Pause', 'Delete', 'Cancel']) {
      expect(find.text(a), findsOneWidget, reason: a);
    }
  });

  testWidgets('Skip this month: toast, then Next moves on', (t) async {
    await seedBoard(t);
    await pumpApp(t, Routes.settingsRecurring);
    await openActions(t, 'Mobile + broadband');
    await t.tap(find.text('Skip this month'));
    await settle(t);
    expect(
      find.text('Skipping December for Mobile + broadband'),
      findsOneWidget,
    );
    expect(find.text('₹1,199 on 10 Dec · added automatically'), findsNothing);
    expect(find.textContaining('Next: '), findsOneWidget);
  });

  testWidgets('Pause shows Paused; Resume brings the action back', (t) async {
    await seedBoard(t);
    await pumpApp(t, Routes.settingsRecurring);
    await openActions(t, 'SIP');
    await t.tap(find.text('Pause'));
    await settle(t);
    expect(find.text('Paused · Every month on the 1st'), findsOneWidget);
    await openActions(t, 'SIP');
    expect(find.text('Resume'), findsOneWidget);
    expect(
      find.text('Skip this month'),
      findsNothing,
      reason: 'nothing to skip',
    );
    await t.tap(find.text('Resume'));
    await settle(t);
    expect(find.textContaining('Paused'), findsNothing);
  });

  testWidgets('Delete removes the row and keeps its entries; Undo returns it', (
    t,
  ) async {
    await seedBoard(t);
    await t.runAsync(() => getIt<GenerateRecurring>()());
    final before = (await t.runAsync(() => entriesRepo.watchAll().first))!
        .length;
    await pumpApp(t, Routes.settingsRecurring);
    await openActions(t, 'SIP');
    await t.tap(find.text('Delete'));
    await settle(t);
    expect(find.text('SIP'), findsNothing);
    expect(find.text('Deleted SIP'), findsOneWidget);
    expect(
      (await t.runAsync(() => entriesRepo.watchAll().first))!.length,
      before,
    );
    await t.tap(find.text('Undo'));
    await settle(t);
    expect(find.text('SIP'), findsOneWidget);
  });

  testWidgets('Edit changes future entries only', (t) async {
    await seedBoard(t);
    final router = await pumpApp(t, Routes.settingsRecurring);
    await openActions(t, 'Mobile + broadband');
    await t.tap(find.text('Edit'));
    await settle(t);
    expect(pathOf(router), Routes.recurringEdit('bill'));
    expect(find.text('Edit recurring'), findsOneWidget);
    expect(find.text('10th'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Later day'));
    await settle(t);
    expect(find.text('11th'), findsOneWidget);
    await t.enterText(find.byType(CupertinoTextField).first, '1299');
    await settle(t);
    await t.tap(find.text('Save'));
    await settle(t);
    expect(pathOf(router), Routes.settingsRecurring);
    expect(find.text('₹1,299'), findsOneWidget);
    expect(find.text('Every month on the 11th'), findsOneWidget);
  });

  testWidgets('Edit: Save waits for a change and a readable amount', (t) async {
    await seedBoard(t);
    await pumpApp(t, Routes.recurringEdit('bill'));
    Finder save() => find.bySemanticsLabel('Save');
    expect(t.getSemantics(save()).flagsCollection.isEnabled.name, 'isFalse');
    await t.enterText(find.byType(CupertinoTextField).first, 'abc');
    await settle(t);
    expect(t.getSemantics(save()).flagsCollection.isEnabled.name, 'isFalse');
  });

  testWidgets('a generated entry shows the repeat glyph and "Monthly"', (
    t,
  ) async {
    await seedBoard(t);
    await t.runAsync(() => getIt<GenerateRecurring>()());
    await pumpApp(t, Routes.activity);
    expect(find.text('Monthly'), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('monthly')), findsWidgets);
  });

  for (final width in [390.0, 375.0]) {
    testWidgets('2x text at $width wide: lays out, sheet and empty too', (
      t,
    ) async {
      await seedBoard(t);
      final router = await pumpApp(
        t,
        Routes.settingsRecurring,
        width: width,
        textScale: 2,
      );
      expect(t.takeException(), isNull);
      // The tall page puts the first row under the tab bar until it scrolls.
      await t.drag(find.byType(ListView).first, const Offset(0, -400));
      await settle(t);
      await openActions(t, 'Home loan EMI');
      expect(t.takeException(), isNull);
      await t.tap(find.text('Cancel'));
      await settle(t);
      router.go(Routes.recurringEdit('bill'));
      await settle(t);
      expect(t.takeException(), isNull);
    });
  }
}
