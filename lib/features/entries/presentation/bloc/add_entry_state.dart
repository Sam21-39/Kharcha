import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/domain/split.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';

part 'add_entry_state.freezed.dart';

/// Where a save stands.
enum AddEntryStatus {
  /// The user is typing.
  editing,

  /// The write is running.
  saving,

  /// Written; the sheet can close.
  saved,

  /// The defaults could not be read; the sheet can close.
  failedToOpen,
}

/// What the add sheet shows.
@freezed
abstract class AddEntryState with _$AddEntryState {
  /// Creates a state.
  const factory({
    required DateTime today,
    required DateTime date,
    @Default(PayerNames(nameA: '', nameB: '')) PayerNames names,
    @Default('') String digits,
    @Default(Kind.expense) Kind kind,
    @Default(<Category>[]) List<Category> categories,
    Category? category,
    String? incomeSource,
    @Default(Payer.a) Payer payer,
    @Default(Split.both) Split split,
    @Default('UPI') String paymentMode,
    @Default('') String note,
    @Default(false) bool repeat,
    @Default(AddEntryStatus.editing) AddEntryStatus status,
    @Default(false) bool pushedOverBudget,
  }) = _AddEntryState;
}

/// Values derived from [AddEntryState].
extension AddEntryDerived on AddEntryState {
  /// Typed amount; zero when nothing is typed.
  Paise get amount => Paise.fromRupees(digits.isEmpty ? 0 : int.parse(digits));

  /// Typed amount with Indian grouping, no ₹ ("1,450"); "0" when empty.
  String get amountDisplay => formatInr(amount).substring(1);

  /// Whether a category (expense) or source (income) is chosen.
  bool get hasTarget =>
      kind == Kind.income ? incomeSource != null : category != null;

  /// Save needs an amount above zero and a category or source.
  bool get canSave =>
      status == AddEntryStatus.editing && amount > Paise.zero && hasTarget;

  /// Label on the Save button, saying why it is disabled when it is.
  String get saveLabel {
    if (status == AddEntryStatus.saving) return 'Saving…';
    if (amount <= Paise.zero) return 'Enter an amount';
    if (!hasTarget) {
      return kind == Kind.income ? 'Choose a source' : 'Choose a category';
    }
    return kind == Kind.income
        ? 'Save · +${formatInr(amount)}'
        : 'Save · ${formatInr(amount)}';
  }
}
