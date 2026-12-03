import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/app/router/routes.dart';
import 'package:kharcha/core/logging/sync_log.dart';

import '../../support/pump_app.dart';
import '../../support/test_env.dart';

void main() {
  setUp(setUpEnv);
  tearDown(tearDownEnv);

  testWidgets('shows status, waiting changes and the recent runs', (t) async {
    await t.runAsync(
      () => getIt<SyncLogger>().add(
        kind: 'sync',
        outcome: 'network',
        pendingBefore: 3,
        pendingAfter: 3,
      ),
    );
    await pumpApp(t, Routes.diagnostics);
    expect(find.text('Diagnostics'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
    expect(find.text('Never'), findsOneWidget);
    expect(find.text('Retry now'), findsOneWidget);
    expect(find.text('network'), findsOneWidget);
    expect(find.text('Drop stuck row'), findsNothing);
  });
}
