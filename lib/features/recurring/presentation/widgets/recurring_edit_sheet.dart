import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_action_sheet.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_form_row.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/money/amount_parser.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/result/result.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/presentation/widgets/entry_row.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';
import 'package:kharcha/features/recurring/presentation/cubit/recurring_cubit.dart';
import 'package:kharcha/features/recurring/presentation/cubit/recurring_state.dart';

/// The editor at `/recurring/:id`: what future entries of one rule look
/// like. Entries already added are not touched.
class RecurringEditSheet extends StatelessWidget {
  /// Creates the editor for rule [id].
  const new({required this.id, super.key});

  /// Rule to edit.
  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RecurringCubit>()..start(),
      child: _EditView(id: id),
    );
  }
}

class _EditView extends StatefulWidget {
  const new({required this.id});

  final String id;

  @override
  State<_EditView> createState() => _EditViewState();
}

class _EditViewState extends State<_EditView> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  RecurringRule? _draft;
  String? _loaded;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _load(RecurringRule rule) {
    if (_loaded == rule.id) return;
    _loaded = rule.id;
    _draft = rule;
    final p = rule.template.amount.value;
    _amount.text = p % 100 == 0
        ? '${p ~/ 100}'
        : '${p ~/ 100}.${(p % 100).toString().padLeft(2, '0')}';
    _note.text = rule.template.note ?? '';
  }

  void _set(RecurringRule Function(RecurringRule) change) =>
      setState(() => _draft = change(_draft!));

  bool get _valid {
    final r = parseAmount(_amount.text);
    return r is Ok<Paise>;
  }

  Future<void> _save(BuildContext context) async {
    final amount = parseAmount(_amount.text);
    final d = _draft;
    if (d == null || amount is! Ok<Paise>) return;
    final note = _note.text.trim();
    final ok = await context.read<RecurringCubit>().save(
      d.copyWith.template(
        amount: amount.value,
        note: note.isEmpty ? null : note,
      ),
    );
    if (ok && context.mounted) context.pop();
  }

  Future<void> _choosePayer(RecurringState s) async {
    final p = await showKActionSheet<Payer>(
      context,
      title: _draft!.template.kind == Kind.income ? 'Received by' : 'Paid by',
      actions: [
        for (final p in Payer.values)
          KActionSheetAction(label: s.names.name(p), value: p),
      ],
    );
    if (p != null) _set((r) => r.copyWith.template(payer: p));
  }

  Widget _field(
    TextEditingController c, {
    required bool numeric,
    String? placeholder,
    String? prefix,
  }) {
    final field = CupertinoTextField(
      controller: c,
      placeholder: placeholder,
      maxLength: numeric ? null : 200,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      textAlign: TextAlign.right,
      decoration: null,
      padding: EdgeInsets.zero,
      style: KText.body.copyWith(
        color: (numeric && !_valid ? KColors.negative : KColors.ink)
            .resolveFrom(context),
      ),
      placeholderStyle: KText.body.copyWith(
        color: KColors.ink3.resolveFrom(context),
      ),
      onChanged: (_) => setState(() {}),
    );
    if (prefix == null) return field;
    // Shrinks rather than overflows at large text.
    return Align(
      alignment: Alignment.centerRight,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: KSpace.s1,
          children: [
            Text(
              prefix,
              style: KText.body.copyWith(
                color: KColors.ink2.resolveFrom(context),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: KSpace.s6),
              child: IntrinsicWidth(child: field),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: KColors.bg.resolveFrom(context),
      child: BlocConsumer<RecurringCubit, RecurringState>(
        listenWhen: (a, b) =>
            b.loaded && !b.rules.any((r) => r.id == widget.id),
        // Deleted meanwhile: nothing left to edit.
        listener: (context, s) => context.pop(),
        builder: (context, s) {
          final stored = s.rules.where((r) => r.id == widget.id).firstOrNull;
          if (stored == null) return const SizedBox.shrink();
          _load(stored);
          final d = _draft!;
          final dirty =
              d != stored ||
              _amount.text.trim() != _amountText(stored) ||
              _note.text.trim() != (stored.template.note ?? '');
          return ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + KSpace.s8,
            ),
            children: [
              KNavBar(
                large: false,
                title: 'Edit recurring',
                leading: KGlassPill(
                  label: 'Cancel',
                  onPressed: () => context.pop(),
                ),
                trailing: KGlassPill(
                  label: 'Save',
                  tinted: true,
                  onPressed: dirty && _valid
                      ? () => unawaited(_save(context))
                      : null,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
                child: KFormList(
                  header: 'Every month',
                  footer:
                      'Changes apply to entries added from now on, not to '
                      'ones already added.',
                  children: [
                    KFormRow(
                      label: 'Amount',
                      trailing: _field(_amount, numeric: true, prefix: '₹'),
                    ),
                    _DayRow(
                      day: d.dayOfMonth,
                      onChanged: (v) => _set((r) => r.copyWith(dayOfMonth: v)),
                    ),
                    KFormRow(
                      label: d.template.kind == Kind.income
                          ? 'Received by'
                          : 'Paid by',
                      // Shrinks rather than overflows at large text.
                      trailing: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: KSpace.s2,
                            children: [
                              payerBadge(d.template.payer, s.names),
                              Text(
                                s.names.name(d.template.payer),
                                maxLines: 1,
                                style: KText.body.copyWith(
                                  color: KColors.ink2.resolveFrom(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      chevron: true,
                      onTap: () => unawaited(_choosePayer(s)),
                    ),
                    KFormRow(
                      label: 'Note',
                      trailing: _field(
                        _note,
                        numeric: false,
                        placeholder: 'Add a note',
                      ),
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

  String _amountText(RecurringRule r) {
    final p = r.template.amount.value;
    return p % 100 == 0
        ? '${p ~/ 100}'
        : '${p ~/ 100}.${(p % 100).toString().padLeft(2, '0')}';
  }
}

/// "Day  ‹ 10th ›": 1 to 28, so every month has it.
class _DayRow extends StatelessWidget {
  const new({required this.day, required this.onChanged});

  final int day;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget step(KIcons icon, String label, int to, {required bool enabled}) {
      return Semantics(
        button: true,
        enabled: enabled,
        label: label,
        excludeSemantics: true,
        onTap: enabled ? () => onChanged(to) : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? () => onChanged(to) : null,
          child: SizedBox.square(
            dimension: KSize.tap,
            child: Center(
              child: KIcon(
                icon,
                color: enabled ? KColors.accent : KColors.ink3,
              ),
            ),
          ),
        ),
      );
    }

    return KFormRow(
      label: 'Day',
      // Shrinks rather than overflows at large text.
      trailing: Align(
        alignment: Alignment.centerRight,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              step(
                KIcons.chevronLeft,
                'Earlier day',
                day - 1,
                enabled: day > 1,
              ),
              Semantics(
                label: 'Day ${ordinal(day)}',
                excludeSemantics: true,
                child: Text(
                  ordinal(day),
                  style: KText.body.copyWith(
                    color: KColors.ink.resolveFrom(context),
                  ),
                ),
              ),
              step(
                KIcons.chevronRight,
                'Later day',
                day + 1,
                enabled: day < 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
