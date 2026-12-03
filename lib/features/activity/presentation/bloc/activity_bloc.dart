import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/activity/presentation/bloc/activity_event.dart';
import 'package:kharcha/features/activity/presentation/bloc/activity_state.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/entry_source.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';

const _debounce = Duration(milliseconds: 300);

/// Activity: every entry, filtered, searched and grouped by day, from
/// repository streams. Search text is applied after 300 ms of quiet; a newer
/// keystroke cancels the wait (`restartable`).
@injectable
class ActivityBloc extends Bloc<ActivityEvent, ActivityState> {
  /// Creates the bloc. Dispatch [ActivityStarted] to begin.
  new(
    this._entries,
    this._categories,
    this._profiles,
    this._ids,
    this._clock,
    this._toasts,
  ) : super(ActivityState(today: dateOnly(_clock.now()))) {
    on<ActivityStarted>(_onStarted);
    on<ActivityQueryChanged>((e, emit) async {
      await Future<void>.delayed(_debounce);
      emit(state.copyWith(query: e.query.trim()));
    }, transformer: restartable());
    on<ActivityFilterChanged>(
      (e, emit) => emit(state.copyWith(filter: e.filter)),
    );
    on<ActivityEntryDeleted>(_onDeleted);
    on<ActivityEntryDuplicated>(_onDuplicated);
  }

  final EntriesRepository _entries;
  final CategoriesRepository _categories;
  final ProfileRepository _profiles;
  final IdGenerator _ids;
  final Clock _clock;
  final ToastCubit _toasts;

  Future<void> _onStarted(ActivityStarted event, Emitter<ActivityState> emit) {
    return Future.wait([
      emit.forEach(
        _entries.watchAll(),
        onData: (list) => state.copyWith(
          entries: list,
          loaded: true,
          today: dateOnly(_clock.now()),
        ),
      ),
      emit.forEach(
        _categories.watchAll(includeDeleted: true),
        onData: (list) => state.copyWith(categories: list),
      ),
      emit.forEach(
        _profiles.watch(),
        onData: (p) => state.copyWith(names: PayerNames.fromProfile(p)),
      ),
    ]);
  }

  String _what(Entry e) {
    final note = e.note?.trim() ?? '';
    return note.isEmpty ? formatInr(e.amount) : '${formatInr(e.amount)} $note';
  }

  Future<void> _onDeleted(
    ActivityEntryDeleted event,
    Emitter<ActivityState> emit,
  ) async {
    final id = event.entry.id;
    await _entries.softDelete(id);
    _toasts.show(
      Toast(
        message: 'Deleted ${_what(event.entry)}',
        actionLabel: 'Undo',
        onAction: () => _entries.restore(id),
      ),
    );
  }

  Future<void> _onDuplicated(
    ActivityEntryDuplicated event,
    Emitter<ActivityState> emit,
  ) async {
    if (event.entry.kind == Kind.transfer) return;
    final copy = event.entry.copyWith(
      id: _ids.newId(),
      occurredOn: dateOnly(_clock.now()),
      recurringRuleId: null,
      // A new entry made by hand, whatever the original came from. The writer
      // stamps a fresh modified time; the sheet row key is not copied (the
      // domain entry does not carry it).
      source: EntrySource.app,
      clientModifiedAt: null,
    );
    await _entries.create(copy);
    _toasts.show(
      Toast(
        message: 'Duplicated ${_what(event.entry)}',
        actionLabel: 'Undo',
        onAction: () => _entries.softDelete(copy.id),
      ),
    );
  }
}
