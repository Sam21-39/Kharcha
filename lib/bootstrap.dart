import 'dart:async';

import 'package:clock/clock.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/app/app.dart';
import 'package:kharcha/app/app_state.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/recurring_trigger.dart';
import 'package:kharcha/app/router/app_router.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/database/key_store.dart';
import 'package:kharcha/core/database/seed/seed_categories.dart';
import 'package:kharcha/core/database/synced_writer.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_alert.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/time/day_ticker.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/recurring/domain/use_cases/generate_recurring.dart';
import 'package:kharcha/features/sync/presentation/cubit/sync_cubit.dart';

/// Shared entry for both flavors.
///
/// Order matters: open the encrypted database, then make sure the profile
/// (and its household id) exists, then seed categories for that household.
Future<void> bootstrap(Env env) async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies(env);
  final AppDatabase db;
  try {
    db = await AppDatabase.open(getIt<KeyStore>());
    getIt.registerSingleton<AppDatabase>(db, dispose: (d) => d.close());
    await prepareLocalData();
    // Before the router exists, so a fresh install never flashes Home.
    getIt<AppState>().onboarded =
        (await getIt<ProfileRepository>().ensureProfile()).onboarded;
  } on Object {
    // A white screen would give no hint; show one line, then still report.
    runApp(const BootErrorScreen());
    rethrow;
  }

  // After the seed, before the first frame, so Home opens with this month's
  // recurring entries in place; then again on resume and at midnight.
  final recurring = RecurringTrigger(
    getIt<GenerateRecurring>().call,
    getIt<Clock>(),
    getIt<DayTicker>(),
  );
  await recurring.runNow();
  recurring.start();
  // Idle until sign-in and a household exist (SyncAvailability).
  unawaited(getIt<SyncCubit>().start());

  final router = buildRouter(getIt<AppState>());
  runApp(App(router: router, toasts: getIt<ToastCubit>()));

  if (db.recoveredFromUnreadable) {
    showRecoveryAlertWhenReady(router.routerDelegate.navigatorKey);
  }
}

/// Plain screen for a launch that failed before the app could start.
class BootErrorScreen extends StatelessWidget {
  /// Creates the screen.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (context) => CupertinoPageScaffold(
          backgroundColor: KColors.bg.resolveFrom(context),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(KSpace.s6),
              child: Text(
                'Kharcha couldn’t start. Close the app and open it again.',
                textAlign: TextAlign.center,
                style: KText.body.copyWith(
                  color: KColors.ink.resolveFrom(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows the "saved data could not be opened" alert as soon as the navigator
/// at [navigatorKey] exists. The first frame may not have built it yet, so
/// this tries again on each frame until it has.
@visibleForTesting
void showRecoveryAlertWhenReady(GlobalKey<NavigatorState> navigatorKey) {
  void attempt() {
    final context = navigatorKey.currentContext;
    if (context == null) {
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => attempt())
        ..scheduleFrame();
      return;
    }
    unawaited(
      showKAlert(
        context,
        title: 'Saved data could not be opened',
        message:
            'Kharcha couldn’t open its saved data on this phone, so it '
            'started fresh. The old file was kept, not deleted. If you '
            'have a CSV export, you can bring those entries back.',
        confirmLabel: 'OK',
        cancelLabel: null,
      ),
    );
  }

  WidgetsBinding.instance.addPostFrameCallback((_) => attempt());
}

/// Creates the profile on first launch and seeds the 13 categories for its
/// household. Safe to run on every launch: neither step repeats. Needs
/// [AppDatabase] registered in [getIt].
Future<void> prepareLocalData() async {
  final profile = await getIt<ProfileRepository>().ensureProfile();
  await seedCategories(
    db: getIt<AppDatabase>(),
    writer: getIt<SyncedWriter>(),
    ids: getIt<IdGenerator>(),
    householdId: profile.householdId,
  );
}
