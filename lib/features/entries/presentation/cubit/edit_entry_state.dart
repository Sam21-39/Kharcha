import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/money/amount_parser.dart';
import 'package:kharcha/core/result/result.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';

part 'edit_entry_state.freezed.dart';

/// Where the editor stands.
enum EditEntryStatus {
  /// Reading the entry.
  loading,

  /// Editing.
  ready,

  /// The write is running.
  saving,

  /// Written; the page can close.
  saved,

  /// The delete is running.
  deleting,

  /// Deleted; the page can close.
  deleted,

  /// No such entry, or it is deleted.
  notFound,
}

/// What the edit page shows.
@freezed
abstract class EditEntryState with _$EditEntryState {
  /// Creates a state.
  const factory({
    @Default(EditEntryStatus.loading) EditEntryStatus status,

    /// Today, for date labels; set by load.
    DateTime? today,

    /// The entry as stored.
    Entry? original,

    /// The entry with the user's edits (its amount is the last valid one).
    Entry? draft,

    /// What is in the amount field.
    @Default('') String amountText,

    /// Repeat toggle: whether the entry has a rule once saved.
    @Default(false) bool repeat,

    /// The live rule the entry is linked to, if any; set by load.
    String? ruleId,

    /// Whether [draft] differs from [original] once both are normalized, or
    /// the repeat toggle differs from the stored rule.
    @Default(false) bool dirty,
    @Default(PayerNames(nameA: '', nameB: '')) PayerNames names,
    @Default(<Category>[]) List<Category> categories,
  }) = _EditEntryState;
}

/// Values derived from [EditEntryState].
extension EditEntryDerived on EditEntryState {
  /// The amount field holds a valid amount.
  bool get amountValid => parseAmount(amountText) is Ok;

  /// Save is allowed: something changed and the amount reads.
  bool get canSave => status == EditEntryStatus.ready && dirty && amountValid;
}

/// [e] with dates and text in their stored form, so two entries that differ
/// only in a time of day, blanks or the modified stamp compare equal.
Entry normalizeEntry(Entry e) {
  final note = e.note?.trim() ?? '';
  return e.copyWith(
    occurredOn: dateOnly(e.occurredOn),
    note: note.isEmpty ? null : note,
    clientModifiedAt: null,
  );
}
