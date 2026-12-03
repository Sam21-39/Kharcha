import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/design/widgets/k_settle_up_card.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/presentation/widgets/entry_row.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';
import 'package:kharcha/features/settle_up/presentation/cubit/settle_up_cubit.dart';
import 'package:kharcha/features/settle_up/presentation/cubit/settle_up_state.dart';

const double _badge = 32;
const double _rowBadge = 28;
// Left inset of dividers: row padding, the badge and its gap.
const double _divider = 56;

/// `/home/settle-up`: the balance for this month's shared spends, "Mark as
/// settled", and the spends and transfers that make it up.
class SettleUpPage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SettleUpCubit>()..start(),
      child: const _SettleUpView(),
    );
  }
}

class _SettleUpView extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: KColors.bg.resolveFrom(context),
      child: BlocBuilder<SettleUpCubit, SettleUpState>(
        builder: (context, s) {
          final month = s.month;
          if (!s.loaded || month == null) return const SizedBox.shrink();
          final names = s.names;
          final debtor = s.debtor;
          final creditor = s.creditor;
          final shared = s.settle.sharedTotal;
          return ListView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + KSpace.s6,
            ),
            children: [
              KNavBar(
                large: false,
                title: 'Settle up',
                leading: KGlassPill(
                  icon: KIcons.chevronLeft,
                  label: 'Home',
                  onPressed: () => context.pop(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KSettleUpCard(
                      label:
                          '${DateFormat.MMMM().format(month.firstDay)} '
                          'shared spends',
                      amount: formatInr(s.settle.balance.abs()),
                      title: debtor == null || creditor == null
                          ? 'All settled up'
                          : '${names.name(debtor)} owes '
                                '${names.name(creditor)}',
                      detail:
                          'Shared spends ${formatInr(shared)} · '
                          'each pays ${formatInr(shared ~/ 2)}',
                      fromBadge: debtor == null
                          ? null
                          : payerBadge(debtor, names, size: _badge),
                      toBadge: creditor == null
                          ? null
                          : payerBadge(creditor, names, size: _badge),
                      onSettle: debtor == null || s.settling
                          ? null
                          : () => context.read<SettleUpCubit>().markSettled(),
                    ),
                    if (s.lines.isNotEmpty)
                      KFormList(
                        header: 'What makes it up',
                        dividerInset: _divider,
                        footer:
                            'Spends marked “For both” and paid by one of you. '
                            'Joint-account spends don’t count.',
                        children: [
                          for (final l in s.lines)
                            _LineRow(names: names, line: l),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const new({required this.names, required this.line});

  final PayerNames names;
  final SettleLine line;

  @override
  Widget build(BuildContext context) {
    final e = line.entry;
    final transfer = e.kind == Kind.transfer;
    final note = e.note?.trim() ?? '';
    final title = transfer
        ? '${names.name(e.payer)} paid ${names.name(e.payee ?? e.payer)}'
        : '${names.name(e.payer)} paid';
    final subtitle = transfer
        ? 'Settled up'
        : note.isNotEmpty
        ? note
        : '${line.category?.shortName ?? 'Shared spend'} for both';
    final amount = formatInr(e.amount);
    return Semantics(
      container: true,
      label: '$title, $subtitle, $amount',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: KSize.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KSpace.s4,
            vertical: KSpace.s2,
          ),
          child: Row(
            spacing: KSpace.s3,
            children: [
              payerBadge(e.payer, names, size: _rowBadge),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: KText.body.copyWith(
                        color: KColors.ink.resolveFrom(context),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: KText.subhead.copyWith(
                        color: KColors.ink2.resolveFrom(context),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                amount,
                style: KText.amountMd.copyWith(
                  color: KColors.ink.resolveFrom(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
