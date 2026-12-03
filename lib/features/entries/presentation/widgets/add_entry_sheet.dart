import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' hide Split;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_amount_keypad.dart';
import 'package:kharcha/core/design/widgets/k_amount_text.dart';
import 'package:kharcha/core/design/widgets/k_button.dart';
import 'package:kharcha/core/design/widgets/k_chip.dart';
import 'package:kharcha/core/design/widgets/k_date_picker.dart';
import 'package:kharcha/core/design/widgets/k_glass_button.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_segmented_control.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/categories/presentation/widgets/category_picker_sheet.dart';
import 'package:kharcha/features/entries/domain/income_sources.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/split.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_bloc.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_event.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_state.dart';
import 'package:kharcha/features/entries/presentation/widgets/add_details_sheet.dart';

// Categories shown as chips before "More".
const _chipCount = 6;
const double _segmentWidth = 190;

const Map<String, KIcons> _sourceIcons = {
  'Salary': KIcons.banknotes,
  'Freelance': KIcons.sparkles,
  'Gift': KIcons.gift,
  'Refund': KIcons.arrowPath,
  'Other': KIcons.ellipsisHorizontalCircle,
};

/// The keypad sheet at `/add`: type an amount, tap a category, Save.
class AddEntrySheet extends StatelessWidget {
  /// Creates the sheet in [kind] mode (expense or income), with Repeat every
  /// month on when [repeat].
  const new({required this.kind, this.repeat = false, super.key});

  /// Which mode the sheet opens in.
  final Kind kind;

  /// Whether Repeat every month starts on.
  final bool repeat;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<AddEntryBloc>()..add(AddEntryStarted(kind, repeat: repeat)),
      child: const _AddEntryView(),
    );
  }
}

class _AddEntryView extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddEntryBloc, AddEntryState>(
      listenWhen: (a, b) =>
          a.status != b.status &&
          (b.status == AddEntryStatus.saved ||
              b.status == AddEntryStatus.failedToOpen),
      listener: (context, s) {
        if (s.status == AddEntryStatus.saved) {
          unawaited(
            s.pushedOverBudget
                ? HapticFeedback.warningNotification()
                : HapticFeedback.successNotification(),
          );
        }
        context.pop();
      },
      builder: (context, s) {
        final bloc = context.read<AddEntryBloc>();
        final income = s.kind == Kind.income;
        final hint = [
          dayLabel(s.date, s.today),
          s.names.name(s.payer),
          if (!income && s.split == Split.both) 'For both',
          if (!income && s.split == Split.self) 'Just for me',
        ].join(' · ');
        final top = s.categories.take(_chipCount).toList();
        final chosen = s.category;
        if (chosen != null && !top.any((c) => c.id == chosen.id)) {
          if (top.isNotEmpty) top.removeLast();
          top.insert(0, chosen);
        }
        return CupertinoPageScaffold(
          backgroundColor: KColors.surface.resolveFrom(context),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      KGlassPill(
                        label: 'Cancel',
                        onPressed: () => context.pop(),
                      ),
                      SizedBox(
                        width: _segmentWidth,
                        child: KSegmentedControl<Kind>(
                          segments: const {
                            Kind.expense: 'Expense',
                            Kind.income: 'Income',
                          },
                          value: s.kind,
                          onChanged: (k) => bloc.add(AddEntryKindChanged(k)),
                        ),
                      ),
                      KGlassButton(
                        icon: KIcons.calendar,
                        semanticLabel: 'Change date',
                        onPressed: () => unawaited(_pickDate(context, bloc, s)),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Center(child: KAmountText(text: s.amountDisplay)),
                  ),
                  Semantics(
                    button: true,
                    label: 'Details: $hint',
                    excludeSemantics: true,
                    onTap: () => unawaited(showAddDetails(context, bloc)),
                    child: CupertinoButton(
                      onPressed: () => unawaited(showAddDetails(context, bloc)),
                      minimumSize: const Size.fromHeight(KSize.tap),
                      padding: EdgeInsets.zero,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: KSpace.s1,
                        children: [
                          Flexible(
                            child: Text(
                              hint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: KText.subhead.copyWith(
                                color: KColors.ink2.resolveFrom(context),
                              ),
                            ),
                          ),
                          const _Chevron(),
                        ],
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      spacing: KSpace.s2,
                      children: [
                        if (income)
                          for (final src in kIncomeSources)
                            KChip(
                              label: src,
                              icon: _sourceIcons[src],
                              selected: s.incomeSource == src,
                              onTap: () => bloc.add(AddEntrySourceChosen(src)),
                            )
                        else ...[
                          for (final c in top)
                            KChip(
                              label: c.shortName,
                              icon: KIcons.byName(c.icon),
                              selected: s.category?.id == c.id,
                              onTap: () => bloc.add(AddEntryCategoryChosen(c)),
                            ),
                          KChip(
                            label: 'More',
                            icon: KIcons.ellipsisHorizontalCircle,
                            selected: false,
                            onTap: () => unawaited(_more(context, bloc, s)),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: KSpace.s2),
                  KAmountKeypad(
                    onDigit: (d) => bloc.add(AddEntryDigit(d)),
                    onDelete: () => bloc.add(const AddEntryBackspace()),
                  ),
                  const SizedBox(height: KSpace.s3),
                  KButton(
                    label: s.saveLabel,
                    variant: KButtonVariant.accent,
                    icon: s.canSave ? KIcons.check : null,
                    onPressed: s.canSave
                        ? () => bloc.add(const AddEntrySaved())
                        : null,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickDate(
    BuildContext context,
    AddEntryBloc bloc,
    AddEntryState s,
  ) async {
    final d = await showKDatePicker(context, initial: s.date);
    if (d != null) bloc.add(AddEntryDateChanged(d));
  }

  Future<void> _more(
    BuildContext context,
    AddEntryBloc bloc,
    AddEntryState s,
  ) async {
    final picked = await showCategoryPicker(
      context,
      repository: getIt<CategoriesRepository>(),
      selectedId: s.category?.id,
    );
    if (picked != null) bloc.add(AddEntryCategoryChosen(picked));
  }
}

class _Chevron extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) =>
      const ExcludeSemantics(child: KIcon(KIcons.chevronDown, size: 16));
}
