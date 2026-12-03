import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/app.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('bare Text resolves to ink, ${brightness.name}', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final router = GoRouter(
        routes: [GoRoute(path: '/', builder: (_, _) => const Text('bare'))],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(App(router: router, toasts: ToastCubit()));
      await tester.pumpAndSettle();
      final style = DefaultTextStyle.of(tester.element(find.text('bare')))
          .style;
      final context = tester.element(find.text('bare'));
      expect(
        CupertinoDynamicColor.resolve(style.color!, context),
        CupertinoDynamicColor.resolve(KColors.ink, context),
      );
    });
  }
}
