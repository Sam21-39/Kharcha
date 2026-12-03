import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/design/glass_mode.dart';
import 'package:kharcha/core/design/k_glass.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_glass_button.dart';
import 'package:kharcha/core/design/widgets/k_tab_scaffold.dart';

Widget _app({required Brightness brightness, int index = 0}) => CupertinoApp(
  theme: CupertinoThemeData(brightness: brightness),
  home: KTabScaffold(
    currentIndex: index,
    onTabSelected: (_) {},
    onAdd: () {},
    body: const SizedBox.expand(),
  ),
);

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('dock and add button sizes, ${brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(_app(brightness: brightness));
      await tester.pumpAndSettle();

      final dock = tester.getSize(find.byType(KGlass).first);
      expect(dock.height, KSize.tabbar);
      final add = tester.getSize(find.byType(KGlassButton));
      expect(add, const Size.square(KSize.add));
      // Dock is inset from the screen edges, add button sits to its right.
      expect(tester.getTopLeft(find.byType(KGlass).first).dx, KSpace.s4);
      expect(tester.getTopRight(find.byType(KGlassButton)).dx, 800 - KSpace.s4);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('selected tab is exposed to accessibility', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(brightness: Brightness.light, index: 1));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Activity')),
      matchesSemantics(
        label: 'Activity',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    expect(find.bySemanticsLabel('Add expense'), findsOneWidget);
    handle.dispose();
  });

  for (final brightness in Brightness.values) {
    testWidgets('selected tab uses accentSoft, ${brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(_app(brightness: brightness, index: 2));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(KTabScaffold));
      final soft = CupertinoDynamicColor.resolve(KColors.accentSoft, context);
      Color? fill(String label) {
        final box = tester.widget<DecoratedBox>(
          find
              .ancestor(
                of: find.text(label),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        return (box.decoration as BoxDecoration).color;
      }

      expect(fill('Insights'), soft);
      expect(fill('Home'), isNull);
    });

    for (final reduce in [false, true]) {
      testWidgets(
        'add button fill is the tint, ${brightness.name}, reduce=$reduce',
        (tester) async {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            kA11yChannel,
            (call) async => reduce,
          );
          addTearDown(
            () => tester.binding.defaultBinaryMessenger
                .setMockMethodCallHandler(kA11yChannel, null),
          );
          await tester.pumpWidget(
            CupertinoApp(
              theme: CupertinoThemeData(brightness: brightness),
              builder: (_, child) => ReduceTransparencyScope(child: child!),
              home: KTabScaffold(
                currentIndex: 0,
                onTabSelected: (_) {},
                onAdd: () {},
                body: const SizedBox.expand(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final context = tester.element(find.byType(KGlassButton));
          final glass = find.descendant(
            of: find.byType(KGlassButton),
            matching: find.byType(DecoratedBox),
          );
          final colors = [
            for (final b in tester.widgetList<DecoratedBox>(glass))
              (b.decoration as BoxDecoration).color,
          ];
          final want = CupertinoDynamicColor.resolve(
            reduce ? KColors.accent : KColors.glassTint,
            context,
          );
          expect(colors, contains(want));
        },
      );
    }
  }

  testWidgets('tab semantics carry position', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(brightness: Brightness.light, index: 1));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Activity')).hint,
      'Tab 2 of 4',
    );
    handle.dispose();
  });
}
