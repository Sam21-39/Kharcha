import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/household/presentation/cubit/household_state.dart';

/// Edits the two names. A valid pair is stored 500 ms after the last
/// keystroke, or when the cubit closes (leaving the page), so the add sheet's
/// hint line and every payer badge follow along; an empty or repeated name is
/// never stored. A failed write shows a toast.
@injectable
class HouseholdCubit extends Cubit<HouseholdState> {
  /// Creates the cubit. Call [load] once.
  new(this._profiles, this._toasts) : super(const HouseholdState());

  final ProfileRepository _profiles;
  final ToastCubit _toasts;
  Timer? _debounce;

  /// Reads the stored names.
  Future<void> load() async {
    final p = await _profiles.ensureProfile();
    if (isClosed) return;
    emit(HouseholdState(loaded: true, nameA: p.nameA, nameB: p.nameB));
  }

  /// Your name (person A, this phone).
  void setNameA(String value) => _set(state.copyWith(nameA: value));

  /// Your partner's name (person B).
  void setNameB(String value) => _set(state.copyWith(nameB: value));

  void _set(HouseholdState next) {
    emit(next);
    _debounce?.cancel();
    if (next.valid) {
      _debounce = Timer(const Duration(milliseconds: 500), _flush);
    }
  }

  Future<void> _flush() async {
    _debounce?.cancel();
    _debounce = null;
    if (!state.valid) return;
    try {
      final p = await _profiles.ensureProfile();
      final a = state.nameA.trim();
      final b = state.nameB.trim();
      if (p.nameA == a && p.nameB == b) return;
      await _profiles.save(p.copyWith(nameA: a, nameB: b));
    } on Object {
      _toasts.show(
        Toast(
          message: 'Couldn’t save the names. Try again.',
          kind: ToastKind.failed,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    if (_debounce?.isActive ?? false) await _flush();
    _debounce?.cancel();
    await super.close();
  }
}
