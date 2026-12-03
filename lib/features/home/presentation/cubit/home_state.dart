import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/budgets/domain/budget_banner.dart';
import 'package:kharcha/features/budgets/domain/budget_line.dart';
import 'package:kharcha/features/budgets/domain/month_summary.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';

part 'home_state.freezed.dart';

/// What Home shows.
@freezed
sealed class HomeState with _$HomeState {
  /// Before the first data arrives.
  const factory loading() = HomeLoading;

  /// Numbers and lists for [month].
  const factory ready({
    required MonthKey month,
    required DateTime today,
    required MonthSummary summary,

    /// The month's spending budget (what `left` is measured from).
    required Paise budget,
    required List<BudgetLine> budgets,

    /// The single banner (C18), or null.
    required BudgetBanner? banner,

    /// Today's entries in the current month, else the month's latest.
    required List<Entry> recent,

    /// Every category, deleted and archived included, to label rows.
    required List<Category> categories,
    required PayerNames names,

    /// True when the month has no entries at all.
    required bool isEmpty,
  }) = HomeReady;
}
