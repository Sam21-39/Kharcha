import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/budgets/domain/use_cases/parse_budget.dart';
import 'package:kharcha/features/import_export/domain/use_cases/export_csv.dart';

/// One budget row: category glyph, [label], and a ₹ field. The field shows
/// grouped digits ("10,000") until focused, then the raw digits to edit. Text
/// that does not read as an amount is left as typed, drawn in `negative` and
/// marked "Not an amount".
class BudgetField extends StatefulWidget {
  /// Creates a row whose field starts as [text].
  const new({
    required this.icon,
    required this.label,
    required this.text,
    required this.invalid,
    required this.onChanged,
    super.key,
  });

  /// Category glyph.
  final KIcons icon;

  /// Category name.
  final String label;

  /// Initial text of the field.
  final String text;

  /// Draws the amount in `negative`.
  final bool invalid;

  /// Called with the text after each edit.
  final ValueChanged<String> onChanged;

  @override
  State<BudgetField> createState() => _BudgetFieldState();
}

class _BudgetFieldState extends State<BudgetField> {
  late final _controller = TextEditingController(text: widget.text);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _show();
    _focus.addListener(_show);
  }

  // Unfocused: grouped ("10,000", paise kept if present). Focused: the raw
  // digits to edit. Text that does not read as an amount is left as typed.
  void _show() {
    final p = parseBudget(_controller.text);
    if (p == null || p == Paise.zero) return;
    _controller.text = _focus.hasFocus
        ? csvAmount(p)
        : formatInr(p).substring(1);
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final muted = KColors.ink2.resolveFrom(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: KSize.row),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: KSpace.s4,
          vertical: KSpace.s2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: KSpace.s3,
              children: [
                ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: KColors.surface2.resolveFrom(context),
                    ),
                    child: SizedBox.square(
                      dimension: KSize.badge + KSpace.s1,
                      child: Center(child: KIcon(widget.icon, size: KSpace.s4)),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    widget.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: KText.body.copyWith(
                      color: KColors.ink.resolveFrom(context),
                    ),
                  ),
                ),
                Text('₹', style: KText.body.copyWith(color: muted)),
                SizedBox(
                  width: KSize.key + KSpace.s6,
                  child: Semantics(
                    label: '${widget.label} monthly budget in rupees',
                    value: widget.invalid ? 'not an amount' : null,
                    child: CupertinoTextField(
                      controller: _controller,
                      focusNode: _focus,
                      placeholder: '0',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textAlign: TextAlign.right,
                      decoration: null,
                      padding: EdgeInsets.zero,
                      style: KText.body.copyWith(
                        color: (widget.invalid ? KColors.negative : KColors.ink)
                            .resolveFrom(context),
                      ),
                      placeholderStyle: KText.body.copyWith(
                        color: KColors.ink3.resolveFrom(context),
                      ),
                      onChanged: widget.onChanged,
                    ),
                  ),
                ),
              ],
            ),
            // Words as well as colour: the field is not an amount.
            if (widget.invalid)
              Padding(
                padding: const EdgeInsets.only(top: KSpace.s1),
                child: ExcludeSemantics(
                  child: Text(
                    'Not an amount',
                    textAlign: TextAlign.right,
                    style: KText.footnote.copyWith(
                      color: KColors.negative.resolveFrom(context),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
