// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'budgets_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BudgetsState {

 bool get loaded;/// The month shown: the current one.
 MonthKey? get month;/// Every non-archived category with its spend this month.
 List<BudgetLine> get lines;/// Non-archived categories (the editor's rows), in display order.
 List<Category> get categories;/// The single banner (C18), or null.
 BudgetBanner? get banner;/// Editor field text by category id; empty outside the editor.
 Map<String, String> get drafts; bool get saving;
/// Create a copy of BudgetsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BudgetsStateCopyWith<BudgetsState> get copyWith => _$BudgetsStateCopyWithImpl<BudgetsState>(this as BudgetsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BudgetsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BudgetsState&&(identical(other.loaded, _this.loaded) || other.loaded == _this.loaded)&&(identical(other.month, _this.month) || other.month == _this.month)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.banner, _this.banner) || other.banner == _this.banner)&&const DeepCollectionEquality().equals(other.drafts, _this.drafts)&&(identical(other.saving, _this.saving) || other.saving == _this.saving));
}


@override
int get hashCode {
  final _this = this as BudgetsState;
  return Object.hash(runtimeType,_this.loaded,_this.month,const DeepCollectionEquality().hash(_this.lines),const DeepCollectionEquality().hash(_this.categories),_this.banner,const DeepCollectionEquality().hash(_this.drafts),_this.saving);
}

@override
String toString() {
  final _this = this as BudgetsState;
  return 'BudgetsState(loaded: ${_this.loaded}, month: ${_this.month}, lines: ${_this.lines}, categories: ${_this.categories}, banner: ${_this.banner}, drafts: ${_this.drafts}, saving: ${_this.saving})';
}


}

/// @nodoc
abstract mixin class $BudgetsStateCopyWith<$Res>  {
  factory $BudgetsStateCopyWith(BudgetsState value, $Res Function(BudgetsState) _then) = _$BudgetsStateCopyWithImpl;
@useResult
$Res call({
 bool loaded, MonthKey? month, List<BudgetLine> lines, List<Category> categories, BudgetBanner? banner, Map<String, String> drafts, bool saving
});




}
/// @nodoc
class _$BudgetsStateCopyWithImpl<$Res>
    implements $BudgetsStateCopyWith<$Res> {
  _$BudgetsStateCopyWithImpl(this._self, this._then);

  final BudgetsState _self;
  final $Res Function(BudgetsState) _then;

/// Create a copy of BudgetsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loaded = null,Object? month = freezed,Object? lines = null,Object? categories = null,Object? banner = freezed,Object? drafts = null,Object? saving = null,}) {
  return _then(BudgetsState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as MonthKey?,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<BudgetLine>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,banner: freezed == banner ? _self.banner : banner // ignore: cast_nullable_to_non_nullable
as BudgetBanner?,drafts: null == drafts ? _self.drafts : drafts // ignore: cast_nullable_to_non_nullable
as Map<String, String>,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BudgetsState].
extension BudgetsStatePatterns on BudgetsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BudgetsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BudgetsState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BudgetsState value)  $default,){
final _that = this;
switch (_that) {
case _BudgetsState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BudgetsState value)?  $default,){
final _that = this;
switch (_that) {
case _BudgetsState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loaded,  MonthKey? month,  List<BudgetLine> lines,  List<Category> categories,  BudgetBanner? banner,  Map<String, String> drafts,  bool saving)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BudgetsState() when $default != null:
return $default(_that.loaded,_that.month,_that.lines,_that.categories,_that.banner,_that.drafts,_that.saving);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loaded,  MonthKey? month,  List<BudgetLine> lines,  List<Category> categories,  BudgetBanner? banner,  Map<String, String> drafts,  bool saving)  $default,) {final _that = this;
switch (_that) {
case _BudgetsState():
return $default(_that.loaded,_that.month,_that.lines,_that.categories,_that.banner,_that.drafts,_that.saving);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loaded,  MonthKey? month,  List<BudgetLine> lines,  List<Category> categories,  BudgetBanner? banner,  Map<String, String> drafts,  bool saving)?  $default,) {final _that = this;
switch (_that) {
case _BudgetsState() when $default != null:
return $default(_that.loaded,_that.month,_that.lines,_that.categories,_that.banner,_that.drafts,_that.saving);case _:
  return null;

}
}

}

