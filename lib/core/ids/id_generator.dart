import 'package:kharcha/core/time/month_key.dart';
import 'package:uuid/uuid.dart';

/// Fixed namespace for recurring-entry ids. Never change it: both phones
/// must derive the same id for the same rule and month.
const kRecurringNamespace = '6f1c2a4e-8b7d-5c39-9e0a-4d2b7f1a3c58';

/// Creates entity ids.
class IdGenerator {
  /// Creates a generator.
  new([Uuid? uuid]) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  /// Fresh time-ordered id (UUIDv7).
  String newId() => _uuid.v7();

  /// Deterministic id (UUIDv5) of the entry a rule creates for [month].
  String recurringId(String ruleId, MonthKey month) =>
      _uuid.v5(kRecurringNamespace, '$ruleId|$month');
}
