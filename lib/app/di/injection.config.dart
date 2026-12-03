// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:clock/clock.dart' as _i454;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:kharcha/app/app_state.dart' as _i625;
import 'package:kharcha/app/di/register_module.dart' as _i1004;
import 'package:kharcha/core/database/app_database.dart' as _i247;
import 'package:kharcha/core/database/key_store.dart' as _i586;
import 'package:kharcha/core/database/synced_writer.dart' as _i357;
import 'package:kharcha/core/ids/id_generator.dart' as _i266;
import 'package:kharcha/core/toast/toast_cubit.dart' as _i115;
import 'package:kharcha/features/activity/presentation/bloc/activity_bloc.dart'
    as _i732;
import 'package:kharcha/features/categories/domain/categories_repository.dart'
    as _i568;
import 'package:kharcha/features/entries/domain/entries_repository.dart'
    as _i878;
import 'package:kharcha/features/entries/presentation/bloc/add_entry_bloc.dart'
    as _i678;
import 'package:kharcha/features/entries/presentation/cubit/edit_entry_cubit.dart'
    as _i953;
import 'package:kharcha/features/home/presentation/cubit/home_cubit.dart'
    as _i829;
import 'package:kharcha/features/household/domain/profile_repository.dart'
    as _i74;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.lazySingleton<_i625.AppState>(() => _i625.AppState());
    gh.lazySingleton<_i454.Clock>(() => registerModule.clock);
    gh.lazySingleton<_i586.KeyStore>(() => registerModule.keyStore);
    gh.lazySingleton<_i266.IdGenerator>(() => registerModule.ids);
    gh.lazySingleton<_i115.ToastCubit>(() => _i115.ToastCubit());
    gh.lazySingleton<_i74.ProfileRepository>(
      () => registerModule.profileRepository(
        gh<_i247.AppDatabase>(),
        gh<_i266.IdGenerator>(),
      ),
    );
    gh.lazySingleton<_i357.SyncedWriter>(
      () => registerModule.syncedWriter(gh<_i247.AppDatabase>()),
    );
    gh.lazySingleton<_i878.EntriesRepository>(
      () => registerModule.entriesRepository(
        gh<_i247.AppDatabase>(),
        gh<_i357.SyncedWriter>(),
      ),
    );
    gh.lazySingleton<_i568.CategoriesRepository>(
      () => registerModule.categoriesRepository(
        gh<_i247.AppDatabase>(),
        gh<_i357.SyncedWriter>(),
      ),
    );
    gh.factory<_i829.HomeCubit>(
      () => _i829.HomeCubit(
        gh<_i878.EntriesRepository>(),
        gh<_i568.CategoriesRepository>(),
        gh<_i74.ProfileRepository>(),
        gh<_i454.Clock>(),
      ),
    );
    gh.factory<_i732.ActivityBloc>(
      () => _i732.ActivityBloc(
        gh<_i878.EntriesRepository>(),
        gh<_i568.CategoriesRepository>(),
        gh<_i74.ProfileRepository>(),
        gh<_i266.IdGenerator>(),
        gh<_i454.Clock>(),
        gh<_i115.ToastCubit>(),
      ),
    );
    gh.factory<_i678.AddEntryBloc>(
      () => _i678.AddEntryBloc(
        gh<_i878.EntriesRepository>(),
        gh<_i568.CategoriesRepository>(),
        gh<_i74.ProfileRepository>(),
        gh<_i266.IdGenerator>(),
        gh<_i454.Clock>(),
        gh<_i115.ToastCubit>(),
      ),
    );
    gh.factoryParam<_i953.EditEntryCubit, String, dynamic>(
      (_id, _) => _i953.EditEntryCubit(
        _id,
        gh<_i878.EntriesRepository>(),
        gh<_i568.CategoriesRepository>(),
        gh<_i74.ProfileRepository>(),
        gh<_i115.ToastCubit>(),
        gh<_i454.Clock>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i1004.RegisterModule {}
