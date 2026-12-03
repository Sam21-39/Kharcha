import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/domain/split.dart';

/// Input to `AddEntryBloc`.
sealed class AddEntryEvent {
  const new();
}

/// Sheet opened: load defaults, categories ordered by use.
final class AddEntryStarted extends AddEntryEvent {
  /// Opens in [kind] mode, with Repeat every month on when [repeat].
  const new(this.kind, {this.repeat = false});

  /// Expense or income.
  final Kind kind;

  /// Whether Repeat every month starts on.
  final bool repeat;
}

/// A keypad key: "0" to "9" or "00".
final class AddEntryDigit extends AddEntryEvent {
  /// Creates the event.
  const new(this.digit);

  /// The key's label.
  final String digit;
}

/// Delete key.
final class AddEntryBackspace extends AddEntryEvent {
  /// Creates the event.
  const new();
}

/// Expense or income segment tapped.
final class AddEntryKindChanged extends AddEntryEvent {
  /// Creates the event.
  const new(this.kind);

  /// New mode.
  final Kind kind;
}

/// A category chip tapped.
final class AddEntryCategoryChosen extends AddEntryEvent {
  /// Creates the event.
  const new(this.category);

  /// The category.
  final Category category;
}

/// An income source chip tapped.
final class AddEntrySourceChosen extends AddEntryEvent {
  /// Creates the event.
  const new(this.source);

  /// The source name.
  final String source;
}

/// Who paid changed.
final class AddEntryPayerChanged extends AddEntryEvent {
  /// Creates the event.
  const new(this.payer);

  /// New payer.
  final Payer payer;
}

/// For both / just for me changed.
final class AddEntrySplitChanged extends AddEntryEvent {
  /// Creates the event.
  const new(this.split);

  /// New split.
  final Split split;
}

/// Payment mode changed.
final class AddEntryPaymentModeChanged extends AddEntryEvent {
  /// Creates the event.
  const new(this.mode);

  /// New mode.
  final String mode;
}

/// Date changed.
final class AddEntryDateChanged extends AddEntryEvent {
  /// Creates the event.
  const new(this.date);

  /// New date; the time of day is ignored.
  final DateTime date;
}

/// Note typed.
final class AddEntryNoteChanged extends AddEntryEvent {
  /// Creates the event.
  const new(this.note);

  /// New note text.
  final String note;
}

/// Repeat toggle flipped. Save then creates a recurring rule.
final class AddEntryRepeatChanged extends AddEntryEvent {
  /// Creates the event.
  const new({required this.repeat});

  /// New value.
  final bool repeat;
}

/// Save tapped. Taps while a save runs are dropped.
final class AddEntrySaved extends AddEntryEvent {
  /// Creates the event.
  const new();
}
