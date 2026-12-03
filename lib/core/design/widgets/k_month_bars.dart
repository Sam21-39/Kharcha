import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/money/paise.dart';

const double _height = 130;
const double _rod = 12;
const double _swatch = 10;
// A month with nothing tracked still shows a hairline, as the board does.
const double _hairline = 0.02;

/// One month in `KMonthBars`. `tracked` is false before the first entry.
typedef KMonthBar = ({
  String label,
  Paise income,
  Paise spent,
  bool tracked,
  bool current,
});

/// Income (`chart3`) and spent (`chart2`) per month; the current month's
/// spent bar is `chart1`. Months before the first entry draw only a hairline.
/// Spoken as one summary.
class KMonthBars extends StatelessWidget {
  /// Creates the bars, oldest month first. [note] sits at the right of the
  /// legend ("Tracking began in Dec"); [title] opens the spoken summary.
  const new({required this.bars, required this.title, super.key, this.note});

  /// Months, oldest first.
  final List<KMonthBar> bars;

  /// "Income versus spent".
  final String title;

  /// Short line at the right of the legend.
  final String? note;

  String get _spoken {
    final months = bars
        .map(
          (b) => b.tracked
              ? '${b.label}: income ${formatInr(b.income)}, spent '
                    '${formatInr(b.spent)}'
              : '${b.label}: not tracked',
        )
        .join('; ');
    return '$title, last ${bars.length} months. $months.'
        '${note == null ? '' : ' $note.'}';
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final scaler = MediaQuery.textScalerOf(context);
    final maxValue = bars
        .where((b) => b.tracked)
        .expand((b) => [b.income.value, b.spent.value])
        .fold(0, (a, b) => a > b ? a : b);
    final maxY = maxValue == 0 ? 1.0 : maxValue.toDouble();
    final muted = KColors.ink2.resolveFrom(context);
    final track = KColors.surface2.resolveFrom(context);
    const top = BorderRadius.vertical(top: Radius.circular(3));
    BarChartRodData rod(double y, Color c) =>
        BarChartRodData(toY: y, color: c, width: _rod, borderRadius: top);
    final groups = [
      for (var i = 0; i < bars.length; i++)
        BarChartGroupData(
          x: i,
          barsSpace: 3,
          barRods: bars[i].tracked
              ? [
                  rod(
                    bars[i].income.value.toDouble(),
                    KColors.chart3.resolveFrom(context),
                  ),
                  rod(
                    bars[i].spent.value.toDouble(),
                    (bars[i].current ? KColors.chart1 : KColors.chart2)
                        .resolveFrom(context),
                  ),
                ]
              : [rod(maxY * _hairline, track)],
        ),
    ];
    Widget swatch(String label, CupertinoDynamicColor c) => Row(
      spacing: KSpace.s2,
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.resolveFrom(context),
            borderRadius: BorderRadius.circular(KRadius.xs / 2),
          ),
          child: const SizedBox.square(dimension: _swatch),
        ),
        Text(label, style: KText.caption.copyWith(color: muted)),
      ],
    );
    // Line height runs past the font size; leave room so labels are not cut.
    final labelHeight =
        scaler.scale((KText.caption.fontSize ?? 12) * 1.5) + KSpace.s2;
    return Semantics(
      container: true,
      image: true,
      label: _spoken,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KSpace.s2,
        children: [
          SizedBox(
            height: _height + labelHeight,
            child: BarChart(
              duration: still
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
              BarChartData(
                maxY: maxY,
                minY: 0,
                alignment: BarChartAlignment.spaceAround,
                barGroups: groups,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barTouchData: const BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: labelHeight,
                      getTitlesWidget: (v, meta) {
                        final b = bars[v.toInt()];
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            b.label,
                            style: KText.caption.copyWith(
                              color: b.current
                                  ? KColors.accent.resolveFrom(context)
                                  : muted,
                              fontWeight: b.current
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          Wrap(
            spacing: KSpace.s4,
            runSpacing: KSpace.s1,
            children: [
              swatch('Income', KColors.chart3),
              swatch('Spent', KColors.chart1),
              if (note != null)
                Text(note!, style: KText.caption.copyWith(color: muted)),
            ],
          ),
        ],
      ),
    );
  }
}
