import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_progress_bar.dart';
import 'package:kharcha/core/design/widgets/k_status.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/money/paise.dart';

const double _glyph = 16;

/// One category's spend against its monthly budget.
///
/// Under 85% the bar is `accent` with no status line; 85 to 100% is
/// `warning` with "Almost there · ₹X left"; over 100% is `negative` with
/// "Over by ₹X".
class KBudgetRow extends StatelessWidget {
  /// Creates a row.
  const new({
    required this.icon,
    required this.name,
    required this.spent,
    required this.budget,
    super.key,
    this.onTap,
  });

  /// Category glyph.
  final KIcons icon;

  /// Full category name.
  final String name;

  /// Spent this month.
  final Paise spent;

  /// Monthly budget; zero draws no bar.
  final Paise budget;

  /// Opens the category's entries.
  final VoidCallback? onTap;

  /// State for [spent] against [budget]; null when there is nothing to show
  /// (no budget) or the budget is used exactly ("Paid for the month").
  static KStatus? statusOf(Paise spent, Paise budget) {
    if (budget <= Paise.zero) return null;
    if (spent > budget) return KStatus.over;
    // Integer form of spent >= 85% of budget.
    if (spent.value * 100 >= budget.value * 85) return KStatus.almost;
    return KStatus.onTrack;
  }

  @override
  Widget build(BuildContext context) {
    final hasBudget = budget > Paise.zero;
    final paid = hasBudget && spent == budget;
    final status = paid ? null : statusOf(spent, budget);
    final line = paid
        ? 'Paid for the month'
        : switch (status) {
            KStatus.over => 'Over by ${formatInr(spent - budget)}',
            KStatus.almost =>
              'Almost there · ${formatInr(budget - spent)} left',
            _ => null,
          };
    final lineColor = paid ? KStatus.onTrack : status;
    final ink = KColors.ink.resolveFrom(context);
    final muted = KColors.ink2.resolveFrom(context);
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KSpace.s4,
        vertical: KSpace.s3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KSpace.s2,
        children: [
          Row(
            spacing: KSpace.s3,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: KColors.surface2.resolveFrom(context),
                ),
                child: SizedBox.square(
                  dimension: KSize.badge,
                  child: Center(child: KIcon(icon, size: _glyph)),
                ),
              ),
              Expanded(
                child: Text(name, style: KText.body.copyWith(color: ink)),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: formatInr(spent),
                      style: KText.amountMd.copyWith(
                        fontSize: KText.subhead.fontSize,
                        color: ink,
                      ),
                    ),
                    if (hasBudget) TextSpan(text: ' / ${formatInr(budget)}'),
                  ],
                ),
                style: KText.subhead.copyWith(
                  color: muted,
                  fontFeatures: KText.amountMd.fontFeatures,
                ),
              ),
            ],
          ),
          if (hasBudget)
            KProgressBar(
              value: budget.value == 0 ? 0 : spent.value / budget.value,
              status: status ?? KStatus.onTrack,
            ),
          if (line != null && lineColor != null)
            Row(
              spacing: KSpace.s1,
              children: [
                KIcon(lineColor.icon, size: _glyph, color: lineColor.color),
                Text(
                  line,
                  style: KText.footnote.copyWith(
                    color: lineColor.color.resolveFrom(context),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label:
          '$name, ${formatInr(spent)}'
          '${hasBudget ? ' of ${formatInr(budget)}' : ''}'
          '${line == null ? '' : ', $line'}',
      excludeSemantics: true,
      onTap: onTap,
      child: onTap == null
          ? content
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: content,
            ),
    );
  }
}
