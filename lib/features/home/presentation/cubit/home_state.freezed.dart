// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'HomeState()';
}


}

/// @nodoc
class $HomeStateCopyWith<$Res>  {
$HomeStateCopyWith(HomeState _, $Res Function(HomeState) __);
}


/// Adds pattern-matching-related methods to [HomeState].
extension HomeStatePatterns on HomeState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( HomeLoading value)?  loading,TResult Function( HomeReady value)?  ready,required TResult orElse(),}){
final _that = this;
switch (_that) {
case HomeLoading() when loading != null:
return loading(_that);case HomeReady() when ready != null:
return ready(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( HomeLoading value)  loading,required TResult Function( HomeReady value)  ready,}){
final _that = this;
switch (_that) {
case HomeLoading():
return loading(_that);case HomeReady():
return ready(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( HomeLoading value)?  loading,TResult? Function( HomeReady value)?  ready,}){
final _that = this;
switch (_that) {
case HomeLoading() when loading != null:
return loading(_that);case HomeReady() when ready != null:
return ready(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( MonthKey month,  DateTime today,  MonthSummary summary,  Paise budget,  List<BudgetLine> budgets,  BudgetBanner? banner,  List<Entry> recent,  List<Category> categories,  PayerNames names,  bool isEmpty)?  ready,required TResult orElse(),}) {final _that = this;
switch (_that) {
case HomeLoading() when loading != null:
return loading();case HomeReady() when ready != null:
return ready(_that.month,_that.today,_that.summary,_that.budget,_that.budgets,_that.banner,_that.recent,_that.categories,_that.names,_that.isEmpty);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( MonthKey month,  DateTime today,  MonthSummary summary,  Paise budget,  List<BudgetLine> budgets,  BudgetBanner? banner,  List<Entry> recent,  List<Category> categories,  PayerNames names,  bool isEmpty)  ready,}) {final _that = this;
switch (_that) {
case HomeLoading():
return loading();case HomeReady():
return ready(_that.month,_that.today,_that.summary,_that.budget,_that.budgets,_that.banner,_that.recent,_that.categories,_that.names,_that.isEmpty);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( MonthKey month,  DateTime today,  MonthSummary summary,  Paise budget,  List<BudgetLine> budgets,  BudgetBanner? banner,  List<Entry> recent,  List<Category> categories,  PayerNames names,  bool isEmpty)?  ready,}) {final _that = this;
switch (_that) {
case HomeLoading() when loading != null:
return loading();case HomeReady() when ready != null:
return ready(_that.month,_that.today,_that.summary,_that.budget,_that.budgets,_that.banner,_that.recent,_that.categories,_that.names,_that.isEmpty);case _:
  return null;

}
}

}

/// @nodoc


class HomeLoading implements HomeState {
  const HomeLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'HomeState.loading()';
}


}




/// @nodoc


class HomeReady implements HomeState {
  const HomeReady({required this.month, required this.today, required this.summary, required this.budget, required  List<BudgetLine> budgets, required this.banner, required  List<Entry> recent, required  List<Category> categories, required this.names, required this.isEmpty}): _budgets = budgets,_recent = recent,_categories = categories;
  

 final  MonthKey month;
 final  DateTime today;
 final  MonthSummary summary;
/// The month's spending budget (what `left` is measured from).
 final  Paise budget;
 final  List<BudgetLine> _budgets;
 List<BudgetLine> get budgets {
  if (_budgets is EqualUnmodifiableListView) return _budgets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_budgets);
}

/// The single banner (C18), or null.
 final  BudgetBanner? banner;
/// Today's entries in the current month, else the month's latest.
 final  List<Entry> _recent;
/// Today's entries in the current month, else the month's latest.
 List<Entry> get recent {
  if (_recent is EqualUnmodifiableListView) return _recent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recent);
}

/// Every category, deleted and archived included, to label rows.
 final  List<Category> _categories;
/// Every category, deleted and archived included, to label rows.
 List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  PayerNames names;
/// True when the month has no entries at all.
 final  bool isEmpty;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeReadyCopyWith<HomeReady> get copyWith => _$HomeReadyCopyWithImpl<HomeReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeReady&&(identical(other.month, month) || other.month == month)&&(identical(other.today, today) || other.today == today)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.budget, budget) || other.budget == budget)&&const DeepCollectionEquality().equals(other.budgets, _budgets)&&(identical(other.banner, banner) || other.banner == banner)&&const DeepCollectionEquality().equals(other.recent, _recent)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.names, names) || other.names == names)&&(identical(other.isEmpty, isEmpty) || other.isEmpty == isEmpty));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month,today,summary,budget,const DeepCollectionEquality().hash(_budgets),banner,const DeepCollectionEquality().hash(_recent),const DeepCollectionEquality().hash(_categories),names,isEmpty);
}

@override
String toString() {
    return 'HomeState.ready(month: $month, today: $today, summary: $summary, budget: $budget, budgets: $budgets, banner: $banner, recent: $recent, categories: $categories, names: $names, isEmpty: $isEmpty)';
}


}

/// @nodoc
abstract mixin class $HomeReadyCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory $HomeReadyCopyWith(HomeReady value, $Res Function(HomeReady) _then) = _$HomeReadyCopyWithImpl;
@useResult
$Res call({
 MonthKey month, DateTime today, MonthSummary summary, Paise budget, List<BudgetLine> budgets, BudgetBanner? banner, List<Entry> recent, List<Category> categories, PayerNames names, bool isEmpty
});


$MonthSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$HomeReadyCopyWithImpl<$Res>
    implements $HomeReadyCopyWith<$Res> {
  _$HomeReadyCopyWithImpl(this._self, this._then);

  final HomeReady _self;
  final $Res Function(HomeReady) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? month = null,Object? today = null,Object? summary = null,Object? budget = null,Object? budgets = null,Object? banner = freezed,Object? recent = null,Object? categories = null,Object? names = null,Object? isEmpty = null,}) {
  return _then(HomeReady(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as MonthKey,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as MonthSummary,budget: null == budget ? _self.budget : budget // ignore: cast_nullable_to_non_nullable
as Paise,budgets: null == budgets ? _self._budgets : budgets // ignore: cast_nullable_to_non_nullable
as List<BudgetLine>,banner: freezed == banner ? _self.banner : banner // ignore: cast_nullable_to_non_nullable
as BudgetBanner?,recent: null == recent ? _self._recent : recent // ignore: cast_nullable_to_non_nullable
as List<Entry>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as PayerNames,isEmpty: null == isEmpty ? _self.isEmpty : isEmpty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthSummaryCopyWith<$Res> get summary {
  
  return $MonthSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

// dart format on
