import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/split.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_event.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_state.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/recurring/domain/use_cases/generate_recurring.dart';
import 'package:kharcha/features/recurring/domain/use_cases/occurrences.dart';

// Nine digits is ₹99,99,99,999, far past anything a household spends, and
// keeps the paise value inside 53 bits.
const _maxDigits = 9;

/// State of the add sheet: keypad input, choices, and the save.
///
/// Save is `droppable`: a second tap while a write runs is ignored, so two
/// fast taps make one entry.
@injectable
class AddEntryBloc extends Bloc<AddEntryEvent, AddEntryState> {
  /// Creates the bloc. Dispatch [AddEntryStarted] to load the defaults.
  new(
    this._entries,
    this._categories,
    this._profiles,
    this._ids,
    Clock clock,
    this._toasts,
    this._recurring,
    this._generate,
  ) : super(
        AddEntryState(
          today: dateOnly(clock.now()),
          date: dateOnly(clock.now()),
        ),
      ) {
    on<AddEntryStarted>(_onStarted);
    on<AddEntryDigit>(_onDigit);
    on<AddEntryBackspace>(
      (_, emit) => emit(
        state.copyWith(
          digits: state.digits.isEmpty
              ? ''
              : state.digits.substring(0, state.digits.length - 1),
        ),
      ),
    );
    on<AddEntryKindChanged>((e, emit) => emit(state.copyWith(kind: e.kind)));
    on<AddEntryCategoryChosen>(
      (e, emit) => emit(state.copyWith(category: e.category)),
    );
    on<AddEntrySourceChosen>(
      (e, emit) => emit(state.copyWith(incomeSource: e.source)),
    );
    on<AddEntryPayerChanged>((e, emit) => emit(state.copyWith(payer: e.payer)));
    on<AddEntrySplitChanged>((e, emit) => emit(state.copyWith(split: e.split)));
    on<AddEntryPaymentModeChanged>(
      (e, emit) => emit(state.copyWith(paymentMode: e.mode)),
    );
    on<AddEntryDateChanged>(
      (e, emit) => emit(state.copyWith(date: dateOnly(e.date))),
    );
    on<AddEntryNoteChanged>((e, emit) => emit(state.copyWith(note: e.note)));
    on<AddEntryRepeatChanged>(
      (e, emit) => emit(state.copyWith(repeat: e.repeat)),
    );
    on<AddEntrySaved>(_onSaved, transformer: droppable());
  }

  final EntriesRepository _entries;
  final CategoriesRepository _categories;
  final ProfileRepository _profiles;
  final IdGenerator _ids;
  final ToastCubit _toasts;
  final RecurringRepository _recurring;
  final GenerateRecurring _generate;

  Future<void> _onStarted(
    AddEntryStarted event,
    Emitter<AddEntryState> emit,
  ) async {
    try {
      final profile = await _profiles.ensureProfile();
      final cats = (await _categories.watchAll().first)
          .where((c) => !c.archived)
          .toList();
      final uses = <String, int>{};
      for (final e in await _entries.watchAll().first) {
        final id = e.categoryId;
        if (e.kind == Kind.expense && id != null) {
          uses[id] = (uses[id] ?? 0) + 1;
        }
      }
      cats.sort((a, b) {
        final byUse = (uses[b.id] ?? 0) - (uses[a.id] ?? 0);
        return byUse != 0 ? byUse : a.sortOrder.compareTo(b.sortOrder);
      });
      final names = PayerNames.fromProfile(profile);
      emit(
        state.copyWith(
          kind: event.kind,
          repeat: event.repeat,
          categories: cats,
          names: names,
          payer: names.self,
          paymentMode: profile.lastPaymentMode,
        ),
      );
    } on Object {
      // Without defaults the sheet cannot save: say so and let the page close.
      _toasts.show(
        Toast(message: 'Couldn’t open. Try again.', kind: ToastKind.failed),
      );
      emit(state.copyWith(status: AddEntryStatus.failedToOpen));
    }
  }

  void _onDigit(AddEntryDigit event, Emitter<AddEntryState> emit) {
    final next = state.digits + event.digit;
    // No leading zeros, and nothing past the cap.
    if (next.replaceFirst(RegExp('^0+'), '').isEmpty && next.isNotEmpty) {
      return;
    }
    if (next.length > _maxDigits) return;
    emit(state.copyWith(digits: next));
  }

  Future<void> _onSaved(
    AddEntrySaved event,
    Emitter<AddEntryState> emit,
  ) async {
    final s = state;
    if (!s.canSave) return;
    emit(s.copyWith(status: AddEntryStatus.saving));
    try {
      final profile = await _profiles.ensureProfile();
      final expense = s.kind == Kind.expense;
      final note = s.note.trim();
      var entry = Entry(
        id: _ids.newId(),
        householdId: profile.householdId,
        kind: s.kind,
        amount: s.amount,
        occurredOn: dateOnly(s.date),
        payer: s.payer,
        categoryId: expense ? s.category?.id : null,
        incomeSource: expense ? null : s.incomeSource,
        split: expense ? s.split : Split.both,
        paymentMode: expense ? s.paymentMode : null,
        note: note.isEmpty ? null : note,
      );
      final over = expense && await _pushesOverBudget(entry, s);
      // Rule and entry commit together: no rule without its entry.
      final rule = s.repeat ? ruleFromEntry(entry, _ids.newId()) : null;
      if (rule != null) {
        entry = entry.copyWith(recurringRuleId: rule.id);
        await _entries.createWithRule(entry, rule);
      } else {
        await _entries.create(entry);
      }
      if (rule != null) {
        // Months between a back-dated entry and today, if any, show now.
        try {
          await _generate();
        } on Object {
          // Retried on the next launch, resume or midnight.
        }
      }
      if (expense && profile.lastPaymentMode != s.paymentMode) {
        // The entry is written; failing to remember the mode must not look
        // like a failed save, or a retry would write the entry twice.
        try {
          await _profiles.save(
            profile.copyWith(lastPaymentMode: s.paymentMode),
          );
        } on Object {
          // Next save asks for the mode again; nothing else is lost.
        }
      }
      _toasts.show(
        Toast(
          message: expense
              ? 'Saved ${formatInr(entry.amount)} to ${s.category!.shortName}'
              : 'Saved +${formatInr(entry.amount)} as ${s.incomeSource}',
          actionLabel: 'Undo',
          onAction: () async {
            await _entries.softDelete(entry.id);
            if (rule == null) return;
            // Rule first, so nothing new is added; then the months it filled
            // in for a back-dated entry.
            await _recurring.softDelete(rule.id);
            for (final e in await _entries.watchAll().first) {
              if (e.recurringRuleId == rule.id) await _entries.softDelete(e.id);
            }
          },
        ),
      );
      emit(s.copyWith(status: AddEntryStatus.saved, pushedOverBudget: over));
    } on Object {
      _toasts.show(
        Toast(message: 'Couldn’t save. Try again.', kind: ToastKind.failed),
      );
      emit(s.copyWith(status: AddEntryStatus.editing));
    }
  }

  /// Whether [entry] takes its category past its own monthly budget.
  Future<bool> _pushesOverBudget(Entry entry, AddEntryState s) async {
    final budget = s.category?.monthlyBudget ?? Paise.zero;
    if (budget <= Paise.zero) return false;
    final month = await _entries
        .watchMonth(MonthKey.fromDate(entry.occurredOn))
        .first;
    final before = month
        .where((e) => e.kind == Kind.expense && e.categoryId == s.category!.id)
        .map((e) => e.amount)
        .sum;
    return before <= budget && before + entry.amount > budget;
  }
}
