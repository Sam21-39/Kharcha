import 'dart:async';

/// Which glyph a toast shows.
enum ToastKind {
  /// Check on `positive`.
  done,

  /// Sync on `accent`.
  info,

  /// Cross on `negative`.
  failed,
}

/// A short message with at most one action. Each instance is one showing, so
/// two toasts with the same text are still different states.
class Toast {
  /// Creates a toast.
  new({
    required this.message,
    this.kind = ToastKind.done,
    this.actionLabel,
    this.onAction,
  });

  /// Past-tense text with the specifics ("Saved ₹1,450 to Groceries").
  final String message;

  /// Glyph.
  final ToastKind kind;

  /// Label of the action ("Undo").
  final String? actionLabel;

  /// Runs once when the action is tapped.
  final FutureOr<void> Function()? onAction;
}
