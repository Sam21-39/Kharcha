import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/app_state.dart';
import 'package:kharcha/app/di/injection.dart';

void main() {
  tearDown(getIt.reset);

  for (final env in Env.values) {
    test('configureDependencies resolves for ${env.name}', () {
      configureDependencies(env);
      expect(getIt<Clock>(), isA<Clock>());
      expect(getIt<AppState>(), same(getIt<AppState>()));
    });
  }
}
