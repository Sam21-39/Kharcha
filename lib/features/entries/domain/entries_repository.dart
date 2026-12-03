import 'package:kharcha/core/result/failure.dart';
import 'package:kharcha/core/result/result.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';

/// Reads and writes entries. Deleted entries never appear in streams.
abstract class EntriesRepository {
  /// Adds [entry].
  Future<void> create(Entry entry);

  /// Adds each of [entries] whose id is not in the table yet, deleted rows
  /// included, so a deleted or edited entry is never recreated. All or none
  /// is written, outbox rows too. Returns how many were added. Added rows
  /// carry the generated stamp (`kGeneratedStamp`), so they never win a sync
  /// merge against a row that already exists on the server.
  Future<int> createAbsent(List<Entry> entries);

  /// Adds [entry] and saves [rule] in one transaction: both or neither, so a
  /// crash cannot leave a rule that keeps adding entries for a lost save.
  Future<void> createWithRule(Entry entry, RecurringRule rule);

  /// Whether a row with [id] exists, deleted or not.
  Future<bool> exists(String id);

  /// Overwrites the live entry with the same id. A missing or deleted id
  /// gives [NotFoundFailure]; [restore] is the only way back from deleted.
  Future<Result<void>> update(Entry entry);

  /// Marks [id] deleted.
  Future<void> softDelete(String id);

  /// Brings back a deleted entry, same id.
  Future<void> restore(String id);

  /// Entries in [month], newest first.
  Stream<List<Entry>> watchMonth(MonthKey month);

  /// Every live entry, newest first.
  Stream<List<Entry>> watchAll();

  /// Entries on the calendar [day], newest first.
  Stream<List<Entry>> watchDay(DateTime day);

  /// One entry, or null if missing or deleted.
  Stream<Entry?> watchById(String id);

  /// Entries whose note contains [query] (any case) or whose amount equals
  /// [query] read as rupees, newest first.
  Stream<List<Entry>> search(String query);
}
