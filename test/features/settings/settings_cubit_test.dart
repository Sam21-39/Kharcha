import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/features/household/domain/profile.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:kharcha/features/settings/presentation/cubit/settings_state.dart';

import '../../support/test_env.dart';

class _FailingProfiles implements ProfileRepository {
  @override
  Future<Profile> ensureProfile() async => const Profile(householdId: 'h');

  @override
  Stream<Profile> watch() => const Stream.empty();

  @override
  Future<void> save(Profile profile) => throw StateError('disk full');
}

void main() {
  late SettingsCubit cubit;

  setUp(() async {
    await setUpEnv(nameA: 'Sumit', nameB: 'Sweta');
    cubit = getIt<SettingsCubit>()..start();
  });
  tearDown(() async {
    await cubit.close();
    await tearDownEnv();
  });

  Future<SettingsReady> ready() async =>
      await cubit.stream.firstWhere((s) => s is SettingsReady) as SettingsReady;

  test('shows the profile, the spending budget and 13 categories', () async {
    final s = await ready();
    expect(s.profile.nameA, 'Sumit');
    expect(s.budgetTotal, Paise.fromRupees(79000));
    expect(s.categoryCount, 13);
  });

  test('archiving a category lowers both figures', () async {
    final loan = await seeded('Loan');
    await categoriesRepo.upsert(loan.copyWith(archived: true));
    final s = await cubit.stream
        .firstWhere((s) => s is SettingsReady && s.categoryCount == 12)
        .then((s) => s as SettingsReady);
    expect(s.budgetTotal, Paise.fromRupees(34000));
  });

  test('toggles are stored', () async {
    await ready();
    await cubit.setFaceId(on: false);
    await cubit.setReminder(on: false);
    final p = await profile();
    expect((p.faceIdLock, p.reminderEnabled), (false, false));
  });

  test('a failing toggle write shows a toast and does not throw', () async {
    final failing = SettingsCubit(
      _FailingProfiles(),
      categoriesRepo,
      getIt<RecurringRepository>(),
      toasts,
    );
    await failing.setFaceId(on: false);
    expect(toasts.state?.kind, ToastKind.failed);
    toasts.dismiss();
    await failing.setReminder(on: false);
    expect(toasts.state?.kind, ToastKind.failed);
    await failing.close();
  });
}
