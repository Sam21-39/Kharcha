import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// Top bar: a [large] title on top-level tabs (with an optional [subtitle]) or
/// an inline centred title on pushed screens and sheets. Actions go in
/// [leading] and [trailing], usually `KGlassButton`s.
///
/// ponytail: static; the large title does not collapse on scroll. Pass
/// [scrolled] to fade the `scroll-edge` backing in once content passes under
/// it. Add a collapsing sliver version when a screen needs it.
class KNavBar extends StatelessWidget {
  /// Creates the bar.
  const new({
    super.key,
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.large = true,
    this.scrolled = false,
  });

  /// Title text.
  final String? title;

  /// Line under a large title.
  final String? subtitle;

  /// Widget at the left of the action row.
  final Widget? leading;

  /// Widget at the right of the action row.
  final Widget? trailing;

  /// Large title below the actions (tabs) instead of inline (sheets, pushed).
  final bool large;

  /// Whether content scrolls under the bar.
  final bool scrolled;

  Widget _fit(Widget? side, Alignment alignment) => side == null
      ? const SizedBox.shrink()
      : FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: side);

  @override
  Widget build(BuildContext context) {
    final ink = KColors.ink.resolveFrom(context);
    final top = MediaQuery.paddingOf(context).top;
    final inline = !large && title != null;
    return ColoredBox(
      color: (scrolled ? KColors.scrollEdge : KColors.bg).resolveFrom(context),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          KSpace.s4,
          // The boards start the action row at the status bar; a sheet has no
          // top inset, so it keeps a little air.
          top < KSpace.s2 ? KSpace.s2 : top,
          KSpace.s4,
          KSpace.s2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: KSize.tap,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (inline)
                    Semantics(
                      header: true,
                      child: Text(
                        title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KText.headline.copyWith(color: ink),
                      ),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // At large text the two sides shrink to fit instead of
                      // overflowing; the full label stays in Semantics.
                      Flexible(child: _fit(leading, Alignment.centerLeft)),
                      Flexible(child: _fit(trailing, Alignment.centerRight)),
                    ],
                  ),
                ],
              ),
            ),
            if (large && title != null) ...[
              const SizedBox(height: KSpace.s1),
              Semantics(
                header: true,
                child: Text(
                  title!,
                  style: KText.largeTitle.copyWith(color: ink),
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: KText.subhead.copyWith(
                    color: KColors.ink2.resolveFrom(context),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
