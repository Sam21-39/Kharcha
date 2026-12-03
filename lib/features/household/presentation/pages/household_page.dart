import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_form_row.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/features/household/presentation/cubit/household_cubit.dart';
import 'package:kharcha/features/household/presentation/cubit/household_state.dart';
import 'package:kharcha/features/onboarding/presentation/widgets/onboarding_scaffold.dart';

// Names longer than this do not fit a payer chip or a row.
const _maxName = 24;

/// The two names. In onboarding (step 1 of 3) it has Continue; at
/// `/settings/household` it is a pushed page that saves as you type.
// ponytail: names only; the partner invite code card arrives with sign-in
// (M3, C10).
class HouseholdPage extends StatelessWidget {
  /// Creates the page.
  const new({required this.onboarding, super.key});

  /// Whether this is the onboarding step.
  final bool onboarding;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<HouseholdCubit>();
        unawaited(cubit.load());
        return cubit;
      },
      child: _HouseholdView(onboarding: onboarding),
    );
  }
}

class _HouseholdView extends StatefulWidget {
  const new({required this.onboarding});

  final bool onboarding;

  @override
  State<_HouseholdView> createState() => _HouseholdViewState();
}

class _HouseholdViewState extends State<_HouseholdView> {
  final _a = TextEditingController();
  final _b = TextEditingController();
  var _filled = false;

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  Widget _field(
    TextEditingController c,
    String placeholder,
    ValueChanged<String> onChanged,
  ) => CupertinoTextField(
    controller: c,
    placeholder: placeholder,
    maxLength: _maxName,
    textCapitalization: TextCapitalization.words,
    textInputAction: TextInputAction.next,
    textAlign: TextAlign.right,
    decoration: null,
    padding: EdgeInsets.zero,
    style: KText.body.copyWith(color: KColors.ink.resolveFrom(context)),
    placeholderStyle: KText.body.copyWith(
      color: KColors.ink3.resolveFrom(context),
    ),
    onChanged: onChanged,
  );

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HouseholdCubit, HouseholdState>(
      // Fill the fields once, from what is stored.
      listenWhen: (a, b) => !a.loaded && b.loaded,
      listener: (context, s) {
        _a.text = s.nameA;
        _b.text = s.nameB;
        _filled = true;
      },
      builder: (context, s) {
        final cubit = context.read<HouseholdCubit>();
        final form = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KFormList(
              header: 'Your name',
              children: [
                KFormRow(
                  label: 'Name',
                  trailing: _field(_a, 'Your name', cubit.setNameA),
                ),
              ],
            ),
            KFormList(
              header: 'Partner’s name',
              footer: s.problem,
              children: [
                KFormRow(
                  label: 'Name',
                  trailing: _field(_b, 'Partner’s name', cubit.setNameB),
                ),
              ],
            ),
          ],
        );
        // Until the stored names are in the fields, typing would overwrite
        // them with a half-empty pair.
        final body = IgnorePointer(ignoring: !_filled, child: form);
        if (widget.onboarding) {
          return OnboardingScaffold(
            step: 1,
            stepCount: 3,
            title: 'Your household',
            subtitle: 'Names show on every entry so you both know who paid.',
            primaryLabel: 'Continue',
            onPrimary: s.valid
                ? () => context.push(Routes.onboardingBudgets)
                : null,
            child: body,
          );
        }
        return CupertinoPageScaffold(
          backgroundColor: KColors.bg.resolveFrom(context),
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              KNavBar(
                large: false,
                title: 'Household',
                leading: KGlassPill(
                  icon: KIcons.chevronLeft,
                  label: 'Settings',
                  onPressed: () => context.pop(),
                ),
              ),
              Padding(padding: const EdgeInsets.all(KSpace.s4), child: body),
            ],
          ),
        );
      },
    );
  }
}
