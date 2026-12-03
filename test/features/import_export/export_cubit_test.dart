import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/share/file_sharer.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/import_export/presentation/cubit/export_cubit.dart';
import 'package:kharcha/features/import_export/presentation/cubit/export_state.dart';

import '../../support/test_env.dart';

class _FakeSharer extends FileSharer {
  const new(this.log, {this.fail = false});

  final List<Map<String, String>> log;
  final bool fail;

  @override
  Future<void> share(Map<String, String> files, {Rect? origin}) async {
    if (fail) throw StateError('no share sheet');
    log.add(files);
  }
}

class _PathSharer extends FileSharer {
  const new(String dir, this.onPresent) : super(dir: dir);

  final void Function(List<String>) onPresent;

  @override
  Future<void> present(List<String> paths, {Rect? origin}) async =>
      onPresent(paths);
}

void main() {
  setUp(() async {
    await setUpEnv(nameA: 'Sumit', nameB: 'Sweta');
    final c = await seeded('Groceries');
    await entriesRepo.create(
      expense('e1', categoryId: c.id, rupees: 450, note: 'Vegetables'),
    );
  });
  tearDown(tearDownEnv);

  ExportCubit cubitWith(_FakeSharer sharer) =>
      ExportCubit(entriesRepo, categoriesRepo, getIt(), sharer);

  test('one share of two named files', () async {
    final log = <Map<String, String>>[];
    final cubit = cubitWith(_FakeSharer(log));
    await cubit.export(const MonthKey(2026, 12), const MonthKey(2026, 12));
    expect(cubit.state, isA<ExportIdle>());
    expect(log, hasLength(1));
    expect(log.single.keys, [
      'kharcha-expenses-2026-12.csv',
      'kharcha-income-2026-12.csv',
    ]);
    expect(log.single.values.first, contains('Vegetables'));
    await cubit.close();
  });

  test('a backwards range is swapped, not empty', () async {
    final log = <Map<String, String>>[];
    final cubit = cubitWith(_FakeSharer(log));
    await cubit.export(const MonthKey(2026, 12), const MonthKey(2026, 11));
    expect(log.single.keys.first, 'kharcha-expenses-2026-11_2026-12.csv');
    expect(log.single.values.first, contains('Vegetables'));
    await cubit.close();
  });

  test('a soft-deleted entry is not exported', () async {
    final c = await seeded('Groceries');
    await entriesRepo.create(
      expense('e2', categoryId: c.id, rupees: 99, note: 'Mistake'),
    );
    await entriesRepo.softDelete('e2');
    final log = <Map<String, String>>[];
    final cubit = cubitWith(_FakeSharer(log));
    await cubit.export(const MonthKey(2026, 12), const MonthKey(2026, 12));
    expect(log.single.values.first, isNot(contains('Mistake')));
    expect(log.single.values.first, contains('Vegetables'));
    await cubit.close();
  });

  test('FileSharer deletes its temp files after the sheet returns', () async {
    final dir = Directory.systemTemp.createTempSync('kharcha_share');
    addTearDown(() => dir.deleteSync(recursive: true));
    final seen = <bool>[];
    final sharer = _PathSharer(dir.path, (paths) {
      seen.addAll(paths.map((p) => File(p).existsSync()));
    });
    await sharer.share({'a.csv': 'x', 'b.csv': 'y'});
    expect(seen, [true, true], reason: 'files exist while the sheet is open');
    expect(dir.listSync(), isEmpty);
    final failing = _PathSharer(dir.path, (_) => throw StateError('x'));
    await expectLater(failing.share({'a.csv': 'x'}), throwsStateError);
    expect(dir.listSync(), isEmpty, reason: 'also on failure');
  });

  test('a failing share ends in error and can be retried', () async {
    final cubit = cubitWith(const _FakeSharer([], fail: true));
    await cubit.export(const MonthKey(2026, 12), const MonthKey(2026, 12));
    expect(cubit.state, isA<ExportError>());
    await cubit.export(const MonthKey(2026, 12), const MonthKey(2026, 12));
    expect(cubit.state, isA<ExportError>());
    await cubit.close();
  });
}
