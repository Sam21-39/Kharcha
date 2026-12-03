import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_banner.dart';
import 'package:kharcha/core/design/widgets/k_budget_row.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/features/budgets/domain/budget_banner.dart';
import 'package:kharcha/features/budgets/presentation/cubit/budgets_cubit.dart';
import 'package:kharcha/features/budgets/presentation/cubit/budgets_state.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';
import 'package:kharcha/features/categories/presentation/widgets/category_edit_sheet.dart';

/// `/home/budgets`: every category's spend against its budget this month,
/// by group, under the month's banner.
class BudgetsPage extends StatelessWidget {
  /// Creates the page. [backLabel] names the page behind it.
  const new({super.key, this.backLabel = 'Home'});

  /// Label of the back pill.
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<BudgetsCubit>()..start(),
      child: _BudgetsView(backLabel: backLabel),
    );
  }
}

class _BudgetsView extends StatelessWidget {
  const new({required this.backLabel});

  final String backLabel;

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: KColors.bg.resolveFrom(context),
      child: BlocBuilder<BudgetsCubit, BudgetsState>(
        builder: (context, s) {
          final month = s.month;
          if (!s.loaded || month == null) return const SizedBox.shrink();
          return ListView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + KSpace.s6,
            ),
            children: [
              KNavBar(
                title: 'Budgets',
                subtitle:
                    '${DateFormat.MMMM().format(month.firstDay)} · '
                    '${formatInrWhole(s.spendTotal)} a month',
                leading: KGlassPill(
                  icon: KIcons.chevronLeft,
                  label: backLabel,
                  onPressed: () => context.pop(),
                ),
                trailing: KGlassPill(
                  label: 'Edit',
                  onPressed: () =>
                      unawaited(context.push<void>(Routes.budgetsEdit)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (s.banner case final b?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: KSpace.s2),
                        child: KBanner(
                          title: b.title,
                          message: b.message,
                          variant: switch (b.severity) {
                            BannerSeverity.warning => KBannerVariant.warning,
                            BannerSeverity.negative => KBannerVariant.negative,
                          },
                        ),
                      ),
                    for (final g in CategoryGroup.values)
                      if (s.lines.any((l) => l.category.group == g))
                        KFormList(
                          header: kGroupTitles[g],
                          children: [
                            for (final l in s.lines.where(
                              (l) => l.category.group == g,
                            ))
                              KBudgetRow(
                                icon: KIcons.byName(l.category.icon),
                                name: l.category.name,
                                spent: l.spent,
                                budget: l.category.monthlyBudget,
                              ),
                          ],
                        ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
