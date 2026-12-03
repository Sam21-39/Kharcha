import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' hide Split;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/database/synced_writer.dart' show kGeneratedStamp;
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_action_sheet.dart';
import 'package:kharcha/core/design/widgets/k_alert.dart';
import 'package:kharcha/core/design/widgets/k_button.dart';
import 'package:kharcha/core/design/widgets/k_date_picker.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_form_row.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/categories/presentation/widgets/category_picker_sheet.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/income_sources.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/domain/split.dart';
import 'package:kharcha/features/entries/presentation/cubit/edit_entry_cubit.dart';
import 'package:kharcha/features/entries/presentation/cubit/edit_entry_state.dart';
import 'package:kharcha/features/entries/presentation/widgets/entry_row.dart';

/// The editor at `/entry/:id`: every field of one entry, Save, and Delete.
class EditEntryPage extends StatelessWidget {
  /// Creates the editor for entry [id].
  const new({required this.id, super.key});

  /// Entry to edit.
  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<EditEntryCubit>(param1: id);
        unawaited(cubit.load());
        return cubit;
      },
      child: const _EditView(),
    );
  }
}

Future<void> _confirmDelete(BuildContext context, Entry entry) async {
  final cubit = context.read<EditEntryCubit>();
  final kind = switch (entry.kind) {
    Kind.income => 'income',
    Kind.transfer => 'transfer',
    Kind.expense => 'expense',
  };
  final note = entry.note?.trim() ?? '';
  final yes = await showKAlert(
    context,
    title: 'Delete this $kind?',
    message:
        '${note.isEmpty ? '' : '“$note”, '}${formatInr(entry.amount)} on '
        '${DateFormat('d MMM').format(entry.occurredOn)}. '
        'You can undo this right after.',
    confirmLabel: 'Delete',
    destructive: true,
  );
  if (yes ?? false) unawaited(cubit.delete());
}

class _EditView extends StatelessWidget {
  const new();

