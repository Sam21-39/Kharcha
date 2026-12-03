import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/database/synced_writer.dart';
import 'package:kharcha/features/categories/data/categories_dao.dart';
import 'package:kharcha/features/categories/data/category_mapper.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/categories/domain/category.dart';

/// Drift-backed [CategoriesRepository].
class CategoriesRepositoryImpl implements CategoriesRepository {
  /// Creates the repository.
  new(this._db, this._dao, this._writer);

  final AppDatabase _db;
  final CategoriesDao _dao;
  final SyncedWriter _writer;

  @override
  Stream<List<Category>> watchAll({bool includeDeleted = false}) => _dao
      .watchAll(includeDeleted: includeDeleted)
      .map(
        (rows) => rows
            .map(
              (r) =>
                  categoryFromRow(r)
                      .copyWith(archived: r.archived || r.deletedAt != null),
            )
            .toList(),
      );

  @override
  Future<void> upsert(Category category) => _writer.upsert(
    _db.categories,
    categoryToCompanion(category),
    category.id,
  );
}
