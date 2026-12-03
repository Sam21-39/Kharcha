import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_alert.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_form_row.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/logging/sync_log.dart';
import 'package:kharcha/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:kharcha/features/sync/presentation/cubit/sync_state.dart';

final DateFormat _when = DateFormat.MMMd().add_jm();

/// Plain page under Settings: last sync, waiting changes, stuck rows, recent
/// runs, Retry now and Drop stuck row. Counts and codes only, never entries.
class DiagnosticsPage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(value: getIt<SyncCubit>(), child: const _View());
  }
}

class _View extends StatelessWidget {
  const new();

  Future<void> _drop(BuildContext context, SyncCubit cubit) async {
    final ok = await showKAlert(
      context,
      title: 'Drop the stuck change?',
      message:
          'It stays on this phone but will not reach your partner until you '
          'edit it again.',
      confirmLabel: 'Drop',
      destructive: true,
    );
    if (ok ?? false) await cubit.dropStuck();
  }

  String _status(SyncState s) => switch (s) {
    SyncIdle() => 'Off',
    SyncSyncing() => 'Syncing…',
    SyncOk() => 'Up to date',
    SyncOffline() => 'Offline, will retry',
    SyncAuthExpired() => 'Sign in again',
    SyncStuck() => 'Stuck',
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SyncCubit>();
    final log = getIt<SyncLogger>();
    final muted = KText.footnote.copyWith(
      color: KColors.ink2.resolveFrom(context),
    );
    return CupertinoPageScaffold(
      backgroundColor: KColors.bg.resolveFrom(context),
      child: BlocBuilder<SyncCubit, SyncState>(
        builder: (context, state) => StreamBuilder<List<SyncLogRow>>(
          stream: log.watchRecent(),
          builder: (context, snap) {
            final rows = snap.data ?? const <SyncLogRow>[];
            final last = rows.where((r) => r.outcome == 'ok').firstOrNull;
            return ListView(
              children: [
                KNavBar(
                  large: false,
                  title: 'Diagnostics',
                  leading: KGlassPill(
                    icon: KIcons.chevronLeft,
                    label: 'Settings',
                    onPressed: () => context.pop(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(KSpace.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KFormList(
                        header: 'Status',
                        children: [
                          KFormRow(label: 'Sync', value: _status(state)),
                          KFormRow(
                            label: 'Last sync',
                            value: last == null
                                ? 'Never'
                                : _when.format(last.at.toLocal()),
                          ),
                          StreamBuilder<int>(
                            stream: cubit.watchPending(),
                            builder: (context, n) => KFormRow(
                              label: 'Changes waiting',
                              value: '${n.data ?? 0}',
                            ),
                          ),
                          if (state case SyncStuck(
                            :final count,
                            :final oldestError,
                          ))
                            KFormRow(
                              label: 'Stuck: $count',
                              value: oldestError,
                            ),
                        ],
                      ),
                      KFormList(
                        children: [
                          KFormRow(
                            label: 'Retry now',
                            onTap: () => unawaited(cubit.refresh()),
                          ),
                          if (state is SyncStuck)
                            KFormRow(
                              label: 'Drop stuck row',
                              destructive: true,
                              onTap: () => unawaited(_drop(context, cubit)),
                            ),
                        ],
                      ),
                      KFormList(
                        header: 'Recent runs',
                        footer: rows.isEmpty ? 'No runs yet.' : null,
                        children: [
                          for (final r in rows)
                            KFormRow(
                              label: r.errorCode == null
                                  ? r.outcome
                                  : '${r.outcome} (${r.errorCode})',
                              value:
                                  '${_when.format(r.at.toLocal())} · '
                                  '${r.pendingBefore}→${r.pendingAfter}',
                            ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: KSpace.s4,
                        ),
                        child: Text(
                          'Shows counts and codes only, never your entries.',
                          style: muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
