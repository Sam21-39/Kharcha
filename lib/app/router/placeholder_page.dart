import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// Empty tab until its feature lands. A long list so scroll position, and
/// whether it survives a tab switch, is visible.
class PlaceholderPage extends StatelessWidget {
  /// Creates the placeholder.
  const new({required this.title, super.key});

  /// Tab name.
  final String title;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return CupertinoPageScaffold(
      backgroundColor: CupertinoDynamicColor.resolve(KColors.bg, context),
      child: ListView.builder(
        padding: padding.copyWith(top: padding.top + KSpace.s4),
        itemCount: 500,
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KSpace.s4,
            vertical: KSpace.s3,
          ),
          child: Text(
            i == 0 ? title : '$title row $i',
            style: (i == 0 ? KText.largeTitle : KText.body).copyWith(
              color: CupertinoDynamicColor.resolve(KColors.ink, context),
            ),
          ),
        ),
      ),
    );
  }
}
