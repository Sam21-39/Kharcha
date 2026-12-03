import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/app_state.dart';
import 'package:kharcha/app/router/placeholder_page.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/app/router/spike_add_sheet.dart';
import 'package:kharcha/core/design/widgets/k_sheet_page.dart';
import 'package:kharcha/core/design/widgets/k_tab_scaffold.dart';

GoRoute _tab(String path, String title, [List<RouteBase> routes = const []]) =>
    GoRoute(
      path: path,
      routes: routes,
      builder: (context, state) => PlaceholderPage(title: title),
    );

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
  redirect: (context, state) =>
      state.uri.path == Routes.root ? Routes.home : null,
  routes: [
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
        body: shell,
      ),
      branches: [
        StatefulShellBranch(routes: [_tab(Routes.home, 'Home', homeSubRoutes)]),
        StatefulShellBranch(routes: [_tab(Routes.activity, 'Activity')]),
        StatefulShellBranch(routes: [_tab(Routes.insights, 'Insights')]),
        StatefulShellBranch(routes: [_tab(Routes.settings, 'Settings')]),
      ],
    ),
    GoRoute(
      path: Routes.add,
      pageBuilder: (context, state) =>
          const KSheetPage<void>(child: SpikeAddSheet()),
    ),
  ],
);
