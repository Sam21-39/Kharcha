import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/money/amount_parser.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/result/result.dart';
import 'package:kharcha/features/activity/presentation/bloc/activity_event.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';

part 'activity_state.freezed.dart';

/// What Activity shows. [days] and [noResults] are derived from the rest.
@freezed
abstract class ActivityState with _$ActivityState {
  /// Creates a state.
  const factory({
    required DateTime today,
    @Default(false) bool loaded,

    /// Applied search text, trimmed; empty means no search.
    @Default('') String query,
    @Default(ActivityFilter.all) ActivityFilter filter,

    /// Every live entry, newest first.
    @Default(<Entry>[]) List<Entry> entries,

    /// Every category, deleted and archived included, to label and search.
    @Default(<Category>[]) List<Category> categories,
    @Default(PayerNames(nameA: '', nameB: '')) PayerNames names,
  }) = _ActivityState;
}

/// One day of entries.
class ActivityDay {
  /// Creates a day.
  const new(this.day, this.entries, this.spent, this.income);

  /// Calendar day at UTC midnight.
  final DateTime day;

  /// Entries of the day, newest first.
  final List<Entry> entries;

  /// Sum of the day's expenses.
  final Paise spent;

  /// Sum of the day's income.
  final Paise income;

  /// Income minus spend: positive is a day that added money.
  Paise get net => income - spent;
}

/// Filtering and grouping of [ActivityState].
extension ActivityDerived on ActivityState {
  /// Entries passing the filter chip and the search, grouped by day.
  List<ActivityDay> get days {
    final shown = entries.where(_passes).toList();
    final byDay = <DateTime, List<Entry>>{};
    for (final e in shown) {
      (byDay[e.occurredOn] ??= []).add(e);
    }
    Paise sum(List<Entry> list, Kind kind) =>
        list.where((e) => e.kind == kind).map((e) => e.amount).sum;
    return [
      for (final MapEntry(:key, :value) in byDay.entries)
        ActivityDay(
          key,
          value,
          sum(value, Kind.expense),
          sum(value, Kind.income),
        ),
    ];
  }

  /// A search is active and nothing matches it.
  bool get noResults => query.isNotEmpty && days.isEmpty;

  bool _passes(Entry e) {
    final byFilter = switch (filter) {
      ActivityFilter.all => true,
      ActivityFilter.expenses => e.kind == Kind.expense,
      ActivityFilter.income => e.kind == Kind.income,
      ActivityFilter.payerA => e.payer == Payer.a,
      ActivityFilter.payerB => e.payer == Payer.b,
    };
    return byFilter && (query.isEmpty || _matches(e));
  }

  // Note, amount, payer name, category name and income source. Blank queries
  // never get here (query is empty then).
  bool _matches(Entry e) {
    final q = query.toLowerCase();
    bool has(String? text) => text != null && text.toLowerCase().contains(q);
    final amount = switch (parseAmount(query)) {
      Ok(:final value) => value,
      Err() => null,
    };
    final cat = categories.where((c) => c.id == e.categoryId).firstOrNull;
    return has(e.note) ||
        has(e.incomeSource) ||
        has(names.name(e.payer)) ||
        has(cat?.name) ||
        has(cat?.shortName) ||
        (amount != null && e.amount == amount);
  }
}
