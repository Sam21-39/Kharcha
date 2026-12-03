import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:kharcha/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:kharcha/features/onboarding/presentation/widgets/onboarding_scaffold.dart';

// Left inset of dividers: row padding plus the glyph and its gap.
const double _divider = 52;

/// Onboarding step 3: Face ID and reminder toggles, then Home.
// ponytail: the toggles are stored now and take effect in M5 (lock and
// reminders).
class PermissionsPage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OnboardingCubit>(),
      child: const _PermissionsView(),
    );
  }
}

class _PermissionsView extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, s) {
        final cubit = context.read<OnboardingCubit>();
        return OnboardingScaffold(
          step: 3,
          stepCount: 3,
          title: 'Two last things',
          subtitle: 'Both can change any time in Settings.',
          primaryLabel: s.finishing ? 'Starting…' : 'Start using Kharcha',
          onPrimary: s.finishing ? null : cubit.finish,
          child: KFormList(
            dividerInset: _divider,
            children: [
              _Row(
                icon: KIcons.fingerPrint,
                title: 'Lock with Face ID',
                subtitle: 'Ask on open',
                value: s.faceId,
                onChanged: (v) => cubit.setFaceId(on: v),
              ),
              _Row(
                icon: KIcons.bell,
                title: 'Daily reminder',
                subtitle: '9:00 pm, skipped if you logged',
                value: s.reminder,
                onChanged: (v) => cubit.setReminder(on: v),
              ),
              const _Row(
                icon: KIcons.squaresPlus,
                title: 'Home screen widget',
                subtitle: 'Add it from your home screen later',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.value,
    this.onChanged,
  });

  final KIcons icon;
  final String title;
  final String subtitle;

  /// Null for a row with no switch.
  final bool? value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: KSize.row),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: KSpace.s4,
          vertical: KSpace.s2,
        ),
        child: Row(
          spacing: KSpace.s3,
          children: [
            ExcludeSemantics(child: KIcon(icon, color: KColors.accent)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: KText.body.copyWith(
                      color: KColors.ink.resolveFrom(context),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: KText.footnote.copyWith(
                      color: KColors.ink2.resolveFrom(context),
                    ),
                  ),
                ],
              ),
            ),
            if (value != null)
              CupertinoSwitch(
                value: value!,
                activeTrackColor: KColors.positive.resolveFrom(context),
                onChanged: onChanged,
              ),
          ],
        ),
      ),
    );
    return MergeSemantics(child: row);
  }
}