  /// Asks before throwing edits away; true means go ahead and leave.
  Future<bool> _confirmDiscard(BuildContext context) async =>
      await showKAlert(
        context,
        title: 'Discard changes?',
        message: 'Your edits to this entry won’t be saved.',
        confirmLabel: 'Discard',
        cancelLabel: 'Keep editing',
        destructive: true,
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EditEntryCubit, EditEntryState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, s) {
        switch (s.status) {
          case EditEntryStatus.saved:
            unawaited(HapticFeedback.successNotification());
            context.pop();
          case EditEntryStatus.deleted || EditEntryStatus.notFound:
            context.pop();
          case _:
            break;
        }
      },
      builder: (context, s) {
        final cubit = context.read<EditEntryCubit>();
        final entry = s.draft;
        if (entry == null) {
          return CupertinoPageScaffold(
            backgroundColor: KColors.bg.resolveFrom(context),
            child: const SizedBox.shrink(),
          );
        }
        // A transfer is only ever deleted, never edited or duplicated.
        if (entry.kind == Kind.transfer) {
          return _TransferView(entry: s.original ?? entry, state: s);
        }
        final income = entry.kind == Kind.income;
        Future<void> cancel() async {
          if (!s.dirty || await _confirmDiscard(context)) {
            if (context.mounted) context.pop();
          }
        }

        return PopScope(
          canPop: !s.dirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) unawaited(cancel());
          },
          child: CupertinoPageScaffold(
            backgroundColor: KColors.bg.resolveFrom(context),
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom + KSpace.s8,
              ),
              children: [
                KNavBar(
                  large: false,
                  title: income ? 'Edit income' : 'Edit expense',
                  leading: KGlassPill(
                    label: 'Cancel',
                    onPressed: () => unawaited(cancel()),
                  ),
                  trailing: KGlassPill(
                    label: 'Save',
                    tinted: true,
                    onPressed: s.canSave ? cubit.save : null,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Header(entry: entry, state: s),
                      _Form(state: s),
                      const SizedBox(height: KSpace.s4),
                      KFormList(
                        header: 'Repeat',
                        footer: _footer(s),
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
                                onChanged: (v) => cubit.setRepeat(repeat: v),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: KSpace.s6),
                      KButton(
                        label: income ? 'Delete income' : 'Delete expense',
                        icon: KIcons.trash,
                        variant: KButtonVariant.destructive,
                        onPressed: s.original == null
                            ? null
                            : () => unawaited(
                                _confirmDelete(context, s.original!),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Read-only view of a settle-up transfer: who paid whom, how much, when,
/// and Delete (with Undo).
class _TransferView extends StatelessWidget {
  const new({required this.entry, required this.state});

  final Entry entry;
  final EditEntryState state;

  @override
  Widget build(BuildContext context) {
    final names = state.names;
    final to = entry.payee;
    return CupertinoPageScaffold(
      backgroundColor: KColors.bg.resolveFrom(context),
      child: ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + KSpace.s8,
        ),
        children: [
          KNavBar(
            large: false,
            title: 'Transfer',
            leading: KGlassPill(label: 'Close', onPressed: context.pop),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(entry: entry, state: state),
                KFormList(
                  header: 'Details',
                  footer: 'Made by Mark as settled in Settle up.',
                  children: [
                    KFormRow(label: 'From', value: names.name(entry.payer)),
                    if (to != null)
                      KFormRow(label: 'To', value: names.name(to)),
                    KFormRow(
                      label: 'Date',
                      value: dayHeading(
                        entry.occurredOn,
                        state.today ?? entry.occurredOn,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KSpace.s6),
                KButton(
                  label: 'Delete transfer',
                  icon: KIcons.trash,
                  variant: KButtonVariant.destructive,
                  onPressed: state.status == EditEntryStatus.ready
                      ? () => unawaited(_confirmDelete(context, entry))
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Added by Sweta · 3 Dec, 9:42 pm" when a person paid and has a name (the
/// entry carries no author, so the payer stands in); otherwise "Saved …".
String? _footer(EditEntryState s) {
  final e = s.original;
  final at = e?.clientModifiedAt;
  // A generated entry carries the epoch stamp: no real save time to show.
  if (e == null || at == null || at.isAtSameMomentAs(kGeneratedStamp)) {
    return null;
  }
  final who = e.payer == Payer.j ? '' : s.names.name(e.payer);
  final named = who.isNotEmpty && who != 'Person A' && who != 'Person B';
  return named
      ? 'Added by $who · ${savedAtLabel(at)}'
      : 'Saved ${savedAtLabel(at)}';
}

class _Header extends StatelessWidget {
  const new({required this.entry, required this.state});

  final Entry entry;
  final EditEntryState state;

  @override
  Widget build(BuildContext context) {
    final note = entry.note?.trim() ?? '';
    final cat = state.categories
        .where((c) => c.id == entry.categoryId)
        .firstOrNull;
    final title = note.isNotEmpty ? note : cat?.name ?? entry.incomeSource;
    return Padding(
      padding: const EdgeInsets.only(top: KSpace.s4, bottom: KSpace.s2),
      child: Column(
        children: [
          Text(
            formatInr(entry.amount),
            style: KText.amountLg.copyWith(
              color: KColors.ink.resolveFrom(context),
            ),
          ),
          if (title != null)
            Text(
              title,
              style: KText.subhead.copyWith(
                color: KColors.ink2.resolveFrom(context),
              ),
            ),
        ],
      ),
    );
  }
}

class _Form extends StatefulWidget {
  const new({required this.state});

  final EditEntryState state;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final _amount = TextEditingController(text: widget.state.amountText);
  late final _note = TextEditingController(text: widget.state.draft?.note);

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Widget _field(
    TextEditingController controller,
    ValueChanged<String> onChanged, {
    String? placeholder,
    String? prefix,
    bool numeric = false,
    bool invalid = false,
  }) {
    final field = CupertinoTextField(
      controller: controller,
      placeholder: placeholder,
      maxLength: numeric ? null : 200,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      textAlign: TextAlign.right,
      decoration: null,
      padding: EdgeInsets.zero,
      style: KText.body.copyWith(
        color: (invalid ? KColors.negative : KColors.ink).resolveFrom(context),
      ),
      placeholderStyle: KText.body.copyWith(
        color: KColors.ink3.resolveFrom(context),
      ),
      onChanged: onChanged,
    );
    if (prefix == null) return field;
    // The field is right-aligned and fills the row, so a prefix inside it
    // would sit far from the value; size the field to its text instead.
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: KSpace.s1,
      children: [
        Text(
          prefix,
          style: KText.body.copyWith(color: KColors.ink2.resolveFrom(context)),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: KSpace.s6),
          child: IntrinsicWidth(child: field),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final cubit = context.read<EditEntryCubit>();
    final e = s.draft!;
    final income = e.kind == Kind.income;
    final cat = s.categories.where((c) => c.id == e.categoryId).firstOrNull;
    return KFormList(
      header: 'Details',
      children: [
        KFormRow(
          label: 'Amount',
          trailing: _field(
            _amount,
            cubit.setAmountText,
            prefix: '₹',
            numeric: true,
            invalid: !s.amountValid,
          ),
        ),
        KFormRow(
          label: income ? 'Source' : 'Category',
          value: income ? e.incomeSource : cat?.shortName,
          chevron: true,
          onTap: () => unawaited(_chooseCategory(context, e)),
        ),
        KFormRow(
          label: 'Date',
          value: dayHeading(e.occurredOn, s.today ?? e.occurredOn),
          chevron: true,
          onTap: () => unawaited(_chooseDate(context, e)),
        ),
        KFormRow(
          label: income ? 'Received by' : 'Who paid',
          value: s.names.name(e.payer),
          trailing: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: KSpace.s2,
            children: [
              payerBadge(e.payer, s.names),
              Flexible(
                child: Text(
                  s.names.name(e.payer),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KText.body.copyWith(
                    color: KColors.ink2.resolveFrom(context),
                  ),
                ),
              ),
            ],
          ),
          chevron: true,
          onTap: () => unawaited(_choosePayer(context)),
        ),
        if (!income) ...[
          KFormRow(
            label: 'For',
            value: e.split == Split.both ? 'Both' : 'Just me',
            chevron: true,
            onTap: () => unawaited(_chooseSplit(context)),
          ),
          KFormRow(
            label: 'Paid with',
            value: e.paymentMode,
            chevron: true,
            onTap: () => unawaited(_chooseMode(context, e)),
          ),
        ],
        KFormRow(
          label: 'Note',
          trailing: _field(_note, cubit.setNote, placeholder: 'Add a note'),
        ),
      ],
    );
  }

  Future<void> _chooseCategory(BuildContext context, Entry e) async {
    final cubit = context.read<EditEntryCubit>();
    if (e.kind == Kind.income) {
      final source = await showKActionSheet<String>(
        context,
        title: 'Source',
        actions: [
          for (final src in kIncomeSources)
            KActionSheetAction(label: src, value: src),
        ],
      );
      if (source != null) cubit.setSource(source);
      return;
    }
    final c = await showCategoryPicker(
      context,
      repository: getIt<CategoriesRepository>(),
      selectedId: e.categoryId,
    );
    if (c != null) cubit.setCategory(c);
  }

  Future<void> _chooseDate(BuildContext context, Entry e) async {
    final cubit = context.read<EditEntryCubit>();
    final d = await showKDatePicker(context, initial: e.occurredOn);
    if (d != null) cubit.setDate(d);
  }

  Future<void> _choosePayer(BuildContext context) async {
    final cubit = context.read<EditEntryCubit>();
    final names = widget.state.names;
    final p = await showKActionSheet<Payer>(
      context,
      title: 'Who paid',
      actions: [
        for (final p in Payer.values)
          KActionSheetAction(label: names.name(p), value: p),
      ],
    );
    if (p != null) cubit.setPayer(p);
  }

  Future<void> _chooseSplit(BuildContext context) async {
    final cubit = context.read<EditEntryCubit>();
    final v = await showKActionSheet<Split>(
      context,
      title: 'Who is it for',
      actions: const [
        KActionSheetAction(label: 'For both', value: Split.both),
        KActionSheetAction(label: 'Just for me', value: Split.self),
      ],
    );
    if (v != null) cubit.setSplit(v);
  }

  Future<void> _chooseMode(BuildContext context, Entry e) async {
    final cubit = context.read<EditEntryCubit>();
    final modes = [
      if (e.paymentMode != null && !kPaymentModes.contains(e.paymentMode))
        e.paymentMode!,
      ...kPaymentModes,
    ];
    final m = await showKActionSheet<String>(
      context,
      title: 'Paid with',
      actions: [for (final m in modes) KActionSheetAction(label: m, value: m)],
    );
    if (m != null) cubit.setPaymentMode(m);
  }
}
