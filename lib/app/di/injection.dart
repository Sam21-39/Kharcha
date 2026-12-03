import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/app/di/injection.config.dart';

/// Build flavor. `dev` uses a separate bundle ID and database.
enum Env {
  /// Local Supabase stack, `dev.sumit.kharcha.dev`.
  dev,

  /// Cloud project, `dev.sumit.kharcha`.
  prod,
}

/// The service locator.
final GetIt getIt = GetIt.instance;

/// Registers everything for [env].
@InjectableInit()
void configureDependencies(Env env) => getIt.init(environment: env.name);
