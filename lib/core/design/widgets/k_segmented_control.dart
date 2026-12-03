import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/tokens.g.dart';

/// Switches between 2 to 4 views of the same content.
class KSegmentedControl<T extends Object> extends StatelessWidget {
  /// Creates a control with one segment per entry of [segments].
  const new({
    required this.segments,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// Value and label of each segment, in order.
  final Map<T, String> segments;

  /// The selected value.
  final T value;

  /// Called with the tapped segment's value.
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return CupertinoSlidingSegmentedControl<T>(
      groupValue: value,
      backgroundColor: KColors.surface2.resolveFrom(context),
      thumbColor: KColors.surface.resolveFrom(context),
      onValueChanged: (v) {
        if (v != null) onChanged(v);
      },
      children: {
        for (final e in segments.entries)
          e.key: Padding(
            padding: const EdgeInsets.symmetric(horizontal: KSpace.s2),
            child: Text(
              e.value,
              style: KText.footnote.copyWith(
                fontWeight: e.key == value ? FontWeight.w600 : FontWeight.w500,
                color: KColors.ink.resolveFrom(context),
              ),
            ),
          ),
      },
    );
  }
}
