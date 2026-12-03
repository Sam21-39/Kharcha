import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/features/household/domain/profile.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/household/presentation/cubit/household_cubit.dart';
import 'package:kharcha/features/household/presentation/cubit/household_state.dart';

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
  late HouseholdCubit cubit;

  setUp(() async {
    await setUpEnv();
    cubit = getIt<HouseholdCubit>();
    await cubit.load();
  });
  tearDown(() async {
    await cubit.close();
    await tearDownEnv();
  });

  // Stores wait 500 ms after the last keystroke.
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 600));

  test('fresh install: loaded, empty, not valid, says why', () {
    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.valid, isFalse);
    expect(cubit.state.problem, 'Fill in both names.');
  });

  test('typing is stored once, after the pause, not per keystroke', () async {
    cubit.setNameA('Sumit');
    ['S', 'Sw', 'Swe', 'Sweta'].forEach(cubit.setNameB);
    expect((await profile()).nameB, '', reason: 'nothing stored mid-typing');
    await settle();
    expect((await profile()).nameB, 'Sweta');
  });

  test('closing the cubit saves a pending pair', () async {
    cubit
      ..setNameA('Sumit')
      ..setNameB('Sweta');
    await cubit.close();
    expect((await profile()).nameB, 'Sweta');
  });

  test('a failing write shows a toast and does not throw', () async {
    final failing = HouseholdCubit(_FailingProfiles(), toasts);
    await failing.load();
    failing
      ..setNameA('Sumit')
      ..setNameB('Sweta');
    await settle();
    expect(toasts.state?.kind, ToastKind.failed);
    await failing.close();
  });

  test('a pair is stored only when both names are valid', () async {
    cubit.setNameA('Sumit');
    await settle();
    expect((await profile()).nameA, '', reason: 'half a pair is not stored');
    cubit.setNameB('  Sweta ');
    await settle();
    final p = await profile();
    expect((p.nameA, p.nameB), ('Sumit', 'Sweta'));
  });

  test('two equal names are refused with a reason', () async {
    cubit
      ..setNameA('Sam')
      ..setNameB('sam');
    await settle();
    expect(cubit.state.valid, isFalse);
    expect(cubit.state.problem, isNotNull);
    expect((await profile()).nameA, '');
  });

  test('emptying a name keeps the last good pair', () async {
    cubit
      ..setNameA('Sumit')
      ..setNameB('Sweta');
    await settle();
    cubit.setNameB('');
    await settle();
    expect(cubit.state.valid, isFalse);
    expect((await getIt<ProfileRepository>().ensureProfile()).nameB, 'Sweta');
  });

  test('a rename reaches the payer names', () async {
    cubit
      ..setNameA('Sumit')
      ..setNameB('Sweta');
    await settle();
    cubit.setNameA('Sam');
    await settle();
    expect((await profile()).nameA, 'Sam');
  });
}
