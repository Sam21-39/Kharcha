import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_action_sheet.dart';
import 'package:kharcha/core/design/widgets/k_empty_state.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_glass_button.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/presentation/widgets/entry_row.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';
import 'package:kharcha/features/recurring/presentation/cubit/recurring_cubit.dart';
import 'package:kharcha/features/recurring/presentation/cubit/recurring_state.dart';

const double _circle = 28;
const double _glyph = 16;
const double _dividerInset = 56;
// Beyond this text scale a row stacks its amount under the name.
const double _stackScale = 1.3;

enum _Action { edit, skip, pause, delete }

/// `/settings/recurring`: the rules that add an entry every month.
class RecurringPage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RecurringCubit>()..start(),
      child: const _RecurringView(),
    );
  }
}

class _RecurringView extends StatelessWidget {
  const new();

  void _add(BuildContext context) =>
      unawaited(context.push<void>(Routes.addRecurring));

  Future<void> _actions(BuildContext context, RecurringRule rule) async {
    final cubit = context.read<RecurringCubit>();
    final skip = cubit.skipTarget(rule);
    final choice = await showKActionSheet<_Action>(
      context,
      title: cubit.state.titleOf(rule),
      actions: [
        const KActionSheetAction(label: 'Edit', value: _Action.edit),
        if (skip != null)
          KActionSheetAction(
            label: skip.isCurrent(cubit.state.today!)
                ? 'Skip this month'
                : 'Skip ${DateFormat.MMMM().format(skip.firstDay)}',
            value: _Action.skip,
          ),
        KActionSheetAction(
          label: rule.paused ? 'Resume' : 'Pause',
          value: _Action.pause,
        ),
        const KActionSheetAction(
          label: 'Delete',
          value: _Action.delete,
          destructive: true,
        ),
      ],
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case _Action.edit:
        unawaited(context.push<void>(Routes.recurringEdit(rule.id)));
      case _Action.skip:
        unawaited(cubit.skipNext(rule));
      case _Action.pause:
        unawaited(cubit.togglePause(rule));
      case _Action.delete:
        unawaited(cubit.delete(rule));
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: KColors.bg.resolveFrom(context),
      child: BlocBuilder<RecurringCubit, RecurringState>(
        builder: (context, s) {
          if (!s.loaded) return const SizedBox.shrink();
          final next = s.next;
          return ListView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + KSpace.s6,
            ),
            children: [
              KNavBar(
                title: 'Recurring',
                subtitle: 'Added for you each month',
                leading: KGlassPill(
                  icon: KIcons.chevronLeft,
                  label: 'Settings',
                  onPressed: () => context.pop(),
                ),
                trailing: KGlassButton(
                  icon: KIcons.plus,
                  semanticLabel: 'Add recurring entry',
                  onPressed: () => _add(context),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
                child: s.rules.isEmpty
                    ? KEmptyState(
                        icon: KIcons.arrowPathRoundedSquare,
                        title: 'Nothing repeats yet',
                        message:
                            'Add rent, an EMI or a salary once and it is '
                            'added for you every month.',
                        actionLabel: 'Add recurring entry',
                        onAction: () => _add(context),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (next != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: KSpace.s2),
                              child: _NextCard(state: s, next: next),
                            ),
                          if (s.expenses.isNotEmpty)
                            _Section(
                              header: 'Expenses',
                              rules: s.expenses,
                              state: s,
                              footer: s.income.isEmpty ? _footer : null,
                              onTap: (r) => unawaited(_actions(context, r)),
                            ),
                          if (s.income.isNotEmpty)
                            _Section(
                              header: 'Income',
                              rules: s.income,
                              state: s,
                              footer: _footer,
                              onTap: (r) => unawaited(_actions(context, r)),
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

const _footer =
    'Each entry is added on its day. Edit or skip one month from its row.';

class _NextCard extends StatelessWidget {
  const new({required this.state, required this.next});

  final RecurringState state;
  final NextDue next;

  @override
  Widget build(BuildContext context) {
    final title = state.titleOf(next.rule);
    final amount = formatInr(next.rule.template.amount);
    final date = dayLabel(next.date, state.today!);
    final line = '$amount on $date · added automatically';
    return Semantics(
      container: true,
      label: 'Next: $title, $line',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: KColors.surface.resolveFrom(context),
          borderRadius: BorderRadius.circular(KRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(KSpace.s4),
          child: Row(
            spacing: KSpace.s3,
            children: [
              const KIcon(KIcons.calendar, color: KColors.accent),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Next: $title',
                      style: KText.headline.copyWith(
                        color: KColors.ink.resolveFrom(context),
                      ),
                    ),
                    Text(
                      line,
                      style: KText.subhead.copyWith(
                        color: KColors.ink2.resolveFrom(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const new({
    required this.header,
    required this.rules,
    required this.state,
    required this.onTap,
    this.footer,
  });

  final String header;
  final List<RecurringRule> rules;
  final RecurringState state;
  final String? footer;
  final ValueChanged<RecurringRule> onTap;

  @override
  Widget build(BuildContext context) {
    return KFormList(
      header: header,
      footer: footer,
      dividerInset: _dividerInset,
      children: [
        for (final r in rules)
          _RuleRow(rule: r, state: state, onTap: () => onTap(r)),
      ],
    );
  }
}

class _RuleRow extends StatelessWidget {
  const new({required this.rule, required this.state, required this.onTap});

  final RecurringRule rule;
  final RecurringState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = rule.template;
    final income = t.kind == Kind.income;
    final cat = state.categoryOf(rule);
    final icon = income
        ? KIcons.wallet
        : cat == null
        ? KIcons.ellipsisHorizontalCircle
        : KIcons.byName(cat.icon);
    final title = state.titleOf(rule);
    final when = 'Every month on the ${ordinal(rule.dayOfMonth)}';
    final detail = rule.paused ? 'Paused · $when' : when;
    final amount = income ? '+${formatInr(t.amount)}' : formatInr(t.amount);
    final ink = KColors.ink.resolveFrom(context);
    final muted = KColors.ink2.resolveFrom(context);
    // At large text the amount would leave the name a few pixels, so it
    // moves under the details.
    final stacked = MediaQuery.textScalerOf(context).scale(1) > _stackScale;
    final amountText = Text(
      amount,
      maxLines: 1,
      style: KText.amountMd.copyWith(
        color: income ? KColors.positive.resolveFrom(context) : ink,
      ),
    );
    return Semantics(
      button: true,
      label: '$title, ${state.names.name(t.payer)}, $detail, $amount',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: KSize.row),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KSpace.s4,
              vertical: KSpace.s2,
            ),
            child: Row(
              spacing: KSpace.s3,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: KColors.surface2.resolveFrom(context),
                  ),
                  child: SizedBox.square(
                    dimension: _circle,
                    child: Center(child: KIcon(icon, size: _glyph)),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KText.body.copyWith(color: ink),
                      ),
                      Wrap(
                        spacing: KSpace.s2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          payerBadge(t.payer, state.names),
                          Text(
                            detail,
                            style: KText.subhead.copyWith(color: muted),
                          ),
                        ],
                      ),
                      if (stacked) amountText,
                    ],
                  ),
                ),
                if (!stacked) amountText,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
