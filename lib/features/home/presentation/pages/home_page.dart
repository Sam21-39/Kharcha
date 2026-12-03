import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_banner.dart';
import 'package:kharcha/core/design/widgets/k_budget_row.dart';
import 'package:kharcha/core/design/widgets/k_empty_state.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_glass_button.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/design/widgets/k_status.dart';
import 'package:kharcha/core/design/widgets/k_summary_card.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/budgets/domain/budget_banner.dart';
import 'package:kharcha/features/budgets/domain/month_status.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/presentation/widgets/entry_row.dart';
import 'package:kharcha/features/home/presentation/cubit/home_cubit.dart';
import 'package:kharcha/features/home/presentation/cubit/home_state.dart';

// Left inset of dividers between rows that start with a category circle.
const double _rowDivider = 56;

/// Home tab: how much is left to spend this month.
class HomePage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HomeCubit>()..start(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: KColors.bg.resolveFrom(context),
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) => switch (state) {
          HomeLoading() => const SizedBox.shrink(),
          final HomeReady ready => _HomeBody(state: ready),
        },
      ),
    );
  }
}

/// Card contents for [state]: the numbers come straight from
/// `MonthSummary`, only worded here.
@visibleForTesting
KSummaryCard summaryCardFor(HomeReady state) {
  final s = state.summary;
  final monthName = DateFormat.MMMM().format(state.month.firstDay);
  final over = s.left < Paise.zero;
  final (status, statusLabel) = switch (s.status) {
    MonthStatus.noBudget => (null, null),
    MonthStatus.onTrack => (KStatus.onTrack, 'On track'),
    MonthStatus.almost => (KStatus.almost, 'Almost there'),
    MonthStatus.over => (
      KStatus.over,
      'Over by ${formatInr(s.spent - state.budget)}',
    ),
  };
  return KSummaryCard(
    label: over ? 'Over budget in $monthName' : 'Left to spend in $monthName',
    hero: formatInr(s.left.abs()),
    progress: state.budget > Paise.zero
        ? s.spent.value / state.budget.value
        : 0,
    detail: '${formatInr(s.spent)} spent of ${formatInr(state.budget)}',
    status: status,
    statusLabel: statusLabel,
    stats: [
      KStat(value: formatInrWhole(s.okPerDay), label: 'OK per day'),
      KStat(
        value: s.income > Paise.zero
            ? '+${formatInr(s.income)}'
            : formatInr(s.income),
        label: 'Income',
        positive: s.income > Paise.zero,
      ),
      KStat(value: formatInr(s.saved), label: 'Saved'),
    ],
  );
}

class _HomeBody extends StatelessWidget {
  const new({required this.state});

  final HomeReady state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    final month = state.month;
    final now = state.today;
    final isCurrent = month.isCurrent(now);
    final names = state.names;
    final people = [
      names.nameA,
      names.nameB,
    ].where((n) => n.isNotEmpty).join(' & ');
    final byId = {for (final c in state.categories) c.id: c};
    Category? cat(String? id) => id == null ? null : byId[id];
    final padding = MediaQuery.paddingOf(context);

    Widget header(String title, {VoidCallback? onSeeAll}) => Padding(
      padding: const EdgeInsets.only(
        top: KSpace.s5,
        left: KSpace.s1,
        right: KSpace.s1,
        bottom: KSpace.s1,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: KText.title3.copyWith(
                  color: KColors.ink.resolveFrom(context),
                ),
              ),
            ),
          ),
          if (onSeeAll != null)
            CupertinoButton(
              onPressed: onSeeAll,
              minimumSize: const Size.square(KSize.tap),
              padding: EdgeInsets.zero,
              child: Text(
                'See all',
                style: KText.subhead.copyWith(
                  color: KColors.accent.resolveFrom(context),
                ),
              ),
            ),
        ],
      ),
    );

    return ListView(
      padding: EdgeInsets.only(bottom: padding.bottom),
      children: [
        KNavBar(
          title: DateFormat.MMMM().format(month.firstDay),
          subtitle: [
            '${month.year}',
            if (people.isNotEmpty) people,
          ].join(' · '),
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: KSpace.s1,
            children: [
              KGlassPill(
                icon: KIcons.chevronLeft,
                label: DateFormat.MMM().format(month.previous.firstDay),
                semanticLabel:
                    'Previous month, '
                    '${DateFormat.MMMM().format(month.previous.firstDay)}',
                onPressed: cubit.previousMonth,
              ),
              if (!isCurrent)
                KGlassButton(
                  icon: KIcons.chevronRight,
                  semanticLabel: 'Next month',
                  onPressed: cubit.nextMonth,
                ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: KSpace.s1,
            children: [
              KGlassButton(
                icon: KIcons.arrowsRightLeft,
                semanticLabel: 'Settle up',
                onPressed: () => unawaited(context.push(Routes.settleUp)),
              ),
              KGlassButton(
                icon: KIcons.adjustmentsHorizontal,
                semanticLabel: 'Budgets',
                onPressed: () => unawaited(context.push(Routes.budgets)),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              summaryCardFor(state),
              if (state.banner case final b?)
                Padding(
                  padding: const EdgeInsets.only(top: KSpace.s4),
                  child: KBanner(
                    title: b.title,
                    message: b.message,
                    variant: switch (b.severity) {
                      BannerSeverity.warning => KBannerVariant.warning,
                      BannerSeverity.negative => KBannerVariant.negative,
                    },
                  ),
                ),
              if (state.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: KSpace.s5),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: KColors.surface.resolveFrom(context),
                      borderRadius: BorderRadius.circular(KRadius.md),
                    ),
                    child: const KEmptyState(
                      icon: KIcons.wallet,
                      title: 'No spends yet this month',
                      message: 'Tap + to add your first expense.',
                    ),
                  ),
                )
              else ...[
                if (state.budgets.isNotEmpty) ...[
                  header(
                    'Budgets',
                    onSeeAll: () => unawaited(context.push(Routes.budgets)),
                  ),
                  KFormList(
                    children: [
                      for (final b in state.budgets)
                        KBudgetRow(
                          icon: KIcons.byName(b.category.icon),
                          name: b.category.name,
                          spent: b.spent,
                          budget: b.category.monthlyBudget,
                        ),
                    ],
                  ),
                ],
                if (state.recent.isNotEmpty) ...[
                  header(
                    isCurrent ? 'Today' : 'Latest',
                    onSeeAll: () => context.go(Routes.activity),
                  ),
                  KFormList(
                    dividerInset: _rowDivider,
                    children: [
                      for (final e in state.recent)
                        EntryRow(
                          entry: e,
                          category: cat(e.categoryId),
                          names: names,
                          onTap: () =>
                              unawaited(context.push(Routes.entry(e.id))),
                        ),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
