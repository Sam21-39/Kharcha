import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/app/app.dart';
import 'package:kharcha/app/app_state.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/app_router.dart';

/// Shared entry for both flavors.
Future<void> bootstrap(Env env) async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies(env);
  runApp(App(router: buildRouter(getIt<AppState>())));
}
