import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/budgets/domain/use_cases/budget_lines.dart';
import 'package:kharcha/features/budgets/domain/use_cases/compute_month_summary.dart';
import 'package:kharcha/features/budgets/domain/use_cases/pick_banner.dart';
import 'package:kharcha/features/budgets/domain/use_cases/top_budgets.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/home/presentation/cubit/home_state.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';
import 'package:kharcha/features/household/domain/profile.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';

// Rows listed for a past month, which has no "today".
const _latestCount = 3;

/// Home: the month summary, top budgets and recent entries, all from
/// repository streams. Call [start] once.
@injectable
class HomeCubit extends Cubit<HomeState> {
  /// Creates the cubit.
  new(this._entries, this._categories, this._profiles, this._clock)
    : super(const HomeState.loading());

  final EntriesRepository _entries;
  final CategoriesRepository _categories;
  final ProfileRepository _profiles;
  final Clock _clock;

  late MonthKey _month;
  List<Entry>? _monthEntries;
  List<Category>? _cats;
  Profile? _profile;
  StreamSubscription<List<Entry>>? _entriesSub;
  StreamSubscription<List<Category>>? _catsSub;
  StreamSubscription<Profile>? _profileSub;

  /// Starts watching the current month. A second call restarts cleanly: the
  /// first call's streams are cancelled, not doubled.
  // ponytail: the month is fixed at start; a phone left open past midnight on
  // the last day keeps showing the old month. Re-read the clock on resume in
  // M2.
  void start() {
    unawaited(_catsSub?.cancel());
    unawaited(_profileSub?.cancel());
    _month = MonthKey.fromDate(_clock.now());
    _catsSub = _categories.watchAll(includeDeleted: true).listen((c) {
      _cats = c;
      _publish();
    });
    _profileSub = _profiles.watch().listen((p) {
      _profile = p;
      _publish();
    });
    _watchMonth();
  }

  /// Shows the month before the one on screen.
  void previousMonth() {
    _month = _month.previous;
    _watchMonth();
  }

  /// Shows the month after the one on screen, never past the current one.
  void nextMonth() {
    if (_month.isCurrent(_clock.now())) return;
    _month = _month.next;
    _watchMonth();
  }

  void _watchMonth() {
    unawaited(_entriesSub?.cancel());
    _monthEntries = null;
    _entriesSub = _entries.watchMonth(_month).listen((e) {
      _monthEntries = e;
      _publish();
    });
  }

  void _publish() {
    final entries = _monthEntries;
    final cats = _cats;
    final profile = _profile;
    if (entries == null || cats == null || profile == null) return;
    final today = dateOnly(_clock.now());
    final summary = computeMonthSummary(
      monthEntries: entries,
      cats: cats,
      today: today,
      month: _month,
    );
    emit(
      HomeState.ready(
        month: _month,
        today: today,
        summary: summary,
        budget: summary.spent + summary.left,
        budgets: topBudgets(monthEntries: entries, cats: cats),
        banner: pickBanner(
          lines: budgetLines(monthEntries: entries, cats: cats),
          summary: summary,
          budget: summary.spent + summary.left,
          daysLeft: daysLeftIn(_month, today),
        ),
        recent: _month.isCurrent(today)
            ? entries.where((e) => e.occurredOn == today).toList()
            : entries.take(_latestCount).toList(),
        categories: cats,
        names: PayerNames.fromProfile(profile),
        isEmpty: entries.isEmpty,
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
