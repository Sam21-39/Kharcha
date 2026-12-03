import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/app_state.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/activity/presentation/bloc/activity_bloc.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_bloc.dart';
import 'package:kharcha/features/entries/presentation/cubit/edit_entry_cubit.dart';
import 'package:kharcha/features/home/presentation/cubit/home_cubit.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';

import '../../support/test_env.dart';

void main() {
  tearDown(getIt.reset);

  for (final env in Env.values) {
    test('configureDependencies resolves for ${env.name}', () {
      configureDependencies(env);
      expect(getIt<Clock>(), isA<Clock>());
      expect(getIt<AppState>(), same(getIt<AppState>()));
      expect(getIt<ToastCubit>(), same(getIt<ToastCubit>()));
    });
  }

  test('repositories and screen state resolve over the database', () async {
    await setUpEnv();
    addTearDown(tearDownEnv);
    expect(getIt<EntriesRepository>(), same(getIt<EntriesRepository>()));
    expect(getIt<CategoriesRepository>(), isA<CategoriesRepository>());
    expect(getIt<ProfileRepository>(), isA<ProfileRepository>());
    expect(getIt<HomeCubit>(), isNot(same(getIt<HomeCubit>())));
    expect(getIt<ActivityBloc>(), isA<ActivityBloc>());
    expect(getIt<AddEntryBloc>(), isA<AddEntryBloc>());
    expect(getIt<EditEntryCubit>(param1: 'x'), isA<EditEntryCubit>());
  });
}
