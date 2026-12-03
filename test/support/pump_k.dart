import 'dart:ui' show SemanticsFlags;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// Pumps [child] on the app background in [brightness].
Future<void> pumpK(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  double textScale = 1,
}) async {
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  await tester.pumpWidget(
    CupertinoApp(
      debugShowCheckedModeBanner: false,
      theme: CupertinoThemeData(
        primaryColor: KColors.accent,
        scaffoldBackgroundColor: KColors.bg,
        textTheme: CupertinoTextThemeData(
          textStyle: KText.body.copyWith(color: KColors.ink),
        ),
      ),
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: c!,
      ),
      home: CupertinoPageScaffold(child: SafeArea(child: child)),
    ),
  );
  await tester.pump();
}

/// Size of the first widget matching [finder].
Size sizeOf(WidgetTester tester, Finder finder) => tester.getSize(finder.first);

/// Semantics flags of the first node matching [finder].
SemanticsFlags flagsOf(WidgetTester tester, Finder finder) =>
    tester.getSemantics(finder.first).getSemanticsData().flagsCollection;
