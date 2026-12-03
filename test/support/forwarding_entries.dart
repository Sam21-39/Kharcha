import 'package:kharcha/core/result/result.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';

/// Forwards to [inner]; set a hook to make one call fail or count calls.
class ForwardingEntries implements EntriesRepository {
  /// Wraps [inner].
  new(this.inner);

  /// The real repository.
  final EntriesRepository inner;

  /// Replaces [update] when set.
  Future<Result<void>> Function(Entry)? onUpdate;

  /// Replaces [softDelete] when set.
  Future<void> Function(String)? onSoftDelete;

  /// Replaces [watchById] when set.
  Stream<Entry?> Function(String)? onWatchById;

  /// Replaces [watchAll] when set.
  Stream<List<Entry>> Function()? onWatchAll;

  @override
  Future<void> create(Entry entry) => inner.create(entry);

  @override
  Future<void> createWithRule(Entry entry, RecurringRule rule) =>
      inner.createWithRule(entry, rule);

  @override
  Future<bool> exists(String id) => inner.exists(id);

  @override
  Future<int> createAbsent(List<Entry> entries) => inner.createAbsent(entries);

  @override
  Future<Result<void>> update(Entry entry) =>
      onUpdate?.call(entry) ?? inner.update(entry);

  @override
  Future<void> softDelete(String id) =>
      onSoftDelete?.call(id) ?? inner.softDelete(id);

  @override
  Future<void> restore(String id) => inner.restore(id);

  @override
  Stream<List<Entry>> watchMonth(MonthKey month) => inner.watchMonth(month);

  @override
  Stream<List<Entry>> watchAll() => onWatchAll?.call() ?? inner.watchAll();

  @override
  Stream<List<Entry>> watchDay(DateTime day) => inner.watchDay(day);

  @override
  Stream<Entry?> watchById(String id) =>
      onWatchById?.call(id) ?? inner.watchById(id);

  @override
  Stream<List<Entry>> search(String query) => inner.search(query);
}
