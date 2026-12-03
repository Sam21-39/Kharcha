import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';
import 'package:kharcha/features/household/domain/profile.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/settle_up/domain/use_cases/compute_settle_up.dart';
import 'package:kharcha/features/settle_up/presentation/cubit/settle_up_state.dart';

/// Settle up for the current month. Call [start] once.
// ponytail: always the current month, like Budgets.
@injectable
class SettleUpCubit extends Cubit<SettleUpState> {
  /// Creates the cubit.
  new(
    this._entries,
    this._categories,
    this._profiles,
    this._ids,
    this._toasts,
    this._clock,
  ) : super(const SettleUpState());

  final EntriesRepository _entries;
  final CategoriesRepository _categories;
  final ProfileRepository _profiles;
  final IdGenerator _ids;
  final ToastCubit _toasts;
  final Clock _clock;

  // Id of a transfer written but not yet seen in the month's entries. While
  // it is set, Mark as settled stays off: the balance on screen is stale.
  String? _settleId;
  List<Entry>? _monthEntries;
  List<Category>? _cats;
  Profile? _profile;
  StreamSubscription<List<Entry>>? _entriesSub;
  StreamSubscription<List<Category>>? _catsSub;
  StreamSubscription<Profile>? _profileSub;

  /// Starts watching this month. A second call restarts cleanly.
  void start() {
    unawaited(_entriesSub?.cancel());
    unawaited(_catsSub?.cancel());
    unawaited(_profileSub?.cancel());
    final month = MonthKey.fromDate(_clock.now());
    _entriesSub = _entries.watchMonth(month).listen((e) {
      _monthEntries = e;
      _publish(month);
    });
    _catsSub = _categories.watchAll(includeDeleted: true).listen((c) {
      _cats = c;
      _publish(month);
    });
    _profileSub = _profiles.watch().listen((p) {
      _profile = p;
      _publish(month);
    });
  }

  void _publish(MonthKey month) {
    final entries = _monthEntries;
    final cats = _cats;
    final profile = _profile;
    if (entries == null || cats == null || profile == null) return;
    final byId = {for (final c in cats) c.id: c};
    if (entries.any((e) => e.id == _settleId)) _settleId = null;
    emit(
      state.copyWith(
        loaded: true,
        month: month,
        settling: _settleId != null,
        names: PayerNames.fromProfile(profile),
        settle: computeSettleUp(entries),
        lines: [
          for (final e in settleEntries(entries))
            (entry: e, category: byId[e.categoryId]),
        ],
      ),
    );
  }

  /// Records the balance as a transfer from the one who owes to the one who
  /// is owed, dated today, then offers Undo, which deletes it again. Does
  /// nothing when already square or while a settle is running.
  Future<void> markSettled() async {
    final from = state.debtor;
    final to = state.creditor;
    final amount = state.settle.balance.abs();
    if (!state.loaded || from == null || to == null || state.settling) return;
    final id = _ids.newId();
    _settleId = id;
    emit(state.copyWith(settling: true));
    // The page shows [state.month]; past its last day (the app left open over
    // midnight) the transfer still belongs to that month.
    final today = dateOnly(_clock.now());
    final last = state.month!.lastDay;
    try {
      final profile = await _profiles.ensureProfile();
      await _entries.create(
        Entry(
          id: id,
          householdId: profile.householdId,
          kind: Kind.transfer,
          amount: amount,
          occurredOn: today.isAfter(last) ? last : today,
          payer: from,
          payee: to,
        ),
      );
    } on Object {
      _toasts.show(
        Toast(
          message: 'Couldn’t mark as settled. Try again.',
          kind: ToastKind.failed,
        ),
      );
      _settleId = null;
      if (!isClosed) emit(state.copyWith(settling: false));
      return;
    }
    // settling clears in _publish once the month's entries include the id.
    _toasts.show(
      Toast(
        message: 'Marked settled. ${formatInr(amount)} transfer added.',
        actionLabel: 'Undo',
        onAction: () => _entries.softDelete(id),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _entriesSub?.cancel();
    await _catsSub?.cancel();
    await _profileSub?.cancel();
    await super.close();
  }
}
