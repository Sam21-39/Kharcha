import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';

void main() {
  testWidgets('renders every KIcons value', (tester) async {
    for (final icon in KIcons.values) {
      await tester.pumpWidget(
        Directionality(textDirection: TextDirection.ltr, child: KIcon(icon)),
      );
      await tester.pump();
      expect(find.byType(SvgPicture), findsOneWidget, reason: icon.file);
      expect(tester.takeException(), isNull, reason: icon.file);
    }
    expect(KIcons.values, hasLength(45));
  });

  test('byName falls back to ellipsis-horizontal-circle', () {
    expect(KIcons.byName('home'), KIcons.home);
    expect(KIcons.byName('nope'), KIcons.ellipsisHorizontalCircle);
  });
}
