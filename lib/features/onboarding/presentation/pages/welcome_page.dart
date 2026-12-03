import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_button.dart';

// Rows of the keypad motif (the tile in the middle is the accent one).
const _grid = 3;

/// First screen on a fresh install.
// ponytail: no "I already have a household" button until joining exists (M3).
class WelcomePage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: KColors.bg.resolveFrom(context),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(KSpace.s6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(child: Center(child: _KeypadMotif())),
              Semantics(
                header: true,
                child: Text(
                  'Kharcha',
                  style: KText.largeTitle.copyWith(
                    color: KColors.ink.resolveFrom(context),
                  ),
                ),
              ),
              const SizedBox(height: KSpace.s2),
              Text(
                'Your monthly money, together. Add a spend in three taps and '
                'always know what’s left.',
                style: KText.body.copyWith(
                  color: KColors.ink2.resolveFrom(context),
                ),
              ),
              const SizedBox(height: KSpace.s6),
              KButton(
                label: 'Get started',
                onPressed: () => context.push(Routes.onboardingHousehold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nine keys, the middle one lit: the add sheet's keypad at a glance.
class _KeypadMotif extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: FractionallySizedBox(
        widthFactor: 0.7,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: KSpace.s2,
          children: [
            for (var r = 0; r < _grid; r++)
              Row(
                spacing: KSpace.s2,
                children: [
                  for (var c = 0; c < _grid; c++)
                    Expanded(
                      child: SizedBox(
                        height: KSize.row,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color:
                                (r == 1 && c == 1
                                        ? KColors.accent
                                        : KColors.surface2)
                                    .resolveFrom(context),
                            borderRadius: BorderRadius.circular(KRadius.md),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
