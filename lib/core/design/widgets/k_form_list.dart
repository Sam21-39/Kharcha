import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// Inset grouped card of rows with hairline dividers, an optional uppercase
/// [header] and a [footer] that explains the section.
class KFormList extends StatelessWidget {
  /// Creates a list around [children].
  const new({
    required this.children,
    super.key,
    this.header,
    this.footer,
    this.dividerInset = KSpace.s4,
  });

  /// The rows.
  final List<Widget> children;

  /// Section title, drawn uppercase in `ink-2`.
  final String? header;

  /// Sentence under the card.
  final String? footer;

  /// Left inset of the dividers (a row with a leading glyph uses more).
  final double dividerInset;

  @override
  Widget build(BuildContext context) {
    final muted = KText.footnote.copyWith(
      color: KColors.ink2.resolveFrom(context),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              KSpace.s4,
              KSpace.s4,
              KSpace.s4,
              KSpace.s2,
            ),
            child: Semantics(
              header: true,
              child: Text(header!.toUpperCase(), style: muted),
            ),
          ),
        ClipRRect(
          borderRadius: BorderRadius.circular(KRadius.md),
          child: ColoredBox(
            color: KColors.surface.resolveFrom(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: EdgeInsets.only(left: dividerInset),
                      child: SizedBox(
                        height: 0.5,
                        child: ColoredBox(
                          color: KColors.separator.resolveFrom(context),
                        ),
                      ),
                    ),
                  children[i],
                ],
              ],
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              KSpace.s4,
              KSpace.s2,
              KSpace.s4,
              0,
            ),
            child: Text(footer!, style: muted),
          ),
      ],
    );
  }
}
