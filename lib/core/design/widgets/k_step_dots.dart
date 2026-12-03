import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/tokens.g.dart';

const double _dot = 8;

/// "Step n of m" progress for onboarding. Counts only the steps present.
class KStepDots extends StatelessWidget {
  /// Creates dots for step [current] (1-based) of [count].
  const new({required this.current, required this.count, super.key});

  /// Current step, 1-based.
  final int current;

  /// Total steps.
  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step $current of $count',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: KSpace.s2,
        children: [
          for (var i = 1; i <= count; i++)
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (i == current ? KColors.ink : KColors.outline)
                    .resolveFrom(context),
              ),
              child: const SizedBox.square(dimension: _dot),
            ),
        ],
      ),
    );
  }
}
