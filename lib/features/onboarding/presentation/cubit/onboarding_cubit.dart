import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/app/app_state.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/import_export/domain/use_cases/export_csv.dart';
import 'package:kharcha/features/onboarding/presentation/cubit/onboarding_state.dart';

// The categories that get a field, in order: the five the design shows, then
// the three whose budget the plan left open (Q5), so they can be set now.
const _shown = [
  'Rent',
  'Loan',
  'Groceries',
  'Bills',
  'Eating out',
  'Family',
  'Travel & gifts',
  'Other',
];

/// The budget and permission steps of onboarding. Each page makes its own
/// instance: the budget page uses [load], [setBudget] and [saveBudgets]; the
/// permission page uses the toggles and [finish].
@injectable
class OnboardingCubit extends Cubit<OnboardingState> {
  /// Creates the cubit.
  new(this._categories, this._profiles, this._appState, this._toasts)
    : super(const OnboardingState());

  final CategoriesRepository _categories;
  final ProfileRepository _profiles;
  final AppState _appState;
  final ToastCubit _toasts;

  /// Reads the categories and sets up one field per shown category.
  Future<void> load() async {
    final cats = (await _categories.watchAll().first)
        .where((c) => !c.archived)
        .toList();
    if (isClosed) return;
    final ids = [
      for (final name in _shown)
        ...cats.where((c) => c.shortName == name).take(1).map((c) => c.id),
    ];
    emit(
      OnboardingState(
        loaded: true,
        categories: cats,
        shownIds: ids,
        drafts: {
          for (final c in cats.where((c) => ids.contains(c.id)))
            c.id: c.monthlyBudget.value == 0 ? '' : csvAmount(c.monthlyBudget),
        },
      ),
    );
  }

  /// Sets the text of the field for category [id].
  void setBudget(String id, String text) =>
      emit(state.copyWith(drafts: {...state.drafts, id: text}));

  /// Writes the budgets that changed. False if a field does not read or a
  /// write failed (a toast says so); nothing partial is hidden: each
  /// category is its own atomic write.
  Future<bool> saveBudgets() async {
    if (!state.allValid) return false;
    try {
      for (final c in state.shown) {
        final next = state.budgetOf(c);
        if (next != c.monthlyBudget) {
          await _categories.upsert(c.copyWith(monthlyBudget: next));
        }
      }
      return true;
    } on Object {
      _toasts.show(
        Toast(
          message: 'Couldn’t save the budgets. Try again.',
          kind: ToastKind.failed,
        ),
      );
      return false;
    }
  }

  /// Face ID lock toggle (stored now, effective in M5).
  void setFaceId({required bool on}) => emit(state.copyWith(faceId: on));

  /// Daily reminder toggle (stored now, effective in M5).
  void setReminder({required bool on}) => emit(state.copyWith(reminder: on));

  /// Stores the toggles and marks onboarding done; the router then leaves
  /// `/onboarding` for Home and never returns.
  Future<void> finish() async {
    if (state.finishing) return;
    emit(state.copyWith(finishing: true));
    try {
      final p = await _profiles.ensureProfile();
      await _profiles.save(
        p.copyWith(
          faceIdLock: state.faceId,
          reminderEnabled: state.reminder,
          onboarded: true,
        ),
      );
      _appState.onboarded = true;
    } on Object {
      if (!isClosed) emit(state.copyWith(finishing: false));
      _toasts.show(
        Toast(
          message: 'Couldn’t finish setup. Try again.',
          kind: ToastKind.failed,
        ),
      );
    }
  }
}
