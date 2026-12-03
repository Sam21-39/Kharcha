import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';
import 'package:kharcha/features/categories/presentation/cubit/categories_state.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';

/// Longest full name and chip label; longer ones do not fit a row or chip.
const kMaxCategoryName = 40;

/// See [kMaxCategoryName].
const kMaxShortName = 14;

/// Minimal category management (C11): add, rename, change icon, archive.
/// Every change is one repository write; Home, Activity, the add sheet and
/// the picker read the same stream, so they follow. Call [start] once.
// ponytail: no reordering; a new category goes last in its group.
@injectable
class CategoriesCubit extends Cubit<CategoriesState> {
  /// Creates the cubit.
  new(this._categories, this._profiles, this._ids)
    : super(const CategoriesState());

  final CategoriesRepository _categories;
  final ProfileRepository _profiles;
  final IdGenerator _ids;
  StreamSubscription<List<Category>>? _sub;

  /// Starts watching. A second call restarts cleanly.
  void start() {
    unawaited(_sub?.cancel());
    _sub = _categories.watchAll().listen(
      (c) => emit(CategoriesState(loaded: true, categories: c)),
    );
  }

  /// Why the trimmed pair is not acceptable, or null: both filled, within
  /// length, and the full name not used by another live category.
  String? _problem(String name, String shortName, {String? exceptId}) {
    if (name.isEmpty || shortName.isEmpty) return 'Fill in both names.';
    if (name.length > kMaxCategoryName || shortName.length > kMaxShortName) {
      return 'That name is too long.';
    }
    final taken = state.categories.any(
      (c) =>
          c.id != exceptId &&
          !c.archived &&
          (c.name.toLowerCase() == name.toLowerCase() ||
              c.shortName.toLowerCase() == shortName.toLowerCase()),
    );
    return taken ? 'A category with that name or chip label exists.' : null;
  }

  /// Renames [c] and changes its chip label and [icon]. Null on success, else
  /// the message to show.
  Future<String?> edit(
    Category c, {
    required String name,
    required String shortName,
    required String icon,
  }) async {
    final n = name.trim();
    final s = shortName.trim();
    final problem = _problem(n, s, exceptId: c.id);
    if (problem != null) return problem;
    await _categories.upsert(c.copyWith(name: n, shortName: s, icon: icon));
    return null;
  }

  /// Adds a category to [group] with no budget, last in the list. Null on
  /// success, else the message to show.
  Future<String?> add({
    required String name,
    required String shortName,
    required String icon,
    required CategoryGroup group,
  }) async {
    final n = name.trim();
    final s = shortName.trim();
    final problem = _problem(n, s);
    if (problem != null) return problem;
    final profile = await _profiles.ensureProfile();
    final last = state.categories.fold<int>(
      0,
      (m, c) => c.sortOrder > m ? c.sortOrder : m,
    );
    await _categories.upsert(
      Category(
        id: _ids.newId(),
        householdId: profile.householdId,
        name: n,
        shortName: s,
        icon: icon,
        group: group,
        monthlyBudget: Paise.zero,
        sortOrder: last + 1,
      ),
    );
    return null;
  }

  /// Hides [c] from pickers, chips and budgets; its entries keep the name.
  /// Restoring first checks that no live category took its name or chip label
  /// meanwhile. Null on success, else the message to show.
  Future<String?> setArchived(Category c, {required bool archived}) async {
    if (!archived) {
      final problem = _problem(c.name, c.shortName, exceptId: c.id);
      if (problem != null) return problem;
    }
    await _categories.upsert(c.copyWith(archived: archived));
    return null;
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    await super.close();
  }
}
