import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/design/widgets/k_action_sheet.dart';
import 'package:kharcha/core/design/widgets/k_alert.dart';
import 'package:kharcha/core/design/widgets/k_toast_host.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';

import '../../../support/pump_k.dart';

void main() {
  testWidgets('KAlert returns true on confirm, false on cancel', (t) async {
    await pumpK(t, const SizedBox());
    final ctx = t.element(find.byType(SizedBox).first);
    bool? result;
    Future<void> open() async {
      result = null;
      unawaited(
        showKAlert(
          ctx,
          title: 'Delete this entry?',
          message: 'You can undo this right after.',
          confirmLabel: 'Delete',
          cancelLabel: 'Keep',
          destructive: true,
        ).then((v) => result = v),
      );
      await t.pumpAndSettle();
    }

    await open();
    expect(find.text('You can undo this right after.'), findsOneWidget);
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(result, isTrue);

    await open();
    await t.tap(find.text('Keep'));
    await t.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('KAlert without cancelLabel is a one-button notice', (t) async {
    await pumpK(t, const SizedBox());
    final ctx = t.element(find.byType(SizedBox).first);
    unawaited(
      showKAlert(
        ctx,
        title: 'T',
        message: 'M',
        confirmLabel: 'OK',
        cancelLabel: null,
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('OK'), findsOneWidget);
    expect(find.text('Cancel'), findsNothing);
  });

  testWidgets('KActionSheet returns the tapped value', (t) async {
    await pumpK(t, const SizedBox());
    final ctx = t.element(find.byType(SizedBox).first);
    String? picked;
    unawaited(
      showKActionSheet<String>(
        ctx,
        actions: const [
          KActionSheetAction(label: 'Add expense', value: 'e'),
          KActionSheetAction(label: 'Add income', value: 'i'),
        ],
      ).then((v) => picked = v),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Add income'));
    await t.pumpAndSettle();
    expect(picked, 'i');
  });

  testWidgets('KToastHost shows, runs Undo once, hides', (t) async {
    final toasts = ToastCubit();
    addTearDown(toasts.close);
    await pumpK(t, KToastHost(toasts: toasts, child: const SizedBox.expand()));
    var undone = 0;
    toasts.show(
      Toast(
        message: 'Entry deleted',
        actionLabel: 'Undo',
        onAction: () => undone++,
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Entry deleted'), findsOneWidget);
    await t.tap(find.text('Undo'));
    await t.tap(find.text('Undo'), warnIfMissed: false);
    await t.pumpAndSettle(const Duration(seconds: 1));
    expect(undone, 1);
    expect(find.text('Entry deleted'), findsNothing);
  });

  testWidgets('KToastHost keeps the toast up for screen reader users', (
    t,
  ) async {
    Future<ToastCubit> run({required bool a11y}) async {
      final toasts = ToastCubit();
      addTearDown(toasts.close);
      await t.pumpWidget(
        MediaQuery(
          data: MediaQueryData(accessibleNavigation: a11y),
          child: CupertinoApp(
            home: KToastHost(toasts: toasts, child: const SizedBox.expand()),
          ),
        ),
      );
      toasts.show(Toast(message: 'Saved ₹450'));
      await t.pump();
      await t.pump(const Duration(seconds: 10));
      return toasts;
    }

    final plain = await run(a11y: false);
    expect(plain.state, isNull);
    final held = await run(a11y: true);
    expect(held.state?.message, 'Saved ₹450');
    await t.pump(const Duration(seconds: 25));
    expect(held.state, isNull);
  });
}
