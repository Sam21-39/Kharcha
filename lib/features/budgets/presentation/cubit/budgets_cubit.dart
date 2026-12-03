import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/budgets/domain/use_cases/budget_lines.dart';
import 'package:kharcha/features/budgets/domain/use_cases/compute_month_summary.dart';
import 'package:kharcha/features/budgets/domain/use_cases/pick_banner.dart';
import 'package:kharcha/features/budgets/presentation/cubit/budgets_state.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/import_export/domain/use_cases/export_csv.dart';

/// Budgets for the current month. The list page calls [start]; the editor
/// sheet makes its own instance and calls [loadForEdit].
// ponytail: always the current month; Home's month-back does not carry over.
@injectable
class BudgetsCubit extends Cubit<BudgetsState> {
  /// Creates the cubit.
  new(this._categories, this._entries, this._toasts, this._clock)
    : super(const BudgetsState());

  final CategoriesRepository _categories;
  final EntriesRepository _entries;
  final ToastCubit _toasts;
  final Clock _clock;

  List<Entry>? _monthEntries;
  List<Category>? _cats;
  StreamSubscription<List<Entry>>? _entriesSub;
  StreamSubscription<List<Category>>? _catsSub;

  /// Starts watching this month. A second call restarts cleanly.
  void start() {
    unawaited(_entriesSub?.cancel());
    unawaited(_catsSub?.cancel());
    final month = MonthKey.fromDate(_clock.now());
    _catsSub = _categories.watchAll(includeDeleted: true).listen((c) {
      _cats = c;
      _publish(month);
    });
    _entriesSub = _entries.watchMonth(month).listen((e) {
      _monthEntries = e;
      _publish(month);
    });
  }

  void _publish(MonthKey month) {
    final entries = _monthEntries;
    final cats = _cats;
    if (entries == null || cats == null) return;
    final today = dateOnly(_clock.now());
    final summary = computeMonthSummary(
      monthEntries: entries,
      cats: cats,
      today: today,
      month: month,
    );
    final lines = budgetLines(monthEntries: entries, cats: cats);
    emit(
      state.copyWith(
        loaded: true,
        month: month,
        lines: lines,
        categories: [for (final l in lines) l.category],
        banner: pickBanner(
          lines: lines,
          summary: summary,
          budget: summary.spent + summary.left,
          daysLeft: daysLeftIn(month, today),
        ),
      ),
    );
  }

  /// Reads the categories once and fills one field per category.
  Future<void> loadForEdit() async {
    final cats = (await _categories.watchAll().first)
        .where((c) => !c.archived)
        .toList();
    if (isClosed) return;
    emit(
      state.copyWith(
        loaded: true,
        month: MonthKey.fromDate(_clock.now()),
        categories: cats,
        drafts: {
          for (final c in cats)
            c.id: c.monthlyBudget.value == 0 ? '' : csvAmount(c.monthlyBudget),
        },
      ),
    );
  }

  /// Sets the text of the field for category [id].
  void setDraft(String id, String text) =>
      emit(state.copyWith(drafts: {...state.drafts, id: text}));

  /// Writes the budgets that changed in one transaction. False if a field
  /// does not read or the write failed (a toast says so; nothing was
  /// written). True when saved, or when nothing changed.
  Future<bool> save() async {
    if (!state.allValid || state.saving) return false;
    final changed = {
      for (final c in state.categories)
        if (state.budgetOf(c) != c.monthlyBudget) c.id: state.budgetOf(c),
    };
    if (changed.isEmpty) return true;
    emit(state.copyWith(saving: true));
    try {
      await _categories.setBudgets(changed);
      return true;
    } on Object {
      _toasts.show(
        Toast(
          message: 'Couldn’t save the budgets. Try again.',
          kind: ToastKind.failed,
        ),
      );
      if (!isClosed) emit(state.copyWith(saving: false));
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _entriesSub?.cancel();
    await _catsSub?.cancel();
    await super.close();
  }
}
