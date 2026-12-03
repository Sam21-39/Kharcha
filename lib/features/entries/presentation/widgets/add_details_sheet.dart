import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' hide Split;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_chip.dart';
import 'package:kharcha/core/design/widgets/k_date_picker.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_form_row.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/features/entries/domain/income_sources.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/domain/split.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_bloc.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_event.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_state.dart';
import 'package:kharcha/features/entries/presentation/widgets/entry_row.dart';

/// Opens [AddDetailsSheet] over the add sheet, sharing its [bloc].
Future<void> showAddDetails(BuildContext context, AddEntryBloc bloc) {
  return showCupertinoSheet<void>(
    context: context,
    scrollableBuilder: (context, controller) => BlocProvider.value(
      value: bloc,
      child: AddDetailsSheet(controller: controller),
    ),
  );
}

/// Who paid, who it is for, payment mode, date, note and repeat: everything
/// the keypad sheet pre-fills, in one place.
class AddDetailsSheet extends StatefulWidget {
  /// Creates the sheet.
  const new({super.key, this.controller});

  /// Scroll controller from the sheet, so a downward drag can dismiss it.
  final ScrollController? controller;

  @override
  State<AddDetailsSheet> createState() => _AddDetailsSheetState();
}

class _AddDetailsSheetState extends State<AddDetailsSheet> {
  late final _note = TextEditingController(
    text: context.read<AddEntryBloc>().state.note,
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AddEntryBloc>();
    return CupertinoPageScaffold(
      backgroundColor: KColors.bg.resolveFrom(context),
      child: BlocBuilder<AddEntryBloc, AddEntryState>(
        builder: (context, s) {
          final expense = s.kind == Kind.expense;
          final modes = [
            if (!kPaymentModes.contains(s.paymentMode)) s.paymentMode,
            ...kPaymentModes,
          ];
          return ListView(
            controller: widget.controller,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.only(bottom: KSpace.s8),
            children: [
              KNavBar(
                large: false,
                title: 'Details',
                trailing: KGlassPill(
                  label: 'Done',
                  tinted: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Section(
                      title: expense ? 'Who paid' : 'Received by',
                      child: Wrap(
                        spacing: KSpace.s2,
                        runSpacing: KSpace.s2,
                        children: [
                          for (final p in Payer.values)
                            KChip(
                              label: s.names.name(p),
                              leading: payerBadge(p, s.names),
                              selected: s.payer == p,
                              onTap: () => bloc.add(AddEntryPayerChanged(p)),
                            ),
                        ],
                      ),
                    ),
                    if (expense) ...[
                      _Section(
                        title: 'Who is it for',
                        footer: s.split == Split.both
                            ? '“For both” counts towards Settle up, '
                                  'split 50/50.'
                            : '“Just for me” stays out of Settle up.',
                        child: Wrap(
                          spacing: KSpace.s2,
                          runSpacing: KSpace.s2,
                          children: [
                            KChip(
                              label: 'For both',
                              selected: s.split == Split.both,
                              onTap: () => bloc.add(
                                const AddEntrySplitChanged(Split.both),
                              ),
                            ),
                            KChip(
                              label: 'Just for me',
                              selected: s.split == Split.self,
                              onTap: () => bloc.add(
                                const AddEntrySplitChanged(Split.self),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _Section(
                        title: 'Paid with',
                        child: Wrap(
                          spacing: KSpace.s2,
                          runSpacing: KSpace.s2,
                          children: [
                            for (final m in modes)
                              KChip(
                                label: m,
                                selected: s.paymentMode == m,
                                onTap: () =>
                                    bloc.add(AddEntryPaymentModeChanged(m)),
                              ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: KSpace.s2),
                    KFormList(
                      children: [
                        KFormRow(
                          label: 'Date',
                          value: dayHeading(s.date, s.today),
                          chevron: true,
                          onTap: () => unawaited(_pickDate(context, bloc, s)),
                        ),
                        KFormRow(
                          label: 'Note',
                          trailing: CupertinoTextField(
                            controller: _note,
                            placeholder: 'e.g. Vegetables and milk',
                            maxLength: 200,
                            textAlign: TextAlign.right,
                            decoration: null,
                            padding: EdgeInsets.zero,
                            style: KText.body.copyWith(
                              color: KColors.ink.resolveFrom(context),
                            ),
                            placeholderStyle: KText.body.copyWith(
                              color: KColors.ink3.resolveFrom(context),
                            ),
                            onChanged: (v) => bloc.add(AddEntryNoteChanged(v)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: KSpace.s4),
                    KFormList(
                      children: [
                        KFormRow(
                          label: 'Repeat every month',
                          trailing: Align(
                            alignment: Alignment.centerRight,
                            child: CupertinoSwitch(
                              value: s.repeat,
                              activeTrackColor: KColors.positive.resolveFrom(
                                context,
                              ),
                              onChanged: (v) =>
                                  bloc.add(AddEntryRepeatChanged(repeat: v)),
                            ),
                          ),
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

  Future<void> _pickDate(
    BuildContext context,
    AddEntryBloc bloc,
    AddEntryState s,
  ) async {
    final d = await showKDatePicker(context, initial: s.date);
    if (d != null) bloc.add(AddEntryDateChanged(d));
  }
}

class _Section extends StatelessWidget {
  const new({required this.title, required this.child, this.footer});

  final String title;
  final String? footer;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final muted = KText.footnote.copyWith(
      color: KColors.ink2.resolveFrom(context),
    );
    return Padding(
      padding: const EdgeInsets.only(top: KSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title, style: muted)),
          child,
          if (footer != null) Text(footer!, style: muted),
        ],
      ),
    );
  }
}
