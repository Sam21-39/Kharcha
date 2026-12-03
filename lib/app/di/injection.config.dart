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
import 'package:kharcha/core/logging/sync_log.dart' as _i102;
import 'package:kharcha/core/share/file_sharer.dart' as _i195;
import 'package:kharcha/core/time/day_ticker.dart' as _i660;
import 'package:kharcha/core/toast/toast_cubit.dart' as _i115;
import 'package:kharcha/features/activity/presentation/bloc/activity_bloc.dart'
    as _i732;
import 'package:kharcha/features/budgets/presentation/cubit/budgets_cubit.dart'
    as _i634;
import 'package:kharcha/features/categories/domain/categories_repository.dart'
    as _i568;
import 'package:kharcha/features/categories/presentation/cubit/categories_cubit.dart'
    as _i394;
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
import 'package:kharcha/features/household/presentation/cubit/household_cubit.dart'
    as _i461;
import 'package:kharcha/features/import_export/presentation/cubit/export_cubit.dart'
    as _i405;
import 'package:kharcha/features/insights/presentation/cubit/insights_cubit.dart'
    as _i285;
import 'package:kharcha/features/onboarding/presentation/cubit/onboarding_cubit.dart'
    as _i206;
import 'package:kharcha/features/recurring/domain/recurring_repository.dart'
    as _i488;
import 'package:kharcha/features/recurring/domain/use_cases/generate_recurring.dart'
    as _i943;
import 'package:kharcha/features/recurring/presentation/cubit/recurring_cubit.dart'
    as _i1013;
import 'package:kharcha/features/settings/presentation/cubit/settings_cubit.dart'
    as _i447;
import 'package:kharcha/features/settle_up/presentation/cubit/settle_up_cubit.dart'
    as _i496;
import 'package:kharcha/features/sync/data/sync_engine.dart' as _i258;
import 'package:kharcha/features/sync/domain/sync_availability.dart' as _i1034;
import 'package:kharcha/features/sync/domain/sync_gateway.dart' as _i95;
import 'package:kharcha/features/sync/presentation/cubit/sync_cubit.dart'
    as _i308;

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
    gh.lazySingleton<_i195.FileSharer>(() => registerModule.fileSharer);
    gh.lazySingleton<_i266.IdGenerator>(() => registerModule.ids);
    gh.lazySingleton<_i95.SyncGateway>(() => registerModule.syncGateway);
    gh.lazySingleton<_i660.DayTicker>(() => _i660.DayTicker());
    gh.lazySingleton<_i115.ToastCubit>(() => _i115.ToastCubit());
    gh.lazySingleton<_i1034.SyncAvailability>(() => _i1034.SyncAvailability());
    gh.lazySingleton<_i74.ProfileRepository>(
      () => registerModule.profileRepository(
        gh<_i247.AppDatabase>(),
        gh<_i266.IdGenerator>(),
      ),
    );
    gh.lazySingleton<_i102.SyncLogger>(
      () =>
          registerModule.syncLogger(gh<_i247.AppDatabase>(), gh<_i454.Clock>()),
    );
    gh.factory<_i461.HouseholdCubit>(
      () => _i461.HouseholdCubit(
        gh<_i74.ProfileRepository>(),
        gh<_i115.ToastCubit>(),
      ),
    );
    gh.lazySingleton<_i357.SyncedWriter>(
      () => registerModule.syncedWriter(gh<_i247.AppDatabase>()),
    );
    gh.lazySingleton<_i258.SyncEngine>(
      () => registerModule.syncEngine(
        gh<_i247.AppDatabase>(),
        gh<_i95.SyncGateway>(),
        gh<_i357.SyncedWriter>(),
        gh<_i454.Clock>(),
      ),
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
    gh.lazySingleton<_i488.RecurringRepository>(
      () => registerModule.recurringRepository(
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
    gh.factory<_i206.OnboardingCubit>(
      () => _i206.OnboardingCubit(
        gh<_i568.CategoriesRepository>(),
        gh<_i74.ProfileRepository>(),
        gh<_i625.AppState>(),
        gh<_i115.ToastCubit>(),
      ),
    );
    gh.factory<_i634.BudgetsCubit>(
      () => _i634.BudgetsCubit(
        gh<_i568.CategoriesRepository>(),
        gh<_i878.EntriesRepository>(),
        gh<_i115.ToastCubit>(),
        gh<_i454.Clock>(),
      ),
    );
    gh.factory<_i285.InsightsCubit>(
      () => _i285.InsightsCubit(
        gh<_i878.EntriesRepository>(),
        gh<_i568.CategoriesRepository>(),
        gh<_i74.ProfileRepository>(),
        gh<_i454.Clock>(),
        gh<_i660.DayTicker>(),
      ),
    );
    gh.factory<_i1013.RecurringCubit>(
      () => _i1013.RecurringCubit(
        gh<_i488.RecurringRepository>(),
        gh<_i568.CategoriesRepository>(),
        gh<_i74.ProfileRepository>(),
        gh<_i878.EntriesRepository>(),
        gh<_i266.IdGenerator>(),
        gh<_i115.ToastCubit>(),
        gh<_i454.Clock>(),
        gh<_i660.DayTicker>(),
      ),
    );
    gh.factory<_i943.GenerateRecurring>(
      () => _i943.GenerateRecurring(
        gh<_i488.RecurringRepository>(),
        gh<_i878.EntriesRepository>(),
        gh<_i266.IdGenerator>(),
        gh<_i454.Clock>(),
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
        gh<_i488.RecurringRepository>(),
        gh<_i266.IdGenerator>(),
        gh<_i943.GenerateRecurring>(),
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
    gh.factory<_i447.SettingsCubit>(
      () => _i447.SettingsCubit(
        gh<_i74.ProfileRepository>(),
        gh<_i568.CategoriesRepository>(),
        gh<_i488.RecurringRepository>(),
        gh<_i115.ToastCubit>(),
      ),
    );
    gh.factory<_i405.ExportCubit>(
      () => _i405.ExportCubit(
        gh<_i878.EntriesRepository>(),
        gh<_i568.CategoriesRepository>(),
        gh<_i74.ProfileRepository>(),
        gh<_i195.FileSharer>(),
      ),
    );
    gh.factory<_i394.CategoriesCubit>(
      () => _i394.CategoriesCubit(
        gh<_i568.CategoriesRepository>(),
        gh<_i74.ProfileRepository>(),
        gh<_i266.IdGenerator>(),
      ),
    );
    gh.factory<_i496.SettleUpCubit>(
      () => _i496.SettleUpCubit(
        gh<_i878.EntriesRepository>(),
        gh<_i568.CategoriesRepository>(),
        gh<_i74.ProfileRepository>(),
        gh<_i266.IdGenerator>(),
        gh<_i115.ToastCubit>(),
        gh<_i454.Clock>(),
      ),
    );
    gh.lazySingleton<_i308.SyncCubit>(
      () => _i308.SyncCubit(
        gh<_i258.SyncEngine>(),
        gh<_i95.SyncGateway>(),
        gh<_i1034.SyncAvailability>(),
        gh<_i247.AppDatabase>(),
        gh<_i102.SyncLogger>(),
        gh<_i943.GenerateRecurring>(),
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
        gh<_i488.RecurringRepository>(),
        gh<_i943.GenerateRecurring>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i1004.RegisterModule {}
