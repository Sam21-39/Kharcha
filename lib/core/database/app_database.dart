import 'dart:io';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart';
import 'package:drift/isolate.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:kharcha/core/database/key_store.dart';
import 'package:kharcha/core/database/tables/categories.dart';
import 'package:kharcha/core/database/tables/entries.dart';
import 'package:kharcha/core/database/tables/local_profile.dart';
import 'package:kharcha/core/database/tables/recurring_rules.dart';
import 'package:kharcha/core/database/tables/sync_tables.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart';

part 'app_database.g.dart';

/// Encrypted local store. Schema version 2 (2 added `sync_log`).
@DriftDatabase(
  tables: [
    Categories,
    Entries,
    RecurringRules,
    Outbox,
    SyncState,
    LocalProfile,
    SyncLog,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Wraps [e]. Tests pass `NativeDatabase.memory()`.
  new(super.e, {this.recoveredFromUnreadable = false});

  new _connect(File file, String hexKey, {bool recovered = false})
    : this(
        NativeDatabase.createInBackground(
          file,
          setup: (raw) => configureConnection(raw, hexKey),
        ),
        recoveredFromUnreadable: recovered,
      );

  /// Keys the connection and turns foreign keys on. Throws [StateError] when
  /// sqlite3mc is not the linked library (the build hook is not active), and
  /// [ArgumentError] when [hexKey] is not 64 lowercase hex characters.
  ///
  /// `PRAGMA hexkey` hands sqlite3mc the 32 key bytes as the passphrase of its
  /// default cipher (chacha20), which derives the cipher key from them; every
  /// byte counts, NULs included. We do not use `PRAGMA key = "x'..'"`: under
  /// chacha20 that is not a raw key, only the 67-character text `x'..'` taken
  /// as a passphrase, and it would turn into a raw key if the cipher changed.
  /// The choice is fixed once real data exists.
  @visibleForTesting
  static void configureConnection(CommonDatabase raw, String hexKey) {
    if (raw.select('PRAGMA cipher;').isEmpty) {
      throw StateError('sqlite3mc cipher missing: build hook not active');
    }
    if (!_hexKey.hasMatch(hexKey)) {
      throw ArgumentError.value(hexKey.length, 'hexKey', 'need 64 hex chars');
    }
    raw
      ..execute("PRAGMA hexkey = '$hexKey';")
      ..execute('PRAGMA foreign_keys = ON;');
  }

  static final _hexKey = RegExp(r'^[0-9a-f]{64}$');

  /// True when [open] set an unreadable file aside and started fresh, so the
  /// app can tell the user.
  final bool recoveredFromUnreadable;

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(syncLog);
    },
  );

  /// Opens `<Application Support>/kharcha.db` (or [directory]) with the key
  /// from [keys]. A file that is not a database under that key (SQLite result
  /// 26), or any file when no key is stored, is renamed with its `-journal`,
  /// `-wal` and `-shm` sidecars to `<name>.unreadable-<epochSeconds>`, never
  /// deleted and never over an earlier one. Every other failure (cipher
  /// missing, busy, I/O, disk full) is rethrown and leaves the file alone.
  static Future<AppDatabase> open(KeyStore keys, {Directory? directory}) async {
    final dir = directory ?? await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, 'kharcha.db'));

    final storedKey = await keys.read();
    if (file.existsSync() && storedKey != null) {
      final db = AppDatabase._connect(file, storedKey);
      try {
        await db.customSelect('SELECT count(*) FROM sqlite_master').get();
        return db;
      } on Object catch (e) {
        await db.close().catchError((_) {});
        // The background isolate wraps what setup or the query threw.
        final cause = e is DriftRemoteException ? e.remoteCause : e;
        if (cause is! SqliteException || cause.resultCode != 26) rethrow;
      }
    }
    var recovered = false;
    if (file.existsSync()) {
      _setAside(file);
      recovered = true;
    }
    final key = storedKey ?? await keys.readOrCreate();
    return AppDatabase._connect(file, key, recovered: recovered);
  }

  static const _sidecars = ['', '-journal', '-wal', '-shm'];

  static void _setAside(File file) {
    final seconds = clock.now().millisecondsSinceEpoch ~/ 1000;
    String target(String sidecar, String tag) =>
        '${file.path}$sidecar.unreadable-$tag';
    var tag = '$seconds';
    for (
      var n = 1;
      _sidecars.any((s) => File(target(s, tag)).existsSync());
      n++
    ) {
      tag = '$seconds-$n';
    }
    for (final s in _sidecars) {
      final f = File('${file.path}$s');
      if (f.existsSync()) f.renameSync(target(s, tag));
    }
  }
}
