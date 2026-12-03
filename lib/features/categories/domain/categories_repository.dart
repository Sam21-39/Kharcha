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
}
