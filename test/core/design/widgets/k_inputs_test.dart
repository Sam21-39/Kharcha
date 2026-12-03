import 'dart:ui' show Tristate;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_amount_keypad.dart';
import 'package:kharcha/core/design/widgets/k_amount_text.dart';
import 'package:kharcha/core/design/widgets/k_button.dart';
import 'package:kharcha/core/design/widgets/k_chip.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_search_field.dart';
import 'package:kharcha/core/design/widgets/k_segmented_control.dart';

import '../../../support/pump_k.dart';

void main() {
  group('KButton', () {
    for (final v in KButtonVariant.values) {
      for (final b in Brightness.values) {
        testWidgets('${v.name} renders and taps, ${b.name}', (tester) async {
          var taps = 0;
          await pumpK(
            tester,
            KButton(label: 'Save', variant: v, onPressed: () => taps++),
            brightness: b,
          );
          expect(find.text('Save'), findsOneWidget);
          expect(
            sizeOf(tester, find.byType(KButton)).height,
            greaterThanOrEqualTo(KSize.tap),
          );
          await tester.tap(find.text('Save'));
          expect(taps, 1);
        });
      }
    }

    testWidgets('disabled: says what is happening and ignores taps', (
      tester,
    ) async {
      const taps = 0;
      await pumpK(tester, const KButton(label: 'Saving…', onPressed: null));
      expect(find.text('Saving…'), findsOneWidget);
      await tester.tap(find.text('Saving…'), warnIfMissed: false);
      expect(taps, 0);
      expect(
        flagsOf(tester, find.byType(CupertinoButton)).isEnabled,
        isNot(Tristate.isTrue),
      );
    });

    testWidgets('accent button is 50 high', (tester) async {
      await pumpK(
        tester,
        KButton(
          label: 'Save · ₹1,450',
          variant: KButtonVariant.accent,
          icon: KIcons.check,
          onPressed: () {},
        ),
      );
      expect(sizeOf(tester, find.byType(CupertinoButton)).height, 50);
    });
  });

  group('KChip large text', () {
    testWidgets('grows past 36 instead of clipping', (tester) async {
      await pumpK(
        tester,
        KChip(label: 'Groceries', selected: false, onTap: () {}),
        textScale: 3,
      );
      expect(tester.takeException(), isNull);
      final box = find.descendant(
        of: find.byType(KChip),
        matching: find.byType(DecoratedBox),
      );
      expect(tester.getSize(box.first).height, greaterThan(36));
    });
  });

  group('KChip', () {
    testWidgets('selected is announced and has a 44 pt target', (tester) async {
      var taps = 0;
      await pumpK(
        tester,
        Row(
          children: [
            KChip(
              label: 'Groceries',
              icon: KIcons.shoppingCart,
              selected: true,
              onTap: () => taps++,
            ),
            KChip(label: 'Bills', selected: false, onTap: () {}),
          ],
        ),
      );
      final on = tester.getSemantics(find.text('Groceries'));
      expect(on.label, 'Groceries');
      expect(
        flagsOf(tester, find.text('Groceries')).isSelected,
        Tristate.isTrue,
      );
      final off = tester.getSemantics(find.text('Bills'));
      expect(flagsOf(tester, find.text('Bills')).isSelected, Tristate.isFalse);
      expect(off.label, 'Bills');
      expect(
        tester.getSize(find.byType(KChip).first).height,
        greaterThanOrEqualTo(KSize.tap),
      );
      await tester.tap(find.text('Groceries'));
      expect(taps, 1);
    });
  });

  group('KSegmentedControl', () {
    testWidgets('shows both segments and reports a tap', (tester) async {
      String? picked;
      await pumpK(
        tester,
        KSegmentedControl<String>(
          segments: const {'e': 'Expense', 'i': 'Income'},
          value: 'e',
          onChanged: (v) => picked = v,
        ),
      );
      expect(find.text('Expense'), findsOneWidget);
      await tester.tap(find.text('Income'));
      await tester.pumpAndSettle();
      expect(picked, 'i');
    });
  });

  group('KAmountKeypad and KAmountText', () {
    testWidgets('every key reports itself; delete is labelled', (tester) async {
      final digits = <String>[];
      var deletes = 0;
      await pumpK(
        tester,
        KAmountKeypad(onDigit: digits.add, onDelete: () => deletes++),
      );
      for (final k in [
        '1',
        '2',
        '3',
        '4',
        '5',
        '6',
        '7',
        '8',
        '9',
        '00',
        '0',
      ]) {
        await tester.tap(find.text(k));
      }
      expect(digits, ['1', '2', '3', '4', '5', '6', '7', '8', '9', '00', '0']);
      await tester.tap(find.bySemanticsLabel('Delete digit'));
      expect(deletes, 1);
      for (final k in ['1', '00']) {
        expect(
          tester
              .getSize(
                find
                    .ancestor(
                      of: find.text(k),
                      matching: find.byType(CupertinoButton),
                    )
                    .first,
              )
              .height,
          greaterThanOrEqualTo(KSize.key),
        );
      }
    });

    testWidgets('keypad holds its layout at the largest text size', (
      tester,
    ) async {
      await pumpK(
        tester,
        KAmountKeypad(onDigit: (_) {}, onDelete: () {}),
        textScale: 3,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('amount reads aloud as rupees and shrinks to fit', (
      tester,
    ) async {
      await pumpK(
        tester,
        const SizedBox(width: 120, child: KAmountText(text: '12,34,56,789')),
      );
      expect(find.bySemanticsLabel('Amount ₹12,34,56,789'), findsOneWidget);
      // Typing changes the label: VoiceOver must say the new amount.
      expect(
        flagsOf(
          tester,
          find.bySemanticsLabel('Amount ₹12,34,56,789'),
        ).isLiveRegion,
        isTrue,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('KGlassPill', () {
    testWidgets('label is the button; null onPressed disables it', (
      tester,
    ) async {
      var taps = 0;
      await pumpK(
        tester,
        Column(
          children: [
            KGlassPill(label: 'Cancel', onPressed: () => taps++),
            const KGlassPill(label: 'Save', tinted: true, onPressed: null),
          ],
        ),
      );
      await tester.tap(find.text('Cancel'));
      await tester.tap(find.text('Save'));
      expect(taps, 1);
      final save = tester.getSemantics(find.text('Save'));
      expect(save.label, 'Save');
      expect(flagsOf(tester, find.text('Save')).isEnabled, Tristate.isFalse);
      expect(tester.getSize(find.byType(KGlassPill).first).height, KSize.tap);
    });

    testWidgets('a tap gives no haptic; the add button owns that', (
      tester,
    ) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (c) async {
          calls.add(c);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpK(tester, KGlassPill(label: 'Cancel', onPressed: () {}));
      await tester.tap(find.text('Cancel'));
      expect(
        calls.where((c) => c.method.startsWith('HapticFeedback')),
        isEmpty,
      );
    });

    testWidgets('label is vertically centred in a Row', (tester) async {
      await pumpK(
        tester,
        Row(
          children: [KGlassPill(label: 'Cancel', onPressed: () {})],
        ),
      );
      expect(
        tester.getCenter(find.text('Cancel')).dy,
        closeTo(tester.getCenter(find.byType(KGlassPill)).dy, 0.5),
      );
    });

    testWidgets('grows with large text instead of clipping it', (tester) async {
      await pumpK(
        tester,
        KGlassPill(label: 'Cancel', onPressed: () {}),
        textScale: 3,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(KGlassPill).first).height,
        greaterThan(KSize.tap),
      );
    });
  });

  group('KSearchField', () {
    testWidgets('has a spoken label and reports typing', (tester) async {
      final seen = <String>[];
      await pumpK(
        tester,
        KSearchField(semanticLabel: 'Search entries', onChanged: seen.add),
      );
      expect(find.bySemanticsLabel('Search entries'), findsOneWidget);
      await tester.enterText(find.byType(CupertinoTextField), 'gas');
      expect(seen, ['gas']);
    });
  });
}
