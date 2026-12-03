import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/import_export/domain/use_cases/export_csv.dart';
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
                    _BudgetField(
                      category: c,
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

class _BudgetField extends StatefulWidget {
  const new({
    required this.category,
    required this.text,
    required this.invalid,
    required this.onChanged,
  });

  final Category category;
  final String text;
  final bool invalid;
  final ValueChanged<String> onChanged;

  @override
  State<_BudgetField> createState() => _BudgetFieldState();
}

class _BudgetFieldState extends State<_BudgetField> {
  late final _controller = TextEditingController(text: widget.text);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _show();
    _focus.addListener(_show);
  }

  // Unfocused: grouped ("10,000", paise kept if present). Focused: the raw
  // digits to edit. Text that does not read as an amount is left as typed.
  void _show() {
    final p = parseBudget(_controller.text);
    if (p == null || p == Paise.zero) return;
    _controller.text = _focus.hasFocus
        ? csvAmount(p)
        : formatInr(p).substring(1);
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.category;
    final muted = KColors.ink2.resolveFrom(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: KSize.row),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
        child: Row(
          spacing: KSpace.s3,
          children: [
            ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: KColors.surface2.resolveFrom(context),
                ),
                child: SizedBox.square(
                  dimension: KSize.badge + KSpace.s1,
                  child: Center(
                    child: KIcon(KIcons.byName(c.icon), size: KSpace.s4),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                c.shortName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KText.body.copyWith(
                  color: KColors.ink.resolveFrom(context),
                ),
              ),
            ),
            Text('₹', style: KText.body.copyWith(color: muted)),
            SizedBox(
              width: KSize.key + KSpace.s6,
              child: CupertinoTextField(
                controller: _controller,
                focusNode: _focus,
                placeholder: '0',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textAlign: TextAlign.right,
                decoration: null,
                padding: EdgeInsets.zero,
                style: KText.body.copyWith(
                  color: (widget.invalid ? KColors.negative : KColors.ink)
                      .resolveFrom(context),
                ),
                placeholderStyle: KText.body.copyWith(
                  color: KColors.ink3.resolveFrom(context),
                ),
                onChanged: widget.onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
