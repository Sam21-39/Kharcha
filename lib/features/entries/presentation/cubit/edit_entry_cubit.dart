import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/money/amount_parser.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/result/failure.dart';
import 'package:kharcha/core/result/result.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/domain/split.dart';
import 'package:kharcha/features/entries/presentation/cubit/edit_entry_state.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/recurring/domain/use_cases/generate_recurring.dart';
import 'package:kharcha/features/recurring/domain/use_cases/occurrences.dart';

/// Edits one entry: keeps a draft, knows when it differs from the stored
/// entry, saves it, or deletes it with an Undo toast.
@injectable
class EditEntryCubit extends Cubit<EditEntryState> {
  /// Creates the cubit for entry [_id]. Call [load] once.
  new(
    @factoryParam this._id,
    this._entries,
    this._categories,
    this._profiles,
    this._toasts,
    this._clock,
    this._recurring,
    this._ids,
    this._generate,
  ) : super(const EditEntryState());

  final String _id;
  final EntriesRepository _entries;
  final CategoriesRepository _categories;
  final ProfileRepository _profiles;
  final ToastCubit _toasts;
  final Clock _clock;
  final RecurringRepository _recurring;
  final IdGenerator _ids;
  final GenerateRecurring _generate;

  /// Reads the entry, categories and names. A read error shows a toast and
  /// ends in [EditEntryStatus.notFound], which closes the page.
  Future<void> load() async {
    try {
      final entry = await _entries.watchById(_id).first;
      if (isClosed) return;
      if (entry == null) {
        emit(state.copyWith(status: EditEntryStatus.notFound));
        return;
      }
      final cats = await _categories.watchAll(includeDeleted: true).first;
      final profile = await _profiles.ensureProfile();
      // A link to a deleted rule counts as no rule: the toggle shows off.
      final ruleId = entry.recurringRuleId == null
          ? null
          : (await _recurring.watchAll().first)
                .where((r) => r.id == entry.recurringRuleId)
                .firstOrNull
                ?.id;
      if (isClosed) return;
      emit(
        state.copyWith(
          status: EditEntryStatus.ready,
          ruleId: ruleId,
          repeat: ruleId != null,
          today: dateOnly(_clock.now()),
          original: entry,
          draft: entry,
          amountText: _plain(entry.amount),
          names: PayerNames.fromProfile(profile),
          categories: cats,
        ),
      );
    } on Object {
      _toasts.show(
        Toast(message: 'Couldn’t open this entry.', kind: ToastKind.failed),
      );
      if (!isClosed) emit(state.copyWith(status: EditEntryStatus.notFound));
    }
  }

  // "850" or "850.5": what the field shows for [p].
  static String _plain(Paise p) {
    final rupees = p.value ~/ 100;
    final paise = p.value % 100;
    return paise == 0
        ? '$rupees'
        : '$rupees.${paise.toString().padLeft(2, '0')}';
  }

  /// Amount field changed. An unreadable amount keeps the last good one in
  /// the draft and blocks Save.
  void setAmountText(String text) {
    final d = state.draft;
    if (d == null) return;
    final parsed = parseAmount(text);
    _update(
      amountText: text,
      draft: parsed is Ok<Paise> ? d.copyWith(amount: parsed.value) : d,
    );
  }

  /// Chooses an expense category.
  void setCategory(Category c) => _edit((d) => d.copyWith(categoryId: c.id));

  /// Chooses an income source.
  void setSource(String source) =>
      _edit((d) => d.copyWith(incomeSource: source));

  /// Changes the date; the time of day is ignored.
  void setDate(DateTime date) =>
      _edit((d) => d.copyWith(occurredOn: dateOnly(date)));

  /// Changes who paid.
  void setPayer(Payer payer) => _edit((d) => d.copyWith(payer: payer));

  /// Changes for both / just for me.
  void setSplit(Split split) => _edit((d) => d.copyWith(split: split));

  /// Changes the payment mode.
  void setPaymentMode(String mode) =>
      _edit((d) => d.copyWith(paymentMode: mode));

  /// Changes the note.
  void setNote(String note) => _edit((d) => d.copyWith(note: note));

  /// Flips the repeat toggle. Nothing is written until Save: on makes a rule
  /// that adds this entry's copy every month from next month (or brings back
  /// the rule the entry still links to); off deletes the entry's rule, so no
  /// more are added (the ones already added stay, and the link stays too).
  void setRepeat({required bool repeat}) {
    final d = state.draft;
    if (d != null) _update(draft: d, repeat: repeat);
  }

