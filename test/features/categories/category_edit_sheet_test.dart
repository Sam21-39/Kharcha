import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:kharcha/features/categories/presentation/widgets/category_edit_sheet.dart';

import '../../support/test_env.dart';

void main() {
  setUp(setUpEnv);
  tearDown(tearDownEnv);

  testWidgets('a double tap on Save adds one category', (t) async {
    final cubit = getIt<CategoriesCubit>()..start();
    addTearDown(cubit.close);
    await t.runAsync(() => cubit.stream.firstWhere((s) => s.loaded));
    unmountAfter(t);
    await t.pumpWidget(
      CupertinoApp(
        home: Builder(
          builder: (context) => CupertinoButton(
            onPressed: () => showCategoryEditor(context, cubit: cubit),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(CupertinoTextField).first, 'Pets');
    await t.enterText(find.byType(CupertinoTextField).last, 'Pets');
    await t.tap(find.text('Save'));
    await t.tap(find.text('Save'));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await t.pumpAndSettle();
    final all = await t.runAsync(() => categoriesRepo.watchAll().first);
    expect(all!.where((c) => c.shortName == 'Pets'), hasLength(1));
  });
}
