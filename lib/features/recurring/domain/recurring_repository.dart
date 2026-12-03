import 'package:kharcha/features/recurring/domain/recurring_rule.dart';

/// Reads and writes recurring rules. Deleted rules never appear in streams.
abstract class RecurringRepository {
  /// Live rules by day of month.
  Stream<List<RecurringRule>> watchAll();

  /// Inserts or updates [rule].
  Future<void> upsert(RecurringRule rule);

  /// Marks [id] deleted. Entries it generated stay.
  Future<void> softDelete(String id);

  /// Brings back a deleted rule, same id.
  Future<void> restore(String id);
}
