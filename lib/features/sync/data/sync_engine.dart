import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/database/synced_writer.dart';
import 'package:kharcha/features/sync/data/sync_row_mapper.dart';
import 'package:kharcha/features/sync/domain/sync_gateway.dart';

/// How a push or pull ended. Anything unexpected throws instead.
enum SyncOutcome {
  ok,

  /// The server was unreachable. Pending writes stay queued.
  network,

  /// The session is gone. Stop retrying; the user must sign in again.
  authExpired,

  /// The server refused the batch and will refuse it again. Stop retrying;
  /// the rows stay queued.
  rejected,
}

/// Most rows in one `push_changes` call.
const kPushBatch = 200;

/// Most rows in one pull page.
const kPullPage = 500;

/// A pull starts this far before its cursor, so a transaction that committed
/// late with an earlier `server_updated_at` is not skipped. Applying a row is
/// idempotent, so seeing it twice is harmless.
const kPullOverlap = Duration(seconds: 10);

/// How far ahead of the local clock a stamp may be sent unchanged. The server
/// refuses more than a day (`bad_clock`); the hour is slack for clock skew.
const kMaxStampAhead = Duration(hours: 23);

/// Wait before retry number [attempts] (1-based): 2 s, doubling, 5 min cap.
Duration syncBackoff(int attempts) {
  final seconds = 2 << (attempts - 1).clamp(0, 8);
  return Duration(seconds: seconds > 300 ? 300 : seconds);
}

/// Moves the three synced tables between the local database and a
/// [SyncGateway], for the household in `local_profile`.
///
/// A run is `push` then `pull` ([sync]). Recurring generation must run after
/// a pull, never before (the recurring trigger owns that order): a rule's
/// entry may already exist on the other phone, edited or deleted.
class SyncEngine {
  new(
    this._db,
    this._gateway,
    this._writer,
    this._clock, {
    Future<void> Function(Duration)? sleep,
  }) : _sleep = sleep ?? Future<void>.delayed;

  final AppDatabase _db;
  final SyncGateway _gateway;
  final SyncedWriter _writer;
  final Clock _clock;
  final Future<void> Function(Duration) _sleep;

  /// The server's reason for the last rejected batch (a code such as
  /// `invalid_category`, no row contents); null after a run with none.
  String? lastRejected;

  late final Map<String, TableInfo<Table, dynamic>> _tables = {
    'categories': _db.categories,
    'recurring_rules': _db.recurringRules,
    'entries': _db.entries,
  };

  /// Push, then pull unless the push hit the network or the session. A
  /// rejected push still pulls: the batch stays queued, but the other phone's
  /// rows must not wait on it. Returns the worse of the two outcomes.
  Future<SyncOutcome> sync() async {
    lastRejected = null;
    final pushed = await push();
    if (pushed == SyncOutcome.network || pushed == SyncOutcome.authExpired) {
      return pushed;
    }
    final pulled = await pull();
    return _rank(pulled) > _rank(pushed) ? pulled : pushed;
  }

  static int _rank(SyncOutcome o) => switch (o) {
    SyncOutcome.ok => 0,
    SyncOutcome.rejected => 1,
    SyncOutcome.network => 2,
    SyncOutcome.authExpired => 3,
  };

  /// [push] again after [syncBackoff] on every network error, until it is
  /// done, the session expires or the server rejects the batch.
  // ponytail: no cancel; SyncCubit owns the loop's lifetime (M3-T10).
  Future<SyncOutcome> pushUntilSettled() async {
    while (true) {
      final outcome = await push();
      if (outcome != SyncOutcome.network) return outcome;
      final worst = await _maxAttempts();
      await _sleep(syncBackoff(worst));
    }
  }

  // ---- push ----------------------------------------------------------

