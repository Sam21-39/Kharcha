import 'package:drift/drift.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/database/synced_writer.dart';
import 'package:kharcha/core/money/amount_parser.dart';
import 'package:kharcha/core/result/failure.dart';
import 'package:kharcha/core/result/result.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/entries/data/entries_dao.dart';
import 'package:kharcha/features/entries/data/entry_mapper.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/recurring/data/recurring_mapper.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';

/// Drift-backed [EntriesRepository].
class EntriesRepositoryImpl implements EntriesRepository {
  /// Creates the repository.
  new(this._db, this._dao, this._writer);

  final AppDatabase _db;
  final EntriesDao _dao;
  final SyncedWriter _writer;

  @override
  Future<void> create(Entry entry) =>
      _writer.upsert(_db.entries, entryToCompanion(entry), entry.id);

  @override
  Future<void> createWithRule(Entry entry, RecurringRule rule) =>
      _db.transaction(() async {
        await _writer.upsert(
          _db.recurringRules,
          ruleToCompanion(rule),
          rule.id,
        );
        await create(entry);
      });

  @override
  Future<bool> exists(String id) async => await _dao.getAny(id) != null;

  @override
  Future<int> createAbsent(List<Entry> entries) => _db.transaction(() async {
    var added = 0;
    for (final e in entries) {
      if (await _dao.getAny(e.id) != null) continue;
      await _writer.upsert(
        _db.entries,
        entryToCompanion(e),
        e.id,
        stampAt: kGeneratedStamp,
      );
      added++;
    }
    return added;
  });

  @override
  Future<Result<void>> update(Entry entry) {
    return _db.transaction(() async {
      final row = await _dao.getAny(entry.id);
      if (row == null || row.deletedAt != null) {
        return const Err<void>(NotFoundFailure('Entry not found'));
      }
      await create(entry);
      return const Ok<void>(null);
    });
  }

  @override
  Future<void> softDelete(String id) => _writer.softDelete(_db.entries, id);

  @override
  Future<void> restore(String id) async {
    final row = await _dao.getAny(id);
    if (row == null) return;
    await _writer.upsert(
      _db.entries,
      row.toCompanion(true).copyWith(deletedAt: const Value(null)),
      id,
    );
  }

  @override
  Stream<List<Entry>> watchMonth(MonthKey month) => _dao
      .watchRange(month.startIso, month.endIso)
      .map((rows) => rows.map(entryFromRow).toList());

  @override
  Stream<List<Entry>> watchAll() =>
      _dao.watchAll().map((rows) => rows.map(entryFromRow).toList());

  @override
  Stream<List<Entry>> watchDay(DateTime day) {
    final d = dateOnly(day);
    return _dao
        .watchRange(toIsoDate(d), toIsoDate(d.add(const Duration(days: 1))))
        .map((rows) => rows.map(entryFromRow).toList());
  }

  @override
  Stream<Entry?> watchById(String id) =>
      _dao.watchById(id).map((r) => r == null ? null : entryFromRow(r));

  @override
  Stream<List<Entry>> search(String query) {
    final paise = switch (parseAmount(query)) {
      Ok(:final value) => value,
      Err() => null,
    };
    return _dao
        .search(query, paise)
        .map((rows) => rows.map(entryFromRow).toList());
  }
}
