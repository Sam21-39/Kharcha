import 'package:drift/drift.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/database/synced_writer.dart';
import 'package:kharcha/features/recurring/data/recurring_dao.dart';
import 'package:kharcha/features/recurring/data/recurring_mapper.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';

/// Drift-backed [RecurringRepository].
class RecurringRepositoryImpl implements RecurringRepository {
  /// Creates the repository.
  new(this._db, this._dao, this._writer);

  final AppDatabase _db;
  final RecurringDao _dao;
  final SyncedWriter _writer;

  @override
  Stream<List<RecurringRule>> watchAll() =>
      _dao.watchLive().map((rows) => rows.map(ruleFromRow).toList());

  @override
  Future<void> upsert(RecurringRule rule) =>
      _writer.upsert(_db.recurringRules, ruleToCompanion(rule), rule.id);

  @override
  Future<void> softDelete(String id) =>
      _writer.softDelete(_db.recurringRules, id);

  @override
  Future<void> restore(String id) async {
    final row = await _dao.getAny(id);
    if (row == null) return;
    await _writer.upsert(
      _db.recurringRules,
      row.toCompanion(true).copyWith(deletedAt: const Value(null)),
      id,
    );
  }
}
