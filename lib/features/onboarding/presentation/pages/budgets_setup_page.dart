import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/features/budgets/presentation/widgets/budget_field.dart';
import 'package:kharcha/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:kharcha/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:kharcha/features/onboarding/presentation/widgets/onboarding_scaffold.dart';

// Left inset of dividers: row padding plus the category circle and its gap.
const double _divider = 60;

/// Onboarding step 2: monthly budgets for the main categories.
class BudgetsSetupPage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<OnboardingCubit>();
        unawaited(cubit.load());
        return cubit;
      },
      child: const _BudgetsView(),
    );
  }
}

class _BudgetsView extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, s) {
        final cubit = context.read<OnboardingCubit>();
        final more = s.categories.length - s.shownIds.length;
        return OnboardingScaffold(
          step: 2,
          stepCount: 3,
          title: 'Monthly budgets',
          subtitle:
              'Set a budget for each, or leave it empty to track '
              'without one. Change any now or later.',
          primaryLabel: s.allValid ? 'Looks good' : 'Check the amounts',
          onPrimary: s.loaded && s.allValid
              ? () async {
                  final router = GoRouter.of(context);
                  if (await cubit.saveBudgets()) {
                    unawaited(router.push<void>(Routes.onboardingPermissions));
                  }
                }
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KFormList(
                dividerInset: _divider,
                footer:
                    '${more > 0 ? '+ $more more keep their defaults. ' : ''}'
                    'Total ${formatInrWhole(s.spendTotal)} a month, '
                    'plus ${formatInrWhole(s.savingsTotal)} to savings.',
                children: [
                  for (final c in s.shown)
                    BudgetField(
                      icon: KIcons.byName(c.icon),
                      label: c.shortName,
                      text: s.drafts[c.id] ?? '',
                      invalid: !s.valid(c.id),
                      onChanged: (t) => cubit.setBudget(c.id, t),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
