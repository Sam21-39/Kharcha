import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/domain/split.dart';

/// Who owes whom. `balance` is positive when B owes A, negative when A owes
/// B, zero when square. `sharedTotal` is what the counted spends add up to.
typedef SettleUp = ({Paise balance, Paise sharedTotal});

bool _isShared(Entry e) =>
    e.kind == Kind.expense && e.split == Split.both && e.payer != Payer.j;

bool _isTransfer(Entry e) => e.kind == Kind.transfer && e.payer != Payer.j;

/// The entries that make up the balance, in the order given: expenses a
/// person paid for both, and transfers between the two.
List<Entry> settleEntries(List<Entry> monthEntries) => [
  for (final e in monthEntries)
    if (_isShared(e) || _isTransfer(e)) e,
];

/// Settle up for [monthEntries] (spec §10.6): spends a person paid for both
/// are split 50/50; Joint-paid and "just me" spends do not count; transfers
/// between the two move the balance towards zero.
///
/// A transfer's payer is the one who sent the money, so the balance is
/// `(aPaid - bPaid) / 2 + transfersAtoB`: the debtor paying it nets to 0.
SettleUp computeSettleUp(List<Entry> monthEntries) {
  var aPaid = Paise.zero;
  var bPaid = Paise.zero;
  var sentByA = Paise.zero;
  for (final e in monthEntries) {
    if (_isShared(e)) {
      if (e.payer == Payer.a) {
        aPaid += e.amount;
      } else {
        bPaid += e.amount;
      }
    } else if (_isTransfer(e)) {
      sentByA += e.payer == Payer.a ? e.amount : -e.amount;
    }
  }
  return (balance: (aPaid - bPaid) ~/ 2 + sentByA, sharedTotal: aPaid + bPaid);
}
