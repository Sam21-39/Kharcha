import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show BuildContext, Widget;
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/app_state.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/design/widgets/k_action_sheet.dart';
import 'package:kharcha/core/design/widgets/k_sheet_page.dart';
import 'package:kharcha/core/design/widgets/k_tab_scaffold.dart';
import 'package:kharcha/features/activity/presentation/pages/activity_page.dart';
import 'package:kharcha/features/budgets/presentation/pages/budgets_page.dart';
import 'package:kharcha/features/budgets/presentation/widgets/budget_edit_sheet.dart';
import 'package:kharcha/features/categories/presentation/pages/categories_page.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/presentation/pages/edit_entry_page.dart';
import 'package:kharcha/features/entries/presentation/widgets/add_entry_sheet.dart';
import 'package:kharcha/features/home/presentation/pages/home_page.dart';
import 'package:kharcha/features/household/presentation/pages/household_page.dart';
import 'package:kharcha/features/insights/presentation/pages/insights_page.dart';
import 'package:kharcha/features/onboarding/presentation/pages/budgets_setup_page.dart';
import 'package:kharcha/features/onboarding/presentation/pages/permissions_page.dart';
import 'package:kharcha/features/onboarding/presentation/pages/welcome_page.dart';
import 'package:kharcha/features/recurring/presentation/pages/recurring_page.dart';
import 'package:kharcha/features/recurring/presentation/widgets/recurring_edit_sheet.dart';
import 'package:kharcha/features/settings/presentation/pages/settings_page.dart';
import 'package:kharcha/features/settle_up/presentation/pages/settle_up_page.dart';
import 'package:kharcha/features/sync/presentation/pages/diagnostics_page.dart';

GoRoute _tab(
  String path,
  Widget Function() page, [
  List<RouteBase> routes = const [],
]) => GoRoute(path: path, routes: routes, builder: (context, state) => page());

/// Four tabs in an indexed stack (each keeps its own navigation stack and
/// scroll position) plus root-level sheets that draw above the tab bar.
///
/// [homeSubRoutes] nests extra pages under the Home tab; tests use it to check
/// that re-tapping a tab pops back to its root.
GoRouter buildRouter(
  AppState appState, {
  @visibleForTesting List<RouteBase> homeSubRoutes = const [],
}) => GoRouter(
  initialLocation: Routes.home,
  refreshListenable: appState,
  redirect: (context, state) {
    final path = state.uri.path;
    final onboarding =
        path == Routes.onboarding || path.startsWith('${Routes.onboarding}/');
    // A fresh install lands on onboarding; once finished, it never returns.
    if (!appState.onboarded) return onboarding ? null : Routes.onboarding;
    if (onboarding) return Routes.home;
    return path == Routes.root ? Routes.home : null;
  },
  routes: [
    GoRoute(
      path: Routes.onboarding,
      builder: (context, state) => const WelcomePage(),
      routes: [
        GoRoute(
          path: 'household',
          builder: (context, state) => const HouseholdPage(onboarding: true),
        ),
        GoRoute(
          path: 'budgets',
          builder: (context, state) => const BudgetsSetupPage(),
        ),
        GoRoute(
          path: 'permissions',
          builder: (context, state) => const PermissionsPage(),
        ),
      ],
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => KTabScaffold(
        currentIndex: shell.currentIndex,
        // Tapping the current tab pops it back to its first page.
        onTabSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        onAdd: () {
          final router = GoRouter.of(context);
          // A second tap before the sheet shows must not stack another.
          if (router.routerDelegate.currentConfiguration.last.matchedLocation !=
              Routes.add) {
            unawaited(router.push<void>(Routes.add));
          }
        },
        onAddLongPress: () => unawaited(_addMenu(context)),
        body: shell,
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            _tab(Routes.home, HomePage.new, [
              GoRoute(
                path: 'budgets',
                builder: (context, state) => const BudgetsPage(),
              ),
              GoRoute(
                path: 'settle-up',
                builder: (context, state) => const SettleUpPage(),
              ),
              ...homeSubRoutes,
            ]),
          ],
        ),
        StatefulShellBranch(routes: [_tab(Routes.activity, ActivityPage.new)]),
        StatefulShellBranch(routes: [_tab(Routes.insights, InsightsPage.new)]),
        StatefulShellBranch(
          routes: [
            _tab(Routes.settings, SettingsPage.new, [
              GoRoute(
                path: 'household',
                builder: (context, state) =>
                    const HouseholdPage(onboarding: false),
              ),
              GoRoute(
                path: 'budgets',
                builder: (context, state) =>
                    const BudgetsPage(backLabel: 'Settings'),
              ),
              GoRoute(
                path: 'recurring',
                builder: (context, state) => const RecurringPage(),
              ),
              GoRoute(
                path: 'categories',
                builder: (context, state) => const CategoriesPage(),
              ),
              GoRoute(
                path: 'diagnostics',
                builder: (context, state) => const DiagnosticsPage(),
              ),
            ]),
          ],
        ),
      ],
    ),
    GoRoute(
      path: Routes.add,
      pageBuilder: (context, state) => KSheetPage<void>(
        child: AddEntrySheet(
          kind: state.uri.queryParameters['mode'] == 'income'
              ? Kind.income
              : Kind.expense,
          repeat: state.uri.queryParameters['repeat'] == '1',
        ),
      ),
    ),
    GoRoute(
      path: Routes.budgetsEdit,
      pageBuilder: (context, state) => const KSheetPage<void>(
        // Swipe-down would skip the discard prompt and lose edits.
        enableDrag: false,
        child: BudgetEditSheet(),
      ),
    ),
    GoRoute(
      path: Routes.recurringEditPattern,
      pageBuilder: (context, state) => KSheetPage<void>(
        // Leaving is Cancel or Save, like the entry editor.
        enableDrag: false,
        child: RecurringEditSheet(id: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: Routes.entryPattern,
      pageBuilder: (context, state) => KSheetPage<void>(
        // Swipe-down would skip the discard prompt and lose edits.
        enableDrag: false,
        child: EditEntryPage(id: state.pathParameters['id']!),
      ),
    ),
  ],
);

/// Add button long press: expense or income.
Future<void> _addMenu(BuildContext context) async {
  final router = GoRouter.of(context);
  final kind = await showKActionSheet<Kind>(
    context,
    actions: const [
      KActionSheetAction(label: 'Add expense', value: Kind.expense),
      KActionSheetAction(label: 'Add income', value: Kind.income),
    ],
  );
  if (kind == null) return;
  unawaited(
    router.push<void>(kind == Kind.income ? Routes.addIncome : Routes.add),
  );
}
