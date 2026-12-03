import 'package:clock/clock.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/recurring/domain/use_cases/occurrences.dart';

/// Adds the entries recurring rules owe up to today.
///
/// Ids come from [IdGenerator.recurringId], so both phones derive the same id
/// for the same rule and month. An id that already exists, deleted or edited
/// or not, is left alone: the entry is never recreated. All new entries and
/// their outbox rows commit in one transaction. Running again adds nothing.
@injectable
class GenerateRecurring {
  /// Creates the use case.
  new(this._rules, this._entries, this._ids, this._clock);

  final RecurringRepository _rules;
  final EntriesRepository _entries;
  final IdGenerator _ids;
  final Clock _clock;

  /// Returns how many entries were added.
  Future<int> call() async {
    final today = _clock.now();
    final rules = await _rules.watchAll().first;
    final due = [
      for (final r in rules)
        // A transfer template is never generated, whatever the row says.
        if (r.template.kind != Kind.transfer)
          for (final m in dueMonths(r, today))
            occurrenceEntry(r, m, _ids.recurringId(r.id, m)),
    ];
    final added = due.isEmpty ? 0 : await _entries.createAbsent(due);
    return added;
  }
}
