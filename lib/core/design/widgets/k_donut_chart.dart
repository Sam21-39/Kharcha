import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:kharcha/core/design/tokens.g.dart';

const double _size = 120;
const double _thickness = 17;
const double _swatch = 10;
// Beyond this text scale the legend moves under the ring.
const double _stackScale = 1.3;

/// One slice of a [KDonutChart]: biggest first.
typedef KDonutSlice = ({
  String label,
  int value,
  int percent,
  String amountLabel,
});

/// Category donut with its legend. Slices take `chart1`…`chart4` by rank
/// and a fifth grey after them, so the biggest is the accent. Names and
/// percentages are always written out; colour never carries the meaning
/// alone. Spoken as one summary, not slice by slice. Slices do not respond
/// to touch yet (deferred, see the M2 backlog in MILESTONES.md).
class KDonutChart extends StatelessWidget {
  /// Creates the chart. [slices] are biggest first and may be empty (an
  /// empty ring); [title] opens the spoken summary.
  const new({
    required this.slices,
    required this.title,
    required this.emptyLabel,
    super.key,
  });

  /// Slices, biggest first.
  final List<KDonutSlice> slices;

  /// "Spending by category".
  final String title;

  /// Written beside the empty ring when there are no [slices].
  final String emptyLabel;

  /// Colour of slice [i]: `chart1`…`chart4`, then `surface3` for a fifth.
  static CupertinoDynamicColor colorFor(int i) => const [
    KColors.chart1,
    KColors.chart2,
    KColors.chart3,
    KColors.chart4,
    KColors.surface3,
  ][i % 5];

  String get _spoken {
    if (slices.isEmpty) return '$title: $emptyLabel';
    final parts = [
      for (final s in slices)
        '${s.label}, ${s.percent} percent, ${s.amountLabel}',
    ];
    return '$title: ${parts.join('; ')}';
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final stacked = MediaQuery.textScalerOf(context).scale(1) > _stackScale;
    final ring = SizedBox.square(
      dimension: _size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: KColors.surface2.resolveFrom(context),
                width: _thickness,
              ),
            ),
            child: const SizedBox.expand(),
          ),
          if (slices.isNotEmpty)
            PieChart(
              duration: still
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
              PieChartData(
                startDegreeOffset: -90,
                sectionsSpace: 0,
                centerSpaceRadius: _size / 2 - _thickness,
                pieTouchData: PieTouchData(enabled: false),
                borderData: FlBorderData(show: false),
                sections: [
                  for (var i = 0; i < slices.length; i++)
                    PieChartSectionData(
                      value: slices[i].value.toDouble(),
                      color: colorFor(i).resolveFrom(context),
                      radius: _thickness,
                      showTitle: false,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
    final legend = slices.isEmpty
        ? Text(
            emptyLabel,
            style: KText.subhead.copyWith(
              color: KColors.ink2.resolveFrom(context),
            ),
          )
        : Column(
            spacing: KSpace.s2,
            children: [
              for (var i = 0; i < slices.length; i++)
                Row(
                  spacing: KSpace.s2,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colorFor(i).resolveFrom(context),
                        borderRadius: BorderRadius.circular(KRadius.xs / 2),
                      ),
                      child: const SizedBox.square(dimension: _swatch),
                    ),
                    Expanded(
                      child: Text(
                        slices[i].label,
                        style: KText.subhead.copyWith(
                          color: KColors.ink.resolveFrom(context),
                        ),
                      ),
                    ),
                    Text(
                      '${slices[i].percent}%',
                      style: KText.subhead.copyWith(
                        color: KColors.ink2.resolveFrom(context),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
            ],
          );
    return Semantics(
      container: true,
      image: true,
      label: _spoken,
      excludeSemantics: true,
      child: stacked
          ? Column(spacing: KSpace.s4, children: [ring, legend])
          : Row(
              spacing: KSpace.s5,
              children: [
                ring,
                Expanded(child: legend),
              ],
            ),
    );
  }
}
