import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_donut_chart.dart';
import 'package:kharcha/core/design/widgets/k_month_bars.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/design/widgets/k_segmented_control.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/features/entries/presentation/widgets/entry_row.dart';
import 'package:kharcha/features/insights/domain/insights_period.dart';
import 'package:kharcha/features/insights/domain/use_cases/insights_queries.dart';
import 'package:kharcha/features/insights/presentation/cubit/insights_cubit.dart';
import 'package:kharcha/features/insights/presentation/cubit/insights_state.dart';

const double _payerBadge = 24;
const double _nameWidth = 56;
const double _amountWidth = 70;
const double _barHeight = 8;
// Beyond this text scale a who-paid row stacks its bar under the name.
const double _stackScale = 1.3;
const _oneDay = Duration(days: 1);

/// Insights tab: where the money went, income against spend, who paid.
class InsightsPage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<InsightsCubit>()..start(),
      child: const _InsightsView(),
    );
  }
}

String _heading(InsightsState s) {
  final month = s.month!;
  return switch (s.period) {
    InsightsPeriod.week => 'Spent this week',
    InsightsPeriod.month =>
      'Spent in ${DateFormat.MMMM().format(month.firstDay)}',
    InsightsPeriod.year => 'Spent in ${month.year}',
  };
}

String _subtitle(InsightsState s) {
  final month = s.month!;
  final range = s.range!;
  return switch (s.period) {
    InsightsPeriod.week =>
      '${DateFormat('d MMM').format(range.from)} – '
          '${DateFormat('d MMM').format(range.to.subtract(_oneDay))}',
    InsightsPeriod.month => DateFormat.yMMMM().format(month.firstDay),
    InsightsPeriod.year => '${month.year}',
  };
}

class _InsightsView extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: KColors.bg.resolveFrom(context),
      child: BlocBuilder<InsightsCubit, InsightsState>(
        builder: (context, s) {
          if (!s.loaded) return const SizedBox.shrink();
          final cubit = context.read<InsightsCubit>();
          return ListView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + KSpace.s6,
            ),
            children: [
              KNavBar(title: 'Insights', subtitle: _subtitle(s)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: KSpace.s3,
                  children: [
                    KSegmentedControl<InsightsPeriod>(
                      segments: const {
                        InsightsPeriod.week: 'Week',
                        InsightsPeriod.month: 'Month',
                        InsightsPeriod.year: 'Year',
                      },
                      value: s.period,
                      onChanged: cubit.setPeriod,
                    ),
                    _SpentCard(state: s),
                    _TrendCard(state: s),
                    _WhoPaidCard(state: s),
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

class _Card extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: KColors.surface.resolveFrom(context),
        borderRadius: BorderRadius.circular(KRadius.md),
      ),
      child: Padding(padding: const EdgeInsets.all(KSpace.s4), child: child),
    );
  }
}

class _SpentCard extends StatelessWidget {
  const new({required this.state});

  final InsightsState state;

  @override
  Widget build(BuildContext context) {
    final heading = _heading(state);
    final total = formatInr(state.total);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KSpace.s3,
        children: [
          Semantics(
            container: true,
            label: '$heading, $total',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  heading,
                  style: KText.subhead.copyWith(
                    color: KColors.ink2.resolveFrom(context),
                  ),
                ),
                Text(
                  total,
                  style: KText.amountLg.copyWith(
                    color: KColors.ink.resolveFrom(context),
                  ),
                ),
              ],
            ),
          ),
          KDonutChart(
            title: 'Spending by category',
            emptyLabel: 'No spending yet',
            slices: [
              for (final c in state.breakdown)
                (
                  label: c.label,
                  value: c.amount.value,
                  percent: c.percent,
                  amountLabel: formatInr(c.amount),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const new({required this.state});

  final InsightsState state;

  @override
  Widget build(BuildContext context) {
    final trend = state.trend;
    final began = trend.trackingBegan;
    final anyTracked = trend.months.any((m) => m.tracked);
    final mmm = DateFormat.MMM();
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KSpace.s3,
        children: [
          // Two ends of a line; at large text the second drops under the
          // first instead of overflowing.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: KSpace.s2,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Income vs spent',
                  style: KText.subhead.copyWith(
                    fontWeight: FontWeight.w600,
                    color: KColors.ink.resolveFrom(context),
                  ),
                ),
              ),
              Text(
                'Last ${trend.months.length} months',
                style: KText.subhead.copyWith(
                  color: KColors.ink2.resolveFrom(context),
                ),
              ),
            ],
          ),
          KMonthBars(
            title: 'Income versus spent',
            note: !anyTracked
                ? 'Nothing tracked yet'
                : began == null
                ? null
                : 'Tracking began in ${mmm.format(began.firstDay)}',
            bars: [
              for (final m in trend.months)
                (
                  label: mmm.format(m.month.firstDay),
                  income: m.income,
                  spent: m.spent,
                  tracked: m.tracked,
                  current: m.month == state.month,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WhoPaidCard extends StatelessWidget {
  const new({required this.state});

  final InsightsState state;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KSpace.s3,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Who paid',
              style: KText.subhead.copyWith(
                fontWeight: FontWeight.w600,
                color: KColors.ink.resolveFrom(context),
              ),
            ),
          ),
          for (final share in state.whoPaid)
            _PayerRow(share: share, state: state),
        ],
      ),
    );
  }
}

class _PayerRow extends StatelessWidget {
  const new({required this.share, required this.state});

  final PayerShare share;
  final InsightsState state;

  @override
  Widget build(BuildContext context) {
    final name = state.names.name(share.payer);
    final amount = formatInr(share.amount);
    final text = KText.subhead.copyWith(
      color: KColors.ink.resolveFrom(context),
    );
    final bar = DecoratedBox(
      decoration: BoxDecoration(
        color: KColors.surface2.resolveFrom(context),
        borderRadius: BorderRadius.circular(KRadius.xs),
      ),
      child: SizedBox(
        height: _barHeight,
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: share.percent / 100,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: KColors.chart1.resolveFrom(context),
                borderRadius: BorderRadius.circular(KRadius.xs),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    final badge = payerBadge(share.payer, state.names, size: _payerBadge);
    final stacked = MediaQuery.textScalerOf(context).scale(1) > _stackScale;
    return Semantics(
      container: true,
      label: '$name paid $amount, ${share.percent} percent',
      excludeSemantics: true,
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KSpace.s1,
              children: [
                Row(
                  spacing: KSpace.s2,
                  children: [
                    badge,
                    Expanded(child: Text(name, style: text)),
                    Text(amount, style: text),
                  ],
                ),
                bar,
              ],
            )
          : Row(
              spacing: KSpace.s3,
              children: [
                badge,
                SizedBox(
                  width: _nameWidth,
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text,
                  ),
                ),
                Expanded(child: bar),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: _amountWidth),
                  child: Text(
                    amount,
                    maxLines: 1,
                    textAlign: TextAlign.right,
                    style: text.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
