import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/bootstrap.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/household/domain/profile.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';

/// 3 Dec 2026, 10:00 local: the day every board is drawn on.
final kNow = DateTime(2026, 12, 3, 10);

/// The real container on an in-memory database, with a fixed clock, the
/// profile created and the 13 categories seeded. Call [tearDownEnv] after.
Future<void> setUpEnv({
  DateTime? now,
  String nameA = '',
  String nameB = '',
}) async {
  await getIt.reset();
  configureDependencies(Env.dev);
  await getIt.unregister<Clock>();
  getIt
    ..registerSingleton<Clock>(Clock.fixed(now ?? kNow))
    ..registerSingleton<AppDatabase>(AppDatabase(NativeDatabase.memory()));
  await prepareLocalData();
  if (nameA.isNotEmpty || nameB.isNotEmpty) {
    final repo = getIt<ProfileRepository>();
    final p = await repo.ensureProfile();
    await repo.save(p.copyWith(nameA: nameA, nameB: nameB));
  }
}

/// Closes the database and clears the container.
Future<void> tearDownEnv() async {
  await getIt<AppDatabase>().close();
  await getIt.reset();
}

EntriesRepository get entriesRepo => getIt<EntriesRepository>();
CategoriesRepository get categoriesRepo => getIt<CategoriesRepository>();
ToastCubit get toasts => getIt<ToastCubit>();

/// Profile in the container.
Future<Profile> profile() => getIt<ProfileRepository>().ensureProfile();

/// Unmounts the widget tree at the end of a widget test, so database streams
/// cancel (and their zero-length timers fire) before the test is checked for
/// pending timers.
void unmountAfter(WidgetTester tester) => addTearDown(() async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
});

/// A category of the seeded set by short name ("Groceries").
Future<Category> seeded(String shortName) async =>
    (await categoriesRepo.watchAll().first).firstWhere(
      (c) => c.shortName == shortName,
    );

/// An expense on [on] (default 3 Dec 2026).
Entry expense(
  String id, {
  required String categoryId,
  int rupees = 100,
  DateTime? on,
  String? note,
  Payer payer = Payer.a,
  String? mode = 'UPI',
}) => Entry(
  id: id,
  householdId: 'h',
  kind: Kind.expense,
  amount: Paise.fromRupees(rupees),
  occurredOn: on ?? DateTime.utc(2026, 12, 3),
  payer: payer,
  categoryId: categoryId,
  note: note,
  paymentMode: mode,
);
