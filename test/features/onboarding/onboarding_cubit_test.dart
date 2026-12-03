import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/app_state.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/budgets/domain/use_cases/parse_budget.dart';
import 'package:kharcha/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:kharcha/features/onboarding/presentation/cubit/onboarding_state.dart';

import '../../support/test_env.dart';

void main() {
  late OnboardingCubit cubit;

  setUp(() async {
    await setUpEnv();
    getIt<AppState>().onboarded = false;
    cubit = getIt<OnboardingCubit>();
    await cubit.load();
  });
  tearDown(() async {
    await cubit.close();
    await tearDownEnv();
  });

  test('budget fields: the design five plus the three left open (Q5)', () {
    expect(cubit.state.shown.map((c) => c.shortName), [
      'Rent',
      'Loan',
      'Groceries',
      'Bills',
      'Eating out',
      'Family',
      'Travel & gifts',
      'Other',
    ]);
    expect(cubit.state.drafts[cubit.state.shown.first.id], '10000');
    expect(cubit.state.drafts[cubit.state.shown[5].id], '');
    expect(cubit.state.spendTotal, Paise.fromRupees(79000));
    expect(cubit.state.savingsTotal, Paise.fromRupees(8000));
  });

  test('parseBudget: empty and 0 mean no budget, junk is invalid', () {
    expect(parseBudget(''), Paise.zero);
    expect(parseBudget('0'), Paise.zero);
    expect(parseBudget('₹5,000'), Paise.fromRupees(5000));
    expect(parseBudget('abc'), isNull);
    expect(parseBudget('-5'), isNull);
  });

  test('saveBudgets writes only what changed and the total follows', () async {
    final family = cubit.state.shown[5];
    cubit.setBudget(family.id, '3,000');
    expect(cubit.state.spendTotal, Paise.fromRupees(82000));
    expect(await cubit.saveBudgets(), isTrue);
    final stored = await seeded('Family');
    expect(stored.monthlyBudget, Paise.fromRupees(3000));
    expect((await seeded('Rent')).monthlyBudget, Paise.fromRupees(10000));
  });

  test('an unreadable field blocks saving and writes nothing', () async {
    cubit
      ..setBudget(cubit.state.shown.first.id, '1x')
      ..setBudget(cubit.state.shown[5].id, '500');
    expect(cubit.state.allValid, isFalse);
    expect(await cubit.saveBudgets(), isFalse);
    expect((await seeded('Family')).monthlyBudget, Paise.zero);
  });

  test('finish stores the toggles and flips the router flag', () async {
    cubit.setFaceId(on: false);
    await cubit.finish();
    final p = await profile();
    expect(p.onboarded, isTrue);
    expect(p.faceIdLock, isFalse);
    expect(p.reminderEnabled, isTrue);
    expect(getIt<AppState>().onboarded, isTrue);
  });

  test('a budget with paise shows and saves exactly', () async {
    final family = cubit.state.shown[5];
    cubit.setBudget(family.id, '1,450.50');
    expect(await cubit.saveBudgets(), isTrue);
    expect((await seeded('Family')).monthlyBudget, const Paise(145050));
    final again = getIt<OnboardingCubit>();
    await again.load();
    expect(again.state.drafts[family.id], '1450.50');
    await again.close();
  });
}
