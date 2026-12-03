import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';
import 'package:kharcha/features/household/domain/profile.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';
import 'package:kharcha/features/settings/presentation/cubit/settings_state.dart';

/// Settings: the profile, three counts, and the two stored toggles. Call
/// [start] once.
@injectable
class SettingsCubit extends Cubit<SettingsState> {
  /// Creates the cubit.
  new(this._profiles, this._categories, this._recurring, this._toasts)
    : super(const SettingsState.loading());

  final ProfileRepository _profiles;
  final CategoriesRepository _categories;
  final RecurringRepository _recurring;
  final ToastCubit _toasts;

  Profile? _profile;
  List<Category>? _cats;
  List<RecurringRule>? _rules;
  StreamSubscription<Profile>? _profileSub;
  StreamSubscription<List<Category>>? _catsSub;
  StreamSubscription<List<RecurringRule>>? _rulesSub;

  /// Starts watching. A second call restarts cleanly.
  void start() {
    unawaited(_profileSub?.cancel());
    unawaited(_catsSub?.cancel());
    unawaited(_rulesSub?.cancel());
    _profileSub = _profiles.watch().listen((p) {
      _profile = p;
      _publish();
    });
    _catsSub = _categories.watchAll().listen((c) {
      _cats = c.where((c) => !c.archived).toList();
      _publish();
    });
    _rulesSub = _recurring.watchAll().listen((r) {
      _rules = r;
      _publish();
    });
  }

  void _publish() {
    final p = _profile;
    final cats = _cats;
    final rules = _rules;
    if (p == null || cats == null || rules == null) return;
    emit(
      SettingsState.ready(
        profile: p,
        budgetTotal: cats
            .where((c) => c.group != CategoryGroup.savings)
            .map((c) => c.monthlyBudget)
            .sum,
        categoryCount: cats.length,
        recurringCount: rules.length,
      ),
    );
  }

  /// Stores the Face ID lock toggle (takes effect in M5).
  Future<void> setFaceId({required bool on}) =>
      _save((p) => p.copyWith(faceIdLock: on));

  /// Stores the reminder toggle (takes effect in M5).
  Future<void> setReminder({required bool on}) =>
      _save((p) => p.copyWith(reminderEnabled: on));

  Future<void> _save(Profile Function(Profile) change) async {
    try {
      await _profiles.save(change(await _profiles.ensureProfile()));
    } on Object {
      _toasts.show(
        Toast(
          message: 'Couldn’t save that setting. Try again.',
          kind: ToastKind.failed,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _profileSub?.cancel();
    await _catsSub?.cancel();
    await _rulesSub?.cancel();
    await super.close();
  }
}
