import 'dart:async';

import 'package:clock/clock.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_action_sheet.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_form_row.dart';
import 'package:kharcha/core/design/widgets/k_month_range_picker.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/money/inr_format.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/household/domain/profile.dart';
import 'package:kharcha/features/import_export/presentation/cubit/export_cubit.dart';
import 'package:kharcha/features/import_export/presentation/cubit/export_state.dart';
import 'package:kharcha/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:kharcha/features/settings/presentation/cubit/settings_state.dart';

// Left inset of dividers under a row that starts with a glyph tile.
const double _divider = 60;
const double _tile = 32;
const double _glyph = 18;
const double _avatar = 44;

/// Settings tab. Rows for features that are not built yet show dimmed.
class SettingsPage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<SettingsCubit>()..start()),
        BlocProvider(create: (_) => getIt<ExportCubit>()),
      ],
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const new();

  Widget _glyphTile(BuildContext context, KIcons icon) => DecoratedBox(
    decoration: BoxDecoration(
      color: KColors.ink.resolveFrom(context),
      borderRadius: BorderRadius.circular(KRadius.sm),
    ),
    child: SizedBox.square(
      dimension: _tile,
      child: Center(
        child: KIcon(icon, size: _glyph, color: KColors.onInk),
      ),
    ),
  );

  Future<void> _export(BuildContext context) async {
    final cubit = context.read<ExportCubit>();
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final now = MonthKey.fromDate(getIt<Clock>().now());
    final choice = await showKActionSheet<bool>(
      context,
      title: 'Export ${DateFormat.yMMMM().format(now.firstDay)}',
      actions: const [
        KActionSheetAction(label: 'Save as CSV file', value: false),
        KActionSheetAction(label: 'Choose months…', value: true),
      ],
    );
    if (choice == null || !context.mounted) return;
    if (!choice) {
      await cubit.export(now, now, origin: origin);
      return;
    }
    final range = await showKMonthRangePicker(context, initial: now, max: now);
    if (range != null) await cubit.export(range.$1, range.$2, origin: origin);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ExportCubit, ExportState>(
      listenWhen: (a, b) => b is ExportError,
      listener: (context, s) => getIt<ToastCubit>().show(
        Toast(message: (s as ExportError).message, kind: ToastKind.failed),
      ),
      child: CupertinoPageScaffold(
        backgroundColor: KColors.bg.resolveFrom(context),
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) => switch (state) {
            SettingsLoading() => const SizedBox.shrink(),
            final SettingsReady s => _body(context, s),
          },
        ),
      ),
    );
  }

  Widget _body(BuildContext context, SettingsReady s) {
    final cubit = context.read<SettingsCubit>();
    final exporting = context.watch<ExportCubit>().state is ExportWorking;
    final p = s.profile;
    return ListView(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      children: [
        const KNavBar(title: 'Settings'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KFormList(
                dividerInset: _divider,
                children: [
                  _ProfileRow(
                    profile: p,
                    onTap: () => unawaited(context.push(Routes.household)),
                  ),
                ],
              ),
              KFormList(
                header: 'Money',
                dividerInset: _divider,
                children: [
                  KFormRow(
                    leading: _glyphTile(context, KIcons.adjustmentsHorizontal),
                    label: 'Budgets',
                    value: formatInrWhole(s.budgetTotal),
                    chevron: true,
                    // Budgets lives under Home (/home/budgets): go switches
                    // to that tab, and its back button returns to Home.
                    onTap: () =>
                        unawaited(context.push(Routes.settingsBudgets)),
                  ),
                  KFormRow(
                    leading: _glyphTile(context, KIcons.arrowPathRoundedSquare),
                    label: 'Recurring',
                    value: '${s.recurringCount}',
                    chevron: true,
                    onTap: () =>
                        unawaited(context.push(Routes.settingsRecurring)),
                  ),
                  KFormRow(
                    leading: _glyphTile(context, KIcons.squaresPlus),
                    label: 'Categories',
                    value: '${s.categoryCount}',
                    chevron: true,
                    onTap: () => unawaited(context.push(Routes.categories)),
                  ),
                ],
              ),
              KFormList(
                header: 'Data',
                dividerInset: _divider,
                children: [
                  KFormRow(
                    leading: _glyphTile(context, KIcons.tableCells),
                    label: 'Google Sheet sync',
                    value: 'Soon',
                    enabled: false,
                  ),
                  KFormRow(
                    leading: _glyphTile(context, KIcons.arrowDownTray),
                    label: 'Import CSV',
                    value: 'Soon',
                    enabled: false,
                  ),
                  KFormRow(
                    leading: _glyphTile(context, KIcons.arrowUpTray),
                    label: 'Export',
                    value: exporting ? 'Exporting…' : null,
                    chevron: true,
                    onTap: exporting ? null : () => unawaited(_export(context)),
                  ),
                ],
              ),
              KFormList(
                header: 'Privacy & reminders',
                dividerInset: _divider,
                children: [
                  KFormRow(
                    leading: _glyphTile(context, KIcons.fingerPrint),
                    label: 'Face ID lock',
                    trailing: _Switch(
                      label: 'Face ID lock',
                      value: p.faceIdLock,
                      onChanged: (v) => unawaited(cubit.setFaceId(on: v)),
                    ),
                  ),
                  KFormRow(
                    leading: _glyphTile(context, KIcons.bell),
                    label: 'Daily reminder',
                    trailing: _Switch(
                      label: 'Daily reminder',
                      value: p.reminderEnabled,
                      onChanged: (v) => unawaited(cubit.setReminder(on: v)),
                    ),
                  ),
                ],
              ),
              KFormList(
                header: 'About',
                children: [
                  KFormRow(
                    label: 'Sync diagnostics',
                    chevron: true,
                    onTap: () => unawaited(context.push(Routes.diagnostics)),
                  ),
                ],
              ),
              const SizedBox(height: KSpace.s6),
            ],
          ),
        ),
      ],
    );
  }
}

class _Switch extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Semantics(
        label: label,
        child: CupertinoSwitch(
          value: value,
          activeTrackColor: KColors.positive.resolveFrom(context),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const new({required this.profile, required this.onTap});

  final Profile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = profile.nameA.trim();
    final partner = profile.nameB.trim();
    final subtitle = partner.isEmpty
        ? 'Add your household'
        : 'Household with $partner';
    return Semantics(
      button: true,
      label: '${name.isEmpty ? 'You' : name}, $subtitle',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(KSpace.s4),
          child: Row(
            spacing: KSpace.s3,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: KColors.ink.resolveFrom(context),
                ),
                child: SizedBox.square(
                  dimension: _avatar,
                  child: Center(
                    child: Text(
                      name.isEmpty ? '' : name.characters.first.toUpperCase(),
                      style: KText.title2.copyWith(
                        color: KColors.onInk.resolveFrom(context),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? 'You' : name,
                      style: KText.headline.copyWith(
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
              const ExcludeSemantics(
                child: KIcon(
                  KIcons.chevronRight,
                  size: KSpace.s4,
                  color: KColors.ink3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
