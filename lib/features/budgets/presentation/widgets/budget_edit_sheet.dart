import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_alert.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/features/budgets/presentation/cubit/budgets_cubit.dart';
import 'package:kharcha/features/budgets/presentation/cubit/budgets_state.dart';
import 'package:kharcha/features/budgets/presentation/widgets/budget_field.dart';

// Left inset of dividers: row padding, the glyph circle and its gap.
const double _divider = 60;

/// `/home/budgets/edit`: one ₹ field per category and the total above. A
/// field left empty or at 0 tracks the category without a budget. Done
/// writes every change in one transaction.
class BudgetEditSheet extends StatelessWidget {
  /// Creates the sheet.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<BudgetsCubit>();
        unawaited(cubit.loadForEdit());
        return cubit;
      },
      child: const _EditView(),
    );
  }
}

class _EditView extends StatelessWidget {
  const new();

  Future<void> _cancel(BuildContext context, BudgetsState s) async {
    final router = GoRouter.of(context);
    final leave =
        !s.dirty ||
        (await showKAlert(
              context,
              title: 'Discard changes?',
              message: 'Your edits to the budgets won’t be saved.',
              confirmLabel: 'Discard',
              cancelLabel: 'Keep editing',
              destructive: true,
            ) ??
            false);
    if (leave) router.pop();
  }

  Future<void> _done(BuildContext context) async {
    final router = GoRouter.of(context);
    if (await context.read<BudgetsCubit>().save()) router.pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BudgetsCubit, BudgetsState>(
      builder: (context, s) {
        if (!s.loaded) {
          return CupertinoPageScaffold(
            backgroundColor: KColors.bg.resolveFrom(context),
            child: const SizedBox.shrink(),
          );
        }
        final cubit = context.read<BudgetsCubit>();
        final total = s.spendTotal + s.savingsTotal;
        final muted = KText.footnote.copyWith(
          color: KColors.ink2.resolveFrom(context),
        );
        return PopScope(
          canPop: !s.dirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) unawaited(_cancel(context, s));
          },
          child: CupertinoPageScaffold(
            backgroundColor: KColors.bg.resolveFrom(context),
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom + KSpace.s8,
              ),
              children: [
                KNavBar(
                  large: false,
                  title: 'Edit budgets',
                  leading: KGlassPill(
                    label: 'Cancel',
                    onPressed: () => unawaited(_cancel(context, s)),
                  ),
                  trailing: KGlassPill(
                    label: 'Done',
                    tinted: true,
                    onPressed: s.allValid && !s.saving
                        ? () => unawaited(_done(context))
                        : null,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: KColors.surface.resolveFrom(context),
                          borderRadius: BorderRadius.circular(KRadius.md),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(KSpace.s4),
                          child: Semantics(
                            container: true,
                            liveRegion: true,
                            label:
                                'Monthly spending budget '
                                '${formatInr(s.spendTotal)}. '
                                'Plus ${formatInr(s.savingsTotal)} to savings. '
                                'Total ${formatInr(total)}.',
                            excludeSemantics: true,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: KSpace.s1,
                              children: [
                                // The amount drops below the label when
                                // they do not fit; the label never wraps.
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: KSpace.s3,
                                  runSpacing: KSpace.s1,
                                  children: [
                                    Text(
                                      'Monthly spending budget',
                                      style: KText.subhead.copyWith(
                                        color: KColors.ink2.resolveFrom(
                                          context,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      formatInr(s.spendTotal),
                                      style: KText.amountMd.copyWith(
                                        color: KColors.ink.resolveFrom(context),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Plus ${formatInr(s.savingsTotal)} to '
                                  'savings. Total '
                                  '${formatInr(total)}.',
                                  style: muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      KFormList(
                        header: 'Per category',
                        dividerInset: _divider,
                        footer: s.allValid
                            ? 'Leave a category at 0 to track it without a '
                                  'budget.'
                            : 'Done is off until every amount marked “Not an '
                                  'amount” is fixed.',
                        children: [
                          for (final c in s.categories)
                            BudgetField(
                              key: ValueKey(c.id),
                              icon: KIcons.byName(c.icon),
                              label: c.name,
                              text: s.drafts[c.id] ?? '',
                              invalid: !s.valid(c.id),
                              onChanged: (t) => cubit.setDraft(c.id, t),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
