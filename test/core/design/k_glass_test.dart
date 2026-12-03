import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/design/glass_mode.dart';
import 'package:kharcha/core/design/k_glass.dart';
import 'package:kharcha/core/design/tokens.g.dart';

Future<void> _pump(
  WidgetTester tester, {
  required bool reduceTransparency,
  bool tint = false,
  Brightness brightness = Brightness.light,
}) async {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    kA11yChannel,
    (call) async => reduceTransparency,
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      kA11yChannel,
      null,
    ),
  );
  await tester.pumpWidget(
    CupertinoTheme(
      data: CupertinoThemeData(brightness: brightness),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ReduceTransparencyScope(
          child: KGlass(
            tint: tint,
            child: const SizedBox(width: 100, height: 62),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('blurs when Reduce Transparency is off', (tester) async {
    await _pump(tester, reduceTransparency: false);
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('solid surface and no BackdropFilter when the flag is on', (
    tester,
  ) async {
    await _pump(tester, reduceTransparency: true);
    expect(find.byType(BackdropFilter), findsNothing);
    final box = tester.widget<DecoratedBox>(find.byType(DecoratedBox).first);
    final deco = box.decoration as BoxDecoration;
    expect(
      deco.color,
      CupertinoDynamicColor.resolve(
        KColors.surface,
        tester.element(find.byType(KGlass)),
      ),
    );
  });

  testWidgets('follows a native change notification', (tester) async {
    await _pump(tester, reduceTransparency: false);
    expect(find.byType(BackdropFilter), findsOneWidget);
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      kA11yChannel.name,
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('reduceTransparencyChanged', true),
      ),
      (_) {},
    );
    await tester.pump();
    expect(find.byType(BackdropFilter), findsNothing);
  });

  for (final brightness in Brightness.values) {
    for (final tint in [true, false]) {
      testWidgets('reduce transparency fill, tint=$tint, ${brightness.name}', (
        tester,
      ) async {
        await _pump(
          tester,
          reduceTransparency: true,
          tint: tint,
          brightness: brightness,
        );
        final deco =
            tester
                    .widget<DecoratedBox>(find.byType(DecoratedBox).first)
                    .decoration
                as BoxDecoration;
        final context = tester.element(find.byType(KGlass));
        expect(
          deco.color,
          CupertinoDynamicColor.resolve(
            tint ? KColors.accent : KColors.surface,
            context,
          ),
        );
      });
    }
  }
}