/// @nodoc


class _BudgetsState implements BudgetsState {
  const _BudgetsState({this.loaded = false, this.month,  List<BudgetLine> lines = const <BudgetLine>[],  List<Category> categories = const <Category>[], this.banner,  Map<String, String> drafts = const <String, String>{}, this.saving = false}): _lines = lines,_categories = categories,_drafts = drafts;
  

@override@JsonKey() final  bool loaded;
/// The month shown: the current one.
@override final  MonthKey? month;
/// Every non-archived category with its spend this month.
 final  List<BudgetLine> _lines;
/// Every non-archived category with its spend this month.
@override@JsonKey() List<BudgetLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

/// Non-archived categories (the editor's rows), in display order.
 final  List<Category> _categories;
/// Non-archived categories (the editor's rows), in display order.
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

/// The single banner (C18), or null.
@override final  BudgetBanner? banner;
/// Editor field text by category id; empty outside the editor.
 final  Map<String, String> _drafts;
/// Editor field text by category id; empty outside the editor.
@override@JsonKey() Map<String, String> get drafts {
  if (_drafts is EqualUnmodifiableMapView) return _drafts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_drafts);
}

@override@JsonKey() final  bool saving;

/// Create a copy of BudgetsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BudgetsStateCopyWith<_BudgetsState> get copyWith => __$BudgetsStateCopyWithImpl<_BudgetsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BudgetsState&&(identical(other.loaded, loaded) || other.loaded == loaded)&&(identical(other.month, month) || other.month == month)&&const DeepCollectionEquality().equals(other.lines, _lines)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.banner, banner) || other.banner == banner)&&const DeepCollectionEquality().equals(other.drafts, _drafts)&&(identical(other.saving, saving) || other.saving == saving));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loaded,month,const DeepCollectionEquality().hash(_lines),const DeepCollectionEquality().hash(_categories),banner,const DeepCollectionEquality().hash(_drafts),saving);
}

@override
String toString() {
    return 'BudgetsState(loaded: $loaded, month: $month, lines: $lines, categories: $categories, banner: $banner, drafts: $drafts, saving: $saving)';
}


}

/// @nodoc
abstract mixin class _$BudgetsStateCopyWith<$Res> implements $BudgetsStateCopyWith<$Res> {
  factory _$BudgetsStateCopyWith(_BudgetsState value, $Res Function(_BudgetsState) _then) = __$BudgetsStateCopyWithImpl;
@override @useResult
$Res call({
 bool loaded, MonthKey? month, List<BudgetLine> lines, List<Category> categories, BudgetBanner? banner, Map<String, String> drafts, bool saving
});




}
/// @nodoc
class __$BudgetsStateCopyWithImpl<$Res>
    implements _$BudgetsStateCopyWith<$Res> {
  __$BudgetsStateCopyWithImpl(this._self, this._then);

  final _BudgetsState _self;
  final $Res Function(_BudgetsState) _then;

/// Create a copy of BudgetsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loaded = null,Object? month = freezed,Object? lines = null,Object? categories = null,Object? banner = freezed,Object? drafts = null,Object? saving = null,}) {
  return _then(_BudgetsState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as MonthKey?,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<BudgetLine>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,banner: freezed == banner ? _self.banner : banner // ignore: cast_nullable_to_non_nullable
as BudgetBanner?,drafts: null == drafts ? _self._drafts : drafts // ignore: cast_nullable_to_non_nullable
as Map<String, String>,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
