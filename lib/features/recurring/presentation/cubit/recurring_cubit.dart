import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/core/time/day_ticker.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';
import 'package:kharcha/features/household/domain/profile.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';
import 'package:kharcha/features/recurring/domain/use_cases/occurrences.dart';
import 'package:kharcha/features/recurring/presentation/cubit/recurring_state.dart';

/// Recurring rules: the list, and what a row can do. Call [start] once.
@injectable
class RecurringCubit extends Cubit<RecurringState> {
  /// Creates the cubit.
  new(
    this._rules,
    this._categories,
    this._profiles,
    this._entries,
    this._ids,
    this._toasts,
    this._clock,
    this._days,
  ) : super(const RecurringState());

  final RecurringRepository _rules;
  final CategoriesRepository _categories;
  final ProfileRepository _profiles;
  final EntriesRepository _entries;
  final IdGenerator _ids;
  final ToastCubit _toasts;
  final Clock _clock;
  final DayTicker _days;

  List<RecurringRule>? _ruleList;
  List<Category>? _cats;
  Profile? _profile;
  StreamSubscription<List<RecurringRule>>? _rulesSub;
  StreamSubscription<List<Category>>? _catsSub;
  StreamSubscription<Profile>? _profileSub;
  StreamSubscription<void>? _daySub;

  /// Starts watching. A second call restarts cleanly.
  void start() {
    unawaited(_rulesSub?.cancel());
    unawaited(_catsSub?.cancel());
    unawaited(_profileSub?.cancel());
    unawaited(_daySub?.cancel());
    _daySub = _days.stream.listen((_) => _publish());
    _rulesSub = _rules.watchAll().listen((r) {
      _ruleList = r;
      _publish();
    });
    _catsSub = _categories.watchAll(includeDeleted: true).listen((c) {
      _cats = c;
      _publish();
    });
    _profileSub = _profiles.watch().listen((p) {
      _profile = p;
      _publish();
    });
  }

  void _publish() {
    final rules = _ruleList;
    final cats = _cats;
    final profile = _profile;
    if (rules == null || cats == null || profile == null) return;
    emit(
      state.copyWith(
        loaded: true,
        today: dateOnly(_clock.now()),
        rules: rules,
        categories: cats,
        names: PayerNames.fromProfile(profile),
      ),
    );
  }

  RecurringRule? _live(String id) =>
      state.rules.where((r) => r.id == id).firstOrNull;

  Future<bool> _write(Future<void> Function() action, String failure) async {
    try {
      await action();
      return true;
    } on Object {
      _toasts.show(Toast(message: failure, kind: ToastKind.failed));
      return false;
    }
  }

  /// Writes an edited [rule]. False, with a toast, if the write failed.
  Future<bool> save(RecurringRule rule) => _write(
    () => _rules.upsert(rule),
    'Couldn’t save the recurring entry. Try again.',
  );

  /// Month [skipNext] would skip for [rule]: the month of its next entry.
  MonthKey? skipTarget(RecurringRule rule) {
    final today = state.today;
    final d = today == null ? null : nextDue(rule, today);
    return d == null ? null : MonthKey.fromDate(d);
  }

  /// Skips the month of [rule]'s next entry and offers Undo.
  Future<void> skipNext(RecurringRule rule) async {
    final month = skipTarget(rule);
    if (month == null) return;
    final ok = await _write(
      () => _rules.upsert(
        rule.copyWith(skippedMonths: [...rule.skippedMonths, month]),
      ),
      'Couldn’t skip. Try again.',
    );
    if (!ok) return;
    _toasts.show(
      Toast(
        message:
            'Skipping ${DateFormat.MMMM().format(month.firstDay)} for '
            '${state.titleOf(rule)}',
        actionLabel: 'Undo',
        onAction: () async {
          final now = _live(rule.id);
          if (now == null) return;
          await _rules.upsert(
            now.copyWith(
              skippedMonths: [
                for (final m in now.skippedMonths)
                  if (m != month) m,
              ],
            ),
          );
        },
      ),
    );
  }

  /// Pauses a running rule, or resumes a paused one.
  ///
  /// Resuming does not catch up: months that came due while it was paused
  /// and have no entry row at all (a deleted one counts as a row: it is never
  /// recreated anyway) are added to the skipped months first, so only future
  /// months generate.
  Future<void> togglePause(RecurringRule rule) async {
    if (!rule.paused) {
      await _write(
        () => _rules.upsert(rule.copyWith(paused: true)),
        'Couldn’t pause. Try again.',
      );
      return;
    }
    final today = _clock.now();
    final missed = <MonthKey>[];
    for (final m in dueMonths(rule.copyWith(paused: false), today)) {
      if (!await _entries.exists(_ids.recurringId(rule.id, m))) {
        missed.add(m);
      }
    }
    await _write(
      () => _rules.upsert(
        rule.copyWith(
          paused: false,
          skippedMonths: [...rule.skippedMonths, ...missed],
        ),
      ),
      'Couldn’t resume. Try again.',
    );
  }

  /// Deletes [rule] (the entries it added stay) and offers Undo.
  Future<void> delete(RecurringRule rule) async {
    final ok = await _write(
      () => _rules.softDelete(rule.id),
      'Couldn’t delete. Try again.',
    );
    if (!ok) return;
    _toasts.show(
      Toast(
        message: 'Deleted ${state.titleOf(rule)}',
        actionLabel: 'Undo',
        onAction: () => _rules.restore(rule.id),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _rulesSub?.cancel();
    await _catsSub?.cancel();
    await _profileSub?.cancel();
    await _daySub?.cancel();
    await super.close();
  }
}
