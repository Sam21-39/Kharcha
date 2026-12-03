import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';

part 'category.freezed.dart';

/// A spending category with a monthly budget.
@freezed
abstract class Category with _$Category {
  /// Creates a category.
  const factory({
    required String id,
    required String householdId,
    required String name,
    required String shortName,
    required String icon,
    required CategoryGroup group,
    required Paise monthlyBudget,
    required int sortOrder,
    @Default(false) bool archived,
  }) = _Category;
}
