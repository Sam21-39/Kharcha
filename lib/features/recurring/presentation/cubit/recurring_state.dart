import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';
import 'package:kharcha/features/recurring/domain/use_cases/occurrences.dart';

part 'recurring_state.freezed.dart';

/// What Recurring shows.
@freezed
abstract class RecurringState with _$RecurringState {
  /// Creates a state.
  const factory({
    @Default(false) bool loaded,
    DateTime? today,

    /// Live rules by day of month.
    @Default(<RecurringRule>[]) List<RecurringRule> rules,

    /// Every category, archived and deleted included: a rule keeps pointing
    /// at a category after it is archived.
    @Default(<Category>[]) List<Category> categories,
    @Default(PayerNames(nameA: '', nameB: '')) PayerNames names,
  }) = _RecurringState;
}

/// A rule and the date it next adds an entry.
typedef NextDue = ({RecurringRule rule, DateTime date});

/// Values derived from [RecurringState].
extension RecurringDerived on RecurringState {
  /// Expense rules.
  List<RecurringRule> get expenses =>
      rules.where((r) => r.template.kind == Kind.expense).toList();

  /// Income rules.
  List<RecurringRule> get income =>
      rules.where((r) => r.template.kind == Kind.income).toList();

  /// The category of [rule], if it has one.
  Category? categoryOf(RecurringRule rule) =>
      categories.where((c) => c.id == rule.template.categoryId).firstOrNull;

  /// What the row is called: its note, else category or source.
  String titleOf(RecurringRule rule) {
    final t = rule.template;
    final note = t.note?.trim() ?? '';
    if (note.isNotEmpty) return note;
    return categoryOf(rule)?.name ??
        t.incomeSource ??
        (t.kind == Kind.income ? 'Income' : 'Expense');
  }

  /// The rule that adds an entry soonest (the first one on a tie), or null
  /// when none will.
  NextDue? get next {
    final t = today;
    if (t == null) return null;
    NextDue? best;
    for (final r in rules) {
      final d = nextDue(r, t);
      if (d != null && (best == null || d.isBefore(best.date))) {
        best = (rule: r, date: dateOnly(d));
      }
    }
    return best;
  }
}