  /// One pass over the outbox, tables in [kSyncTables] order, batches of at
  /// most [kPushBatch]. A row edited five times is sent once, in its latest
  /// state. Outbox rows are deleted only up to the highest `seq` read at the
  /// start, per batch, so writes queued during the pass stay for the next.
  ///
  /// On a network error every remaining outbox row gets `attempts + 1`.
  /// Rows of another household are dropped from the outbox unsent.
  Future<SyncOutcome> push() async {
    final household = await _household();
    if (household == null) return SyncOutcome.ok;
    final pending = await (_db.select(
      _db.outbox,
    )..orderBy([(o) => OrderingTerm.asc(o.seq)])).get();
    if (pending.isEmpty) return SyncOutcome.ok;
    final upTo = pending.last.seq;
    final ids = <String, Set<String>>{};
    for (final p in pending) {
      (ids[p.targetTable] ??= {}).add(p.rowId);
    }
    try {
      for (final name in kSyncTables) {
        for (final chunk in (ids[name] ?? {}).slices(kPushBatch)) {
          final rows = await _load(name, chunk, household);
          if (rows.isNotEmpty) await _gateway.pushChanges(name, rows);
          await (_db.delete(_db.outbox)..where(
                (o) =>
                    o.targetTable.equals(name) &
                    o.rowId.isIn(chunk) &
                    o.seq.isSmallerOrEqualValue(upTo),
              ))
              .go();
        }
      }
    } on SyncAuthException {
      return SyncOutcome.authExpired;
    } on SyncRejectedException catch (e) {
      lastRejected = e.message;
      return SyncOutcome.rejected;
    } on SyncNetworkException {
      await _db.customUpdate(
        'UPDATE outbox SET attempts = attempts + 1 WHERE seq <= ?1',
        variables: [Variable<int>(upTo)],
        updates: {_db.outbox},
      );
      return SyncOutcome.network;
    }
    return SyncOutcome.ok;
  }

  Future<List<Map<String, Object?>>> _load(
    String name,
    List<String> ids,
    String household,
  ) async {
    final table = _tables[name]!;
    final marks = [for (var i = 0; i < ids.length; i++) '?${i + 2}'].join(',');
    final rows = await _db
        .customSelect(
          'SELECT * FROM $name WHERE household_id = ?1 AND id IN ($marks)',
          variables: [
            Variable<String>(household),
            for (final id in ids) Variable<String>(id),
          ],
        )
        .get();
    final limit = _clock.now().toUtc().add(kMaxStampAhead);
    final out = <Map<String, Object?>>[];
    for (final r in rows) {
      final json =
          rowToJson(table, (table.map(r.data) as Insertable<Object?>?)!)
            // The server stamps this one itself and refuses it from a client.
            ..remove('server_updated_at');
      final stamp = DateTime.parse(json['client_modified_at']! as String);
      if (stamp.isAfter(limit)) {
        // The server rejects a stamp more than a day ahead (`bad_clock`).
        // A partner's clock may be hours ahead and a local edit then
        // outranks it, so only clamp near that limit, to the limit. Locally
        // too, so both sides keep the same instant.
        json['client_modified_at'] = limit.toIso8601String();
        await _db.customUpdate(
          'UPDATE $name SET client_modified_at = ?1 '
          'WHERE id = ?2 AND client_modified_at = ?3',
          variables: [
            Variable<DateTime>(limit),
            Variable<String>(json['id']! as String),
            Variable<DateTime>(stamp.toUtc()),
          ],
          updates: {table},
        );
      }
      out.add(json);
    }
    return out;
  }

  Future<int> _maxAttempts() async {
    final row = await _db
        .customSelect(
          'SELECT max(attempts) AS n FROM outbox',
          readsFrom: {_db.outbox},
        )
        .getSingle();
    return row.read<int?>('n') ?? 1;
  }

  // ---- pull ----------------------------------------------------------

  /// For each table in order: read pages from `cursor − 10 s`, ordered by
  /// `(server_updated_at, id)`, [kPullPage] at a time; apply each page and
  /// move the cursor in one transaction; stop on a short page.
  ///
  /// A remote row is applied when the local row is absent or has
  /// `client_modified_at` at or before the remote one, compared as instants.
  /// A pending local edit is kept only while strictly newer than the remote
  /// row; otherwise its push would lose anyway, so the remote row is applied
  /// and the id's outbox rows are dropped in the same transaction. (Skipping
  /// it would still advance the cursor and diverge for good.)
  /// Applying writes the table directly, not through [SyncedWriter].
  Future<SyncOutcome> pull() async {
    final household = await _household();
    if (household == null) return SyncOutcome.ok;
    try {
      for (final name in kSyncTables) {
        await _pullTable(name, household);
      }
    } on SyncAuthException {
      return SyncOutcome.authExpired;
    } on SyncRejectedException catch (e) {
      lastRejected = e.message;
      return SyncOutcome.rejected;
    } on SyncNetworkException {
      return SyncOutcome.network;
    } on FormatException {
      // A row or timestamp this build cannot read: retrying cannot help.
      return SyncOutcome.rejected;
    }
    return SyncOutcome.ok;
  }

