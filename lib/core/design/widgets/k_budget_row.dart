import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_progress_bar.dart';
import 'package:kharcha/core/design/widgets/k_status.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/budgets/domain/budget_state.dart';

const double _glyph = 16;
// Text scale above which the name and the amounts go on separate lines.
const double _stackAbove = 1.3;

/// One category's spend against its monthly budget.
///
/// Under 85% the bar is `accent` with no status line; 85 to 100% is
/// `warning` with "Almost there · ₹X left"; over 100% is `negative` with
/// "Over by ₹X"; exactly 100% is a neutral bar with "Paid for the month".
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

  /// Status for [spent] against [budget] from [budgetStateOf]; null when
  /// there is no budget. Spending exactly the budget reads as `almost` here;
  /// the row itself shows `paid` for it.
  static KStatus? statusOf(Paise spent, Paise budget) =>
      switch (budgetStateOf(spent, budget)) {
        BudgetState.none => null,
        BudgetState.under => KStatus.onTrack,
        BudgetState.almost || BudgetState.paid => KStatus.almost,
        BudgetState.over => KStatus.over,
      };

  @override
  Widget build(BuildContext context) {
    final hasBudget = budget > Paise.zero;
    final status = budgetStateOf(spent, budget) == BudgetState.paid
        ? KStatus.paid
        : statusOf(spent, budget);
    final line = switch (status) {
      KStatus.paid => 'Paid for the month',
      KStatus.over => 'Over by ${formatInr(spent - budget)}',
      KStatus.almost => 'Almost there · ${formatInr(budget - spent)} left',
      _ => null,
    };
    final ink = KColors.ink.resolveFrom(context);
    final muted = KColors.ink2.resolveFrom(context);
    // Name and amounts side by side do not fit at large text: stack them.
    final large =
        MediaQuery.textScalerOf(context).scale(KText.body.fontSize!) >
        KText.body.fontSize! * _stackAbove;
    final title = Text(name, style: KText.body.copyWith(color: ink));
    final amounts = Text.rich(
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
    );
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
              if (large)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [title, amounts],
                  ),
                )
              else ...[
                Expanded(child: title),
                amounts,
              ],
            ],
          ),
          if (hasBudget)
            KProgressBar(
              value: budget.value == 0 ? 0 : spent.value / budget.value,
              status: status ?? KStatus.onTrack,
            ),
          if (line != null && status != null)
            Row(
              spacing: KSpace.s1,
              children: [
                KIcon(status.icon, size: _glyph, color: status.color),
                Flexible(
                  child: Text(
                    line,
                    style: KText.footnote.copyWith(
                      color: status.color.resolveFrom(context),
                    ),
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
