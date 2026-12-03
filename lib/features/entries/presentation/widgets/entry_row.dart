import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/widgets/k_payer_badge.dart';
import 'package:kharcha/core/design/widgets/k_transaction_row.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';

/// The badge for [payer]: A solid, B outlined, Joint half-filled. [size] is
/// the diameter; null keeps the badge's own.
Widget payerBadge(Payer payer, PayerNames names, {double? size}) => KPayerBadge(
  size: size ?? kPayerBadgeSize,
  shape: switch (payer) {
    Payer.a => KPayerShape.solid,
    Payer.b => KPayerShape.outlined,
    Payer.j => KPayerShape.half,
  },
  initials: names.initials(payer),
);

/// A [KTransactionRow] filled from an [Entry].
class EntryRow extends StatelessWidget {
  /// Creates the row. [category] is the entry's category, if it has one.
  const new({
    required this.entry,
    required this.category,
    required this.names,
    super.key,
    this.onTap,
    this.onDelete,
    this.onDuplicate,
  });

  /// The entry to show.
  final Entry entry;

  /// Its category, looked up by the caller.
  final Category? category;

  /// Names for the payer badge.
  final PayerNames names;

  /// Opens the editor.
  final VoidCallback? onTap;

  /// Swipe left.
  final VoidCallback? onDelete;

  /// Swipe right.
  final VoidCallback? onDuplicate;

  @override
  Widget build(BuildContext context) {
    final note = entry.note?.trim() ?? '';
    final (icon, title, subtitle) = switch (entry.kind) {
      Kind.income => (
        KIcons.wallet,
        note.isNotEmpty ? note : entry.incomeSource ?? 'Income',
        'Income',
      ),
      Kind.transfer => (KIcons.arrowsRightLeft, 'Settled up', 'Transfer'),
      Kind.expense => (
        category == null
            ? KIcons.ellipsisHorizontalCircle
            : KIcons.byName(category!.icon),
        note.isNotEmpty ? note : category?.name ?? 'Expense',
        [
          category?.shortName ?? 'No category',
          if (entry.paymentMode != null) entry.paymentMode!,
        ].join(' · '),
      ),
    };
    return KTransactionRow(
      dismissKey: ValueKey(entry.id),
      icon: icon,
      title: title,
      subtitle: subtitle,
      amount: entry.kind == Kind.income
          ? '+${formatInr(entry.amount)}'
          : formatInr(entry.amount),
      income: entry.kind == Kind.income,
      recurring: entry.recurringRuleId != null,
      badge: payerBadge(entry.payer, names),
      onTap: onTap,
      onDelete: onDelete,
      onDuplicate: onDuplicate,
    );
  }
}