  Future<void> _pullTable(String name, String household) async {
    final saved = await (_db.select(
      _db.syncState,
    )..where((s) => s.targetTable.equals(name))).getSingleOrNull();
    var cursor = saved?.lastPulledServerTime?.toUtc();
    var since = cursor?.subtract(kPullOverlap) ?? DateTime.utc(1970);
    String? afterId;
    while (true) {
      final page = await _gateway.pullSince(
        name,
        household,
        since: since,
        limit: kPullPage,
        afterId: afterId,
      );
      if (page.isEmpty) return;
      final last = page.last;
      final lastAt = _parse(last['server_updated_at']);
      await _db.transaction(() async {
        for (final remote in page) {
          await _apply(name, household, remote);
        }
        final seen = cursor;
        if (seen == null || lastAt.isAfter(seen)) {
          cursor = lastAt;
          await _db
              .into(_db.syncState)
              .insertOnConflictUpdate(
                SyncStateCompanion.insert(
                  targetTable: name,
                  lastPulledServerTime: Value(lastAt),
                ),
              );
        }
      });
      if (page.length < kPullPage) return;
      since = lastAt;
      afterId = last['id']! as String;
    }
  }

  Future<void> _apply(
    String name,
    String household,
    Map<String, Object?> remote,
  ) async {
    if (remote['household_id'] != household) return;
    final id = remote['id']! as String;
    final table = _tables[name]!;
    final local = await _db
        .customSelect(
          'SELECT * FROM $name WHERE id = ?1',
          variables: [Variable<String>(id)],
        )
        .getSingleOrNull();
    if (local != null &&
        _parse(remote['client_modified_at'])
            .isBefore(local.read<DateTime>('client_modified_at'))) {
      return;
    }
    final RawValuesInsertable<Never> row;
    try {
      row = rowFromJson(table, remote);
    } on FormatException catch (e) {
      throw SyncRejectedException('bad remote row: ${e.message}');
    }
    await _db.into(table).insertOnConflictUpdate(row);
    await (_db.delete(
      _db.outbox,
    )..where((o) => o.targetTable.equals(name) & o.rowId.equals(id))).go();
    if (name == 'recurring_rules' && local != null) {
      await _mergeSkipped(remote, local);
    }
  }

  /// `skipped_months` merges as a union, not last-write-wins: a skip made on
  /// one phone must survive an edit made on the other without seeing it.
  /// When the remote rule wins but this phone had skipped a month the remote
  /// lacks, the union is written back as a new local edit (new stamp, queued),
  /// which the next push carries to the server and the other phone.
  ///
  // ponytail: un-skip after sync is not supported (needs a product decision).
  /// Consequence: removing a skip (the Undo on "Skip this month") after it
  /// has synced is undone by any phone that still holds the skip. Undo works
  /// only before the skip reaches the other phone.
  Future<void> _mergeSkipped(
    Map<String, Object?> remote,
    QueryRow local,
  ) async {
    if (remote['deleted_at'] != null ||
        local.read<String?>('deleted_at') != null) {
      return;
    }
    final mine = (jsonDecode(local.read<String>('skipped_months')) as List)
        .cast<String>();
    final theirs = (remote['skipped_months']! as List).cast<String>();
    if (mine.every(theirs.contains)) return;
    final merged = {...theirs, ...mine}.toList()..sort();
    await _writer.upsert(
      _db.recurringRules,
      rowFromJson(_db.recurringRules, {...remote, 'skipped_months': merged}),
      remote['id']! as String,
    );
  }

  // ---- shared --------------------------------------------------------

  Future<String?> _household() async =>
      (await _db.select(_db.localProfile).getSingleOrNull())?.householdId;

  DateTime _parse(Object? v) => DateTime.parse(v! as String).toUtc();
}
