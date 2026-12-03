import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/features/categories/domain/category.dart';

part 'categories_state.freezed.dart';

/// Every live category, archived ones included, in display order.
@freezed
abstract class CategoriesState with _$CategoriesState {
  /// Creates a state.
  const factory({
    @Default(false) bool loaded,
    @Default(<Category>[]) List<Category> categories,
  }) = _CategoriesState;
}
