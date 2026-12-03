import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/bootstrap.dart';

void main() {
  testWidgets('a launch that fails shows a plain error screen, then rethrows', (
    t,
  ) async {
    await getIt.reset();
    // No secure storage plugin in a test: opening the database throws.
    Object? error;
    await t.runAsync(() async {
      try {
        await bootstrap(Env.dev);
      } on Object catch (e) {
        error = e;
      }
    });
    expect(error, isNotNull);
    await t.pump();
    expect(find.textContaining('couldn’t start'), findsOneWidget);
    await getIt.reset();
  });

  testWidgets('the recovery alert waits for the navigator to exist', (t) async {
    final key = GlobalKey<NavigatorState>();
    await t.pumpWidget(const SizedBox.shrink());
    showRecoveryAlertWhenReady(key);
    await t.pump();
    await t.pump();
    expect(find.text('Saved data could not be opened'), findsNothing);

    await t.pumpWidget(
      CupertinoApp(navigatorKey: key, home: const SizedBox.shrink()),
    );
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Saved data could not be opened'), findsOneWidget);
  });
}
