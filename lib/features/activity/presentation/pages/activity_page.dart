import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_action_sheet.dart';
import 'package:kharcha/core/design/widgets/k_chip.dart';
import 'package:kharcha/core/design/widgets/k_empty_state.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_glass_button.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/design/widgets/k_search_field.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/features/activity/presentation/bloc/activity_bloc.dart';
import 'package:kharcha/features/activity/presentation/bloc/activity_event.dart';
import 'package:kharcha/features/activity/presentation/bloc/activity_state.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/presentation/widgets/entry_row.dart';

const double _rowDivider = 56;

/// A day's net for its heading: "+₹57,000" when it added money, otherwise
/// the net spend with no sign ("₹3,200"), as expenses read everywhere.
@visibleForTesting
String dayNetLabel(Paise net) =>
    net > Paise.zero ? '+${formatInr(net)}' : formatInr(-net);

/// Activity tab: every entry grouped by day, with filters and search.
class ActivityPage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ActivityBloc>()..add(const ActivityStarted()),
      child: const _ActivityView(),
    );
  }
}

class _ActivityView extends StatefulWidget {
  const new();

  @override
  State<_ActivityView> createState() => _ActivityViewState();
}

class _ActivityViewState extends State<_ActivityView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pickFilter(BuildContext context, ActivityState state) async {
    final bloc = context.read<ActivityBloc>();
    final picked = await showKActionSheet<ActivityFilter>(
      context,
      title: 'Show',
      actions: [
        const KActionSheetAction(label: 'All', value: ActivityFilter.all),
        const KActionSheetAction(
          label: 'Expenses',
          value: ActivityFilter.expenses,
        ),
        const KActionSheetAction(label: 'Income', value: ActivityFilter.income),
        KActionSheetAction(
          label: 'Paid by ${state.names.name(Payer.a)}',
          value: ActivityFilter.payerA,
        ),
        KActionSheetAction(
          label: 'Paid by ${state.names.name(Payer.b)}',
          value: ActivityFilter.payerB,
        ),
      ],
    );
    if (picked != null) bloc.add(ActivityFilterChanged(picked));
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return CupertinoPageScaffold(
      backgroundColor: KColors.bg.resolveFrom(context),
      child: BlocBuilder<ActivityBloc, ActivityState>(
        builder: (context, state) {
          final bloc = context.read<ActivityBloc>();
          final names = state.names;
          final byId = {for (final c in state.categories) c.id: c};
          final days = state.days;
          Widget chip(String label, ActivityFilter f, {Widget? leading}) =>
              KChip(
                label: label,
                leading: leading,
                selected: state.filter == f,
                onTap: () => bloc.add(ActivityFilterChanged(f)),
              );
          return CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KNavBar(
                      title: 'Activity',
                      trailing: KGlassButton(
                        icon: KIcons.adjustmentsHorizontal,
                        semanticLabel: 'Filter',
                        onPressed: () => unawaited(_pickFilter(context, state)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: KSpace.s4,
                      ),
                      child: KSearchField(
                        controller: _search,
                        semanticLabel: 'Search entries',
                        onChanged: (q) => bloc.add(ActivityQueryChanged(q)),
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: KSpace.s4,
                        vertical: KSpace.s1,
                      ),
                      child: Row(
                        spacing: KSpace.s2,
                        children: [
                          chip('All', ActivityFilter.all),
                          chip('Expenses', ActivityFilter.expenses),
                          chip('Income', ActivityFilter.income),
                          chip(
                            names.name(Payer.a),
                            ActivityFilter.payerA,
                            leading: payerBadge(Payer.a, names),
                          ),
                          chip(
                            names.name(Payer.b),
                            ActivityFilter.payerB,
                            leading: payerBadge(Payer.b, names),
                          ),
                        ],
                      ),
                    ),
                    if (state.noResults)
                      Padding(
                        padding: const EdgeInsets.all(KSpace.s4),
                        child: KEmptyState(
                          icon: KIcons.magnifyingGlass,
                          title: 'Nothing matches “${state.query}”',
                          message:
                              'Try a category name, an amount, or who paid.',
                        ),
                      )
                    else if (state.loaded && days.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(KSpace.s4),
                        child: KEmptyState(
                          icon: KIcons.listBullet,
                          title: 'No entries yet',
                          message: 'Tap + to add your first expense.',
                        ),
                      ),
                  ],
                ),
              ),
              // Days build as they scroll into view.
              SliverList.builder(
                itemCount: days.length,
                itemBuilder: (context, i) {
                  final d = days[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            KSpace.s4,
                            KSpace.s4,
                            KSpace.s4,
                            KSpace.s2,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  dayHeading(d.day, state.today).toUpperCase(),
                                  style: KText.footnote.copyWith(
                                    color: KColors.ink2.resolveFrom(context),
                                  ),
                                ),
                              ),
                              Text(
                                dayNetLabel(d.net),
                                style: KText.footnote.copyWith(
                                  color: KColors.ink2.resolveFrom(context),
                                  fontFeatures: KText.amountMd.fontFeatures,
                                ),
                              ),
                            ],
                          ),
                        ),
                        KFormList(
                          dividerInset: _rowDivider,
                          children: [
                            for (final e in d.entries)
                              EntryRow(
                                entry: e,
                                category: byId[e.categoryId],
                                names: names,
                                onTap: () =>
                                    unawaited(context.push(Routes.entry(e.id))),
                                onDelete: () =>
                                    bloc.add(ActivityEntryDeleted(e)),
                                // A transfer is made only by Mark as settled.
                                onDuplicate: e.kind == Kind.transfer
                                    ? null
                                    : () =>
                                          bloc.add(ActivityEntryDuplicated(e)),
                              ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              SliverPadding(padding: EdgeInsets.only(bottom: padding.bottom)),
            ],
          );
        },
      ),
    );
  }
}
