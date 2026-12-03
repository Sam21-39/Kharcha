import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';
import 'package:kharcha/features/settle_up/domain/use_cases/compute_settle_up.dart';

part 'settle_up_state.freezed.dart';

/// One row of "What makes it up": an entry and its category, if any.
typedef SettleLine = ({Entry entry, Category? category});

/// What Settle up shows.
@freezed
abstract class SettleUpState with _$SettleUpState {
  /// Creates a state.
  const factory({
    @Default(false) bool loaded,
    MonthKey? month,
    @Default(PayerNames(nameA: '', nameB: '')) PayerNames names,
    @Default((balance: Paise.zero, sharedTotal: Paise.zero)) SettleUp settle,
    @Default(<SettleLine>[]) List<SettleLine> lines,
    @Default(false) bool settling,
  }) = _SettleUpState;
}

/// Values derived from [SettleUpState].
extension SettleUpDerived on SettleUpState {
  /// Who owes: A when the balance is negative, B when positive; null when
  /// square.
  Payer? get debtor => settle.balance == Paise.zero
      ? null
      : settle.balance > Paise.zero
      ? Payer.b
      : Payer.a;

  /// Who is owed; null when square.
  Payer? get creditor => switch (debtor) {
    Payer.a => Payer.b,
    Payer.b => Payer.a,
    _ => null,
  };
}
