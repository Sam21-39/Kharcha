import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/categories/domain/category.dart';

/// A category with what has been spent in it this month.
typedef BudgetLine = ({Category category, Paise spent});
