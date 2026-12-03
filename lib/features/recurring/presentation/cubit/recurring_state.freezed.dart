// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recurring_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecurringState {

 bool get loaded; DateTime? get today;/// Live rules by day of month.
 List<RecurringRule> get rules;/// Every category, archived and deleted included: a rule keeps pointing
/// at a category after it is archived.
 List<Category> get categories; PayerNames get names;
/// Create a copy of RecurringState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecurringStateCopyWith<RecurringState> get copyWith => _$RecurringStateCopyWithImpl<RecurringState>(this as RecurringState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecurringState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecurringState&&(identical(other.loaded, _this.loaded) || other.loaded == _this.loaded)&&(identical(other.today, _this.today) || other.today == _this.today)&&const DeepCollectionEquality().equals(other.rules, _this.rules)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.names, _this.names) || other.names == _this.names));
}


@override
int get hashCode {
  final _this = this as RecurringState;
  return Object.hash(runtimeType,_this.loaded,_this.today,const DeepCollectionEquality().hash(_this.rules),const DeepCollectionEquality().hash(_this.categories),_this.names);
}

@override
String toString() {
  final _this = this as RecurringState;
  return 'RecurringState(loaded: ${_this.loaded}, today: ${_this.today}, rules: ${_this.rules}, categories: ${_this.categories}, names: ${_this.names})';
}


}

/// @nodoc
abstract mixin class $RecurringStateCopyWith<$Res>  {
  factory $RecurringStateCopyWith(RecurringState value, $Res Function(RecurringState) _then) = _$RecurringStateCopyWithImpl;
@useResult
$Res call({
 bool loaded, DateTime? today, List<RecurringRule> rules, List<Category> categories, PayerNames names
});




}
/// @nodoc
class _$RecurringStateCopyWithImpl<$Res>
    implements $RecurringStateCopyWith<$Res> {
  _$RecurringStateCopyWithImpl(this._self, this._then);

  final RecurringState _self;
  final $Res Function(RecurringState) _then;

/// Create a copy of RecurringState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loaded = null,Object? today = freezed,Object? rules = null,Object? categories = null,Object? names = null,}) {
  return _then(RecurringState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,today: freezed == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime?,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as List<RecurringRule>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as PayerNames,
  ));
}

}


/// Adds pattern-matching-related methods to [RecurringState].
extension RecurringStatePatterns on RecurringState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecurringState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecurringState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecurringState value)  $default,){
final _that = this;
switch (_that) {
case _RecurringState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecurringState value)?  $default,){
final _that = this;
switch (_that) {
case _RecurringState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loaded,  DateTime? today,  List<RecurringRule> rules,  List<Category> categories,  PayerNames names)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecurringState() when $default != null:
return $default(_that.loaded,_that.today,_that.rules,_that.categories,_that.names);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loaded,  DateTime? today,  List<RecurringRule> rules,  List<Category> categories,  PayerNames names)  $default,) {final _that = this;
switch (_that) {
case _RecurringState():
return $default(_that.loaded,_that.today,_that.rules,_that.categories,_that.names);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loaded,  DateTime? today,  List<RecurringRule> rules,  List<Category> categories,  PayerNames names)?  $default,) {final _that = this;
switch (_that) {
case _RecurringState() when $default != null:
return $default(_that.loaded,_that.today,_that.rules,_that.categories,_that.names);case _:
  return null;

}
}

}

/// @nodoc


class _RecurringState implements RecurringState {
  const _RecurringState({this.loaded = false, this.today,  List<RecurringRule> rules = const <RecurringRule>[],  List<Category> categories = const <Category>[], this.names = const PayerNames(nameA: '', nameB: '')}): _rules = rules,_categories = categories;
  

@override@JsonKey() final  bool loaded;
@override final  DateTime? today;
/// Live rules by day of month.
 final  List<RecurringRule> _rules;
/// Live rules by day of month.
@override@JsonKey() List<RecurringRule> get rules {
  if (_rules is EqualUnmodifiableListView) return _rules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rules);
}

/// Every category, archived and deleted included: a rule keeps pointing
/// at a category after it is archived.
 final  List<Category> _categories;
/// Every category, archived and deleted included: a rule keeps pointing
/// at a category after it is archived.
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

@override@JsonKey() final  PayerNames names;

/// Create a copy of RecurringState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecurringStateCopyWith<_RecurringState> get copyWith => __$RecurringStateCopyWithImpl<_RecurringState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecurringState&&(identical(other.loaded, loaded) || other.loaded == loaded)&&(identical(other.today, today) || other.today == today)&&const DeepCollectionEquality().equals(other.rules, _rules)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.names, names) || other.names == names));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loaded,today,const DeepCollectionEquality().hash(_rules),const DeepCollectionEquality().hash(_categories),names);
}

@override
String toString() {
    return 'RecurringState(loaded: $loaded, today: $today, rules: $rules, categories: $categories, names: $names)';
}


}

/// @nodoc
abstract mixin class _$RecurringStateCopyWith<$Res> implements $RecurringStateCopyWith<$Res> {
  factory _$RecurringStateCopyWith(_RecurringState value, $Res Function(_RecurringState) _then) = __$RecurringStateCopyWithImpl;
@override @useResult
$Res call({
 bool loaded, DateTime? today, List<RecurringRule> rules, List<Category> categories, PayerNames names
});




}
/// @nodoc
class __$RecurringStateCopyWithImpl<$Res>
    implements _$RecurringStateCopyWith<$Res> {
  __$RecurringStateCopyWithImpl(this._self, this._then);

  final _RecurringState _self;
  final $Res Function(_RecurringState) _then;

/// Create a copy of RecurringState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loaded = null,Object? today = freezed,Object? rules = null,Object? categories = null,Object? names = null,}) {
  return _then(_RecurringState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,today: freezed == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime?,rules: null == rules ? _self._rules : rules // ignore: cast_nullable_to_non_nullable
as List<RecurringRule>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as PayerNames,
  ));
}


}

// dart format on