  void _edit(Entry Function(Entry) change) {
    final d = state.draft;
    if (d != null) _update(draft: change(d));
  }

  void _update({required Entry draft, String? amountText, bool? repeat}) {
    final original = state.original;
    final text = amountText ?? state.amountText;
    final on = repeat ?? state.repeat;
    // An unreadable amount counts as a change: the field no longer holds it.
    final dirty =
        original != null &&
        (normalizeEntry(draft) != normalizeEntry(original) ||
            parseAmount(text) is Err ||
            on != (state.ruleId != null));
    emit(
      state.copyWith(draft: draft, amountText: text, repeat: on, dirty: dirty),
    );
  }

  /// Writes the draft. An entry deleted meanwhile (say, by an Undo timeout
  /// elsewhere) ends in [EditEntryStatus.notFound] rather than a retry loop.
  Future<void> save() async {
    final draft = state.draft;
    if (draft == null || draft.kind == Kind.transfer || !state.canSave) return;
    emit(state.copyWith(status: EditEntryStatus.saving));
    var failure = true;
    var gone = false;
    final ruleId = state.ruleId;
    // The rule this save turns on, new or brought back; turned off again if
    // the entry does not save.
    String? turnedOn;
    try {
      var entry = normalizeEntry(draft);
      if (state.repeat && ruleId == null) {
        // An entry that was repeating once links to its old rule: bring that
        // one back, so its months keep their ids and nothing is added twice.
        final old = state.original?.recurringRuleId;
        if (old != null) {
          await _recurring.restore(old);
          // Nothing to bring back if that rule never existed here.
          final back = (await _recurring.watchAll().first).any(
            (r) => r.id == old,
          );
          if (back) turnedOn = old;
        }
        if (turnedOn == null) {
          // A new rule starts after this entry's month and the current one:
          // earlier months are not back-filled.
          final from = MonthKey.fromDate(entry.occurredOn);
          final now = MonthKey.fromDate(_clock.now());
          final created = ruleFromEntry(entry, _ids.newId()).copyWith(
            startsOn: (from.compareTo(now) > 0 ? from : now).next.firstDay,
          );
          entry = entry.copyWith(recurringRuleId: created.id);
          turnedOn = created.id;
          await _recurring.upsert(created);
        }
      }
      final result = await _entries.update(entry);
      switch (result) {
        case Ok():
          failure = false;
        case Err(failure: NotFoundFailure()):
          gone = true;
        case Err():
          break;
      }
    } on Object {
      // Treated like an Err: toast below, form stays editable.
    }
    if (failure && turnedOn != null) {
      try {
        await _recurring.softDelete(turnedOn);
      } on Object {
        // Still failing; the rule surfaces on the Recurring page.
      }
    } else if (!failure) {
      // The entry is saved; a failure here must not look like a failed save.
      try {
        if (!state.repeat && ruleId != null) {
          await _recurring.softDelete(ruleId);
        }
        if (turnedOn != null) await _generate();
      } on Object {
        // Retried on the next launch, resume or midnight.
      }
    }
    if (isClosed) return;
    if (!failure) {
      emit(state.copyWith(status: EditEntryStatus.saved, dirty: false));
    } else if (gone) {
      _toasts.show(
        Toast(message: 'This entry was deleted', kind: ToastKind.failed),
      );
      emit(state.copyWith(status: EditEntryStatus.notFound));
    } else {
      _toasts.show(
        Toast(message: 'Couldn’t save. Try again.', kind: ToastKind.failed),
      );
      emit(state.copyWith(status: EditEntryStatus.ready));
    }
  }

  /// Deletes the entry (soft) and offers Undo, which brings back the same id.
  /// A second call while one runs, or after it finished, does nothing.
  Future<void> delete() async {
    final entry = state.original;
    if (entry == null || state.status != EditEntryStatus.ready) return;
    emit(state.copyWith(status: EditEntryStatus.deleting));
    try {
      await _entries.softDelete(_id);
    } on Object {
      _toasts.show(
        Toast(message: 'Couldn’t delete. Try again.', kind: ToastKind.failed),
      );
      if (!isClosed) emit(state.copyWith(status: EditEntryStatus.ready));
      return;
    }
    final note = entry.note?.trim() ?? '';
    _toasts.show(
      Toast(
        message:
            'Deleted ${formatInr(entry.amount)}'
            '${note.isEmpty ? '' : ' $note'}',
        actionLabel: 'Undo',
        onAction: () => _entries.restore(_id),
      ),
    );
    if (!isClosed) emit(state.copyWith(status: EditEntryStatus.deleted));
  }
}
