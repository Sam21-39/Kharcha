import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/day_ticker.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';
import 'package:kharcha/features/household/domain/profile.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/insights/domain/insights_period.dart';
import 'package:kharcha/features/insights/domain/use_cases/insights_queries.dart';
import 'package:kharcha/features/insights/presentation/cubit/insights_state.dart';

/// Insights for the current week, month or year. Call [start] once.
// ponytail: always now, like Budgets; no paging to earlier periods.
@injectable
class InsightsCubit extends Cubit<InsightsState> {
  /// Creates the cubit.
  new(this._entries, this._categories, this._profiles, this._clock, this._days)
    : super(const InsightsState());

  final EntriesRepository _entries;
  final CategoriesRepository _categories;
  final ProfileRepository _profiles;
  final Clock _clock;
  final DayTicker _days;

  List<Entry>? _all;
  List<Category>? _cats;
  Profile? _profile;
  StreamSubscription<List<Entry>>? _entriesSub;
  StreamSubscription<List<Category>>? _catsSub;
  StreamSubscription<Profile>? _profileSub;
  StreamSubscription<void>? _daySub;

  /// Starts watching. A second call restarts cleanly.
  void start() {
    unawaited(_entriesSub?.cancel());
    unawaited(_catsSub?.cancel());
    unawaited(_profileSub?.cancel());
    unawaited(_daySub?.cancel());
    _daySub = _days.stream.listen((_) => _publish());
    _entriesSub = _entries.watchAll().listen((e) {
      _all = e;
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

  /// Switches to [period].
  void setPeriod(InsightsPeriod period) {
    if (period == state.period) return;
    emit(state.copyWith(period: period));
    _publish();
  }

  void _publish() {
    final all = _all;
    final cats = _cats;
    final profile = _profile;
    if (all == null || cats == null || profile == null) return;
    final now = _clock.now();
    final month = MonthKey.fromDate(now);
    final range = periodRange(state.period, now);
    final spend = spendIn(all, cats, range);
    emit(
      state.copyWith(
        loaded: true,
        month: month,
        range: range,
        total: spend.map((e) => e.amount).sum,
        breakdown: categoryBreakdown(spend, cats),
        trend: incomeVsSpent(all, cats, month),
        whoPaid: whoPaid(spend),
        names: PayerNames.fromProfile(profile),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _entriesSub?.cancel();
    await _catsSub?.cancel();
    await _profileSub?.cancel();
    await _daySub?.cancel();
    await super.close();
  }
}
