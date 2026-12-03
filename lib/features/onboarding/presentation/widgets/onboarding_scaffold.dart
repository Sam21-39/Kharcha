import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_button.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_step_dots.dart';

/// Frame of an onboarding step: Back and step dots on top, a title and one
/// line, the step's [child], and the primary button at the bottom.
class OnboardingScaffold extends StatelessWidget {
  /// Creates the frame. A null [onPrimary] disables the button; say why in
  /// [primaryLabel] only when the reason is not obvious.
  const new({
    required this.step,
    required this.stepCount,
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.onPrimary,
    required this.child,
    super.key,
  });

  /// This step, 1-based.
  final int step;

  /// Steps present in the flow.
  final int stepCount;

  /// Heading.
  final String title;

  /// One line under the heading.
  final String subtitle;

  /// Text of the bottom button.
  final String primaryLabel;

  /// Called by the bottom button; null disables it.
  final VoidCallback? onPrimary;

  /// The step's controls.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ink = KColors.ink.resolveFrom(context);
    return CupertinoPageScaffold(
      backgroundColor: KColors.bg.resolveFrom(context),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            KSpace.s4,
            KSpace.s2,
            KSpace.s4,
            KSpace.s4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: KSize.tap,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: KGlassPill(
                        icon: KIcons.chevronLeft,
                        label: 'Back',
                        onPressed: () => context.pop(),
                      ),
                    ),
                    KStepDots(current: step, count: stepCount),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    const SizedBox(height: KSpace.s5),
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: KText.title1.copyWith(color: ink),
                      ),
                    ),
                    const SizedBox(height: KSpace.s2),
                    Text(
                      subtitle,
                      style: KText.body.copyWith(
                        color: KColors.ink2.resolveFrom(context),
                      ),
                    ),
                    const SizedBox(height: KSpace.s5),
                    child,
                  ],
                ),
              ),
              const SizedBox(height: KSpace.s3),
              KButton(label: primaryLabel, onPressed: onPrimary),
            ],
          ),
        ),
      ),
    );
  }
}
