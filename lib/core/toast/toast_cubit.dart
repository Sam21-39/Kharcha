import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/toast/toast.dart';

// Toast time with a screen reader on; see [ToastCubit.hold].
const _heldFor = Duration(seconds: 30);

/// The one toast on screen, or null. A new toast replaces the old one; it
/// hides after 4 s, or 6 s when it has an action.
@lazySingleton
class ToastCubit extends Cubit<Toast?> {
  /// Creates the cubit with nothing showing.
  new() : super(null);

  Timer? _timer;

  /// Shows [toast], replacing any current one.
  void show(Toast toast) {
    _timer?.cancel();
    emit(toast);
    _timer = Timer(
      Duration(seconds: toast.onAction == null ? 4 : 6),
      () => dismiss(toast),
    );
  }

  /// Hides the toast. With [only], hides it only if it is still showing.
  void dismiss([Toast? only]) {
    if (only != null && !identical(only, state)) return;
    _timer?.cancel();
    emit(null);
  }

  /// Runs the current toast's action once and hides the toast.
  void runAction() {
    final action = state?.onAction;
    if (action == null) return;
    dismiss();
    unawaited(_run(action));
  }

  // A failing action (Undo hitting a database error) must not vanish: say so.
  Future<void> _run(FutureOr<void> Function() action) async {
    try {
      await action();
    } on Object {
      show(
        Toast(message: 'Couldn’t do that. Try again.', kind: ToastKind.failed),
      );
    }
  }

  /// Keeps [toast] up for [_heldFor] from now, if it is still showing. For
  /// screen reader users, who need longer than 4 to 6 seconds to find it.
  void hold(Toast toast) {
    if (!identical(toast, state)) return;
    _timer?.cancel();
    _timer = Timer(_heldFor, () => dismiss(toast));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
