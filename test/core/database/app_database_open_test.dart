import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/database/key_store.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqlite3/common.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

class FakeKeyStore implements KeyStore {
  new([this.key]);
  String? key;

  @override
  Future<String?> read() async => key;

  @override
  Future<String> readOrCreate() async => key ??= 'ab' * 32;
}

class MockRaw extends Mock implements CommonDatabase;

final String keyA = '11' * 32;
final String keyB = '22' * 32;

Future<void> addRow(AppDatabase db, String id) => db.customStatement(
  'INSERT INTO categories '
  '(id, household_id, name, short_name, icon, grp, client_modified_at) '
  "VALUES ('$id', 'h', 'n', 's', 'i', 'essential', '2026-12-03T00:00:00Z')",
);

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('kharcha_db'));
  tearDown(() => dir.deleteSync(recursive: true));

  File dbFile() => File('${dir.path}/kharcha.db');
  List<File> unreadable() => dir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.contains('.unreadable-'))
      .toList();

  test('creates the file, persists data, reopens with the same key', () async {
    final db = await AppDatabase.open(FakeKeyStore(keyA), directory: dir);
    expect(db.recoveredFromUnreadable, isFalse);
    await addRow(db, 'c1');
    await db.close();

    final again = await AppDatabase.open(FakeKeyStore(keyA), directory: dir);
    expect(again.recoveredFromUnreadable, isFalse);
    expect(await again.select(again.categories).get(), hasLength(1));
    await again.close();
    expect(unreadable(), isEmpty);
  });

  test('first launch with no stored key creates and stores one', () async {
    final keys = FakeKeyStore();
    final db = await AppDatabase.open(keys, directory: dir);
    expect(keys.key, isNotNull);
    expect(keys.key, hasLength(64));
    await db.close();
  });

  test('system sqlite3 CLI cannot read the file', () async {
    final db = await AppDatabase.open(FakeKeyStore(keyA), directory: dir);
    await addRow(db, 'c1');
    await db.close();

    final bytes = dbFile().readAsBytesSync();
    expect(String.fromCharCodes(bytes.take(15)), isNot('SQLite format 3'));

    final r = await Process.run('sqlite3', [
      dbFile().path,
      'SELECT count(*) FROM sqlite_master;',
    ]);
    expect(r.exitCode, isNot(0));
    expect('${r.stderr}', contains('not a database'));
  }, skip: Platform.isMacOS || Platform.isLinux ? false : 'needs sqlite3 CLI');

  test('wrong key renames the file, never deletes it', () async {
    final db = await AppDatabase.open(FakeKeyStore(keyA), directory: dir);
    await addRow(db, 'c1');
    await db.close();
    final original = dbFile().readAsBytesSync();

    final reopened = await AppDatabase.open(FakeKeyStore(keyB), directory: dir);
    expect(reopened.recoveredFromUnreadable, isTrue);
    expect(await reopened.select(reopened.categories).get(), isEmpty);
    await reopened.close();

    final kept = unreadable();
    expect(kept, hasLength(1));
    expect(kept.single.readAsBytesSync(), original);

    final fresh = await AppDatabase.open(FakeKeyStore(keyB), directory: dir);
    expect(fresh.recoveredFromUnreadable, isFalse);
    await fresh.close();
  });

  test('file present but key missing renames and makes a new key', () async {
    final db = await AppDatabase.open(FakeKeyStore(keyA), directory: dir);
    await addRow(db, 'c1');
    await db.close();

    final keys = FakeKeyStore();
    final reopened = await AppDatabase.open(keys, directory: dir);
    expect(reopened.recoveredFromUnreadable, isTrue);
    expect(keys.key, isNotNull);
    await reopened.close();
    expect(unreadable(), hasLength(1));
  });

  test('a failure that is not "not a database" rethrows, no rename', () async {
    final db = await AppDatabase.open(FakeKeyStore(keyA), directory: dir);
    await addRow(db, 'c1');
    await db.close();
    final original = dbFile().readAsBytesSync();

    // A malformed key makes setup throw ArgumentError, not SqliteException 26.
    await expectLater(
      AppDatabase.open(FakeKeyStore('not-hex'), directory: dir),
      throwsA(anything),
    );
    expect(unreadable(), isEmpty);
    expect(dbFile().readAsBytesSync(), original);
  });

  test('sidecars move with the file; earlier set-asides are kept', () async {
    final db = await AppDatabase.open(FakeKeyStore(keyA), directory: dir);
    await addRow(db, 'c1');
    await db.close();
    final original = dbFile().readAsBytesSync();
    for (final s in ['-journal', '-wal', '-shm']) {
      File('${dir.path}/kharcha.db$s').writeAsBytesSync([]);
    }

    final at = DateTime.utc(2026, 12, 3, 10);
    Future<void> reopenWith(String key) async {
      final db = await withClock(
        Clock.fixed(at),
        () => AppDatabase.open(FakeKeyStore(key), directory: dir),
      );
      expect(db.recoveredFromUnreadable, isTrue, reason: key);
      await addRow(db, 'fresh'); // creates the file; opening is lazy
      await db.close();
    }

    final t = at.millisecondsSinceEpoch ~/ 1000;
    await reopenWith(keyB);
    for (final s in ['', '-journal', '-wal', '-shm']) {
      expect(File('${dir.path}/kharcha.db$s.unreadable-$t').existsSync(), true);
    }
    expect(
      File('${dir.path}/kharcha.db.unreadable-$t').readAsBytesSync(),
      original,
    );
    expect(File('${dir.path}/kharcha.db-wal').existsSync(), isFalse);

    // Same second, wrong key again: the first set must survive.
    await reopenWith(keyA);
    expect(
      File('${dir.path}/kharcha.db.unreadable-$t').readAsBytesSync(),
      original,
    );
    expect(File('${dir.path}/kharcha.db.unreadable-$t-1').existsSync(), true);
    expect(unreadable(), hasLength(5));
  });

  test('key is the 32 bytes via PRAGMA hexkey; every byte counts', () async {
    final db = await AppDatabase.open(FakeKeyStore(keyA), directory: dir);
    await addRow(db, 'c1');
    await db.close();

    String tryKey(String pragma) {
      final raw = sql.sqlite3.open(dbFile().path);
      try {
        raw.execute(pragma);
        final n = raw.select('SELECT count(*) c FROM sqlite_master');
        return '${n.single['c']}';
      } on SqliteException catch (e) {
        return 'err${e.resultCode}';
      } finally {
        raw.close();
      }
    }

    expect(tryKey("PRAGMA hexkey = '$keyA';"), isNot(startsWith('err')));
    // Under chacha20 the x'..' spelling is a different (passphrase) key.
    expect(tryKey('PRAGMA key = "x\'$keyA\'";'), 'err26');
    expect(tryKey("PRAGMA hexkey = '${keyA.substring(0, 62)}12';"), 'err26');
    expect(tryKey("PRAGMA hexkey = '12${keyA.substring(2)}';"), 'err26');
  });

  test('configureConnection throws without a cipher, in every mode', () {
    final raw = MockRaw();
    when(() => raw.select('PRAGMA cipher;'))
        .thenReturn(sql.ResultSet([], [], []));
    expect(
      () => AppDatabase.configureConnection(raw, keyA),
      throwsA(isA<StateError>()),
    );
    verifyNever(() => raw.execute(any()));
  });

  test('configureConnection rejects anything but 64 lowercase hex', () {
    final raw = MockRaw();
    when(() => raw.select('PRAGMA cipher;')).thenReturn(
      sql.ResultSet(['cipher'], [null], [
        ['chacha20'],
      ]),
    );
    for (final bad in [
      '',
      'ab' * 31,
      'ab' * 33,
      'AB' * 32,
      'zz' * 32,
      "${'ab' * 31}';--",
    ]) {
      expect(
        () => AppDatabase.configureConnection(raw, bad),
        throwsArgumentError,
        reason: bad,
      );
    }
    verifyNever(() => raw.execute(any()));
  });
}
