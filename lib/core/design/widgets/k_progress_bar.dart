import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_status.dart';

const double _barHeight = 8;

/// Horizontal progress bar. The fill animates its width over 300 ms, or
/// jumps when Reduce Motion is on.
class KProgressBar extends StatelessWidget {
  /// Creates a bar filled to [value] (0 to 1) in the colour of [status].
  const new({required this.value, super.key, this.status = KStatus.onTrack});

  /// Filled share, clamped to 0..1.
  final double value;

  /// Picks the fill colour.
  final KStatus status;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(KRadius.xs),
        child: SizedBox(
          height: _barHeight,
          child: ColoredBox(
            color: KColors.surface2.resolveFrom(context),
            child: Align(
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                duration: duration,
                widthFactor: value.clamp(0, 1),
                heightFactor: 1,
                child: ColoredBox(color: status.barColor.resolveFrom(context)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
