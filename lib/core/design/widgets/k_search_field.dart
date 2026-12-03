import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';

const double _height = 36;
const double _glyph = 16;

/// Search box: a magnifier and a text field on `surface-2`.
class KSearchField extends StatelessWidget {
  /// Creates the field. The text lives in [controller] when given.
  const new({
    required this.onChanged,
    super.key,
    this.controller,
    this.placeholder = 'Search',
    this.semanticLabel,
  });

  /// Called on every edit.
  final ValueChanged<String> onChanged;

  /// Owns the text, so the caller can read or clear it.
  final TextEditingController? controller;

  /// Hint text.
  final String placeholder;

  /// Spoken label of the field.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: KColors.surface2.resolveFrom(context),
        borderRadius: BorderRadius.circular(KRadius.sm),
      ),
      child: SizedBox(
        height: _height,
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: KSpace.s2),
              child: KIcon(
                KIcons.magnifyingGlass,
                size: _glyph,
                color: KColors.ink2,
              ),
            ),
            Expanded(
              child: Semantics(
                label: semanticLabel ?? placeholder,
                textField: true,
                child: CupertinoTextField(
                  controller: controller,
                  placeholder: placeholder,
                  decoration: null,
                  padding: EdgeInsets.zero,
                  style: KText.body.copyWith(
                    color: KColors.ink.resolveFrom(context),
                  ),
                  placeholderStyle: KText.body.copyWith(
                    color: KColors.ink3.resolveFrom(context),
                  ),
                  onChanged: onChanged,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
