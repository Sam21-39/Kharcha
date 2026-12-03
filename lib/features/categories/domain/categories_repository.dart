import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/categories/domain/category.dart';

/// Reads and writes categories.
abstract class CategoriesRepository {
  /// Live categories (not deleted) by `sort_order`, archived ones included.
  ///
  /// With [includeDeleted], deleted ones come too, flagged `archived`. Use
  /// that for month summaries: an old entry in a deleted savings category must
  /// still count as saved, while its budget must not count.
  Stream<List<Category>> watchAll({bool includeDeleted = false});

  /// Inserts or updates [category].
  Future<void> upsert(Category category);

  /// Inserts or updates every one of [categories] in one transaction: all of
  /// them are written, with their outbox rows, or none is.
  Future<void> upsertAll(List<Category> categories);

  /// Sets the monthly budget of each category id in [budgets] and nothing
  /// else. Each row is read inside the transaction, so a rename or reorder
  /// made since the caller last looked is kept. A missing or deleted id is
  /// skipped. All or none is written.
  Future<void> setBudgets(Map<String, Paise> budgets);
}
