import 'package:kharcha/features/entries/domain/entry.dart';

/// Which entries the filter chips keep.
enum ActivityFilter {
  /// Everything.
  all,

  /// Expenses only.
  expenses,

  /// Income only.
  income,

  /// Paid by person A.
  payerA,

  /// Paid by person B.
  payerB,
}

/// Input to `ActivityBloc`.
sealed class ActivityEvent {
  const new();
}

/// Page opened: start watching.
final class ActivityStarted extends ActivityEvent {
  /// Creates the event.
  const new();
}

/// Search text changed. Applied after 300 ms without further typing.
final class ActivityQueryChanged extends ActivityEvent {
  /// Creates the event.
  const new(this.query);

  /// What the user typed.
  final String query;
}

/// A filter chip was tapped.
final class ActivityFilterChanged extends ActivityEvent {
  /// Creates the event.
  const new(this.filter);

  /// The chosen filter.
  final ActivityFilter filter;
}

/// Swipe left on [entry].
final class ActivityEntryDeleted extends ActivityEvent {
  /// Creates the event.
  const new(this.entry);

  /// The entry to delete.
  final Entry entry;
}

/// Swipe right on [entry].
final class ActivityEntryDuplicated extends ActivityEvent {
  /// Creates the event.
  const new(this.entry);

  /// The entry to copy to today.
  final Entry entry;
}
