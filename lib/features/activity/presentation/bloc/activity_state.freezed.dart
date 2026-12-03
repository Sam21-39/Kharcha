// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'activity_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ActivityState {

 DateTime get today; bool get loaded;/// Applied search text, trimmed; empty means no search.
 String get query; ActivityFilter get filter;/// Every live entry, newest first.
 List<Entry> get entries;/// Every category, deleted and archived included, to label and search.
 List<Category> get categories; PayerNames get names;
/// Create a copy of ActivityState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivityStateCopyWith<ActivityState> get copyWith => _$ActivityStateCopyWithImpl<ActivityState>(this as ActivityState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ActivityState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActivityState&&(identical(other.today, _this.today) || other.today == _this.today)&&(identical(other.loaded, _this.loaded) || other.loaded == _this.loaded)&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.names, _this.names) || other.names == _this.names));
}


@override
int get hashCode {
  final _this = this as ActivityState;
  return Object.hash(runtimeType,_this.today,_this.loaded,_this.query,_this.filter,const DeepCollectionEquality().hash(_this.entries),const DeepCollectionEquality().hash(_this.categories),_this.names);
}

@override
String toString() {
  final _this = this as ActivityState;
  return 'ActivityState(today: ${_this.today}, loaded: ${_this.loaded}, query: ${_this.query}, filter: ${_this.filter}, entries: ${_this.entries}, categories: ${_this.categories}, names: ${_this.names})';
}


}

/// @nodoc
abstract mixin class $ActivityStateCopyWith<$Res>  {
  factory $ActivityStateCopyWith(ActivityState value, $Res Function(ActivityState) _then) = _$ActivityStateCopyWithImpl;
@useResult
$Res call({
 DateTime today, bool loaded, String query, ActivityFilter filter, List<Entry> entries, List<Category> categories, PayerNames names
});




}
/// @nodoc
class _$ActivityStateCopyWithImpl<$Res>
    implements $ActivityStateCopyWith<$Res> {
  _$ActivityStateCopyWithImpl(this._self, this._then);

  final ActivityState _self;
  final $Res Function(ActivityState) _then;

/// Create a copy of ActivityState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? today = null,Object? loaded = null,Object? query = null,Object? filter = null,Object? entries = null,Object? categories = null,Object? names = null,}) {
  return _then(ActivityState(
today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ActivityFilter,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<Entry>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as PayerNames,
  ));
}

}


/// Adds pattern-matching-related methods to [ActivityState].
extension ActivityStatePatterns on ActivityState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActivityState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActivityState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActivityState value)  $default,){
final _that = this;
switch (_that) {
case _ActivityState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActivityState value)?  $default,){
final _that = this;
switch (_that) {
case _ActivityState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime today,  bool loaded,  String query,  ActivityFilter filter,  List<Entry> entries,  List<Category> categories,  PayerNames names)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActivityState() when $default != null:
return $default(_that.today,_that.loaded,_that.query,_that.filter,_that.entries,_that.categories,_that.names);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime today,  bool loaded,  String query,  ActivityFilter filter,  List<Entry> entries,  List<Category> categories,  PayerNames names)  $default,) {final _that = this;
switch (_that) {
case _ActivityState():
return $default(_that.today,_that.loaded,_that.query,_that.filter,_that.entries,_that.categories,_that.names);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime today,  bool loaded,  String query,  ActivityFilter filter,  List<Entry> entries,  List<Category> categories,  PayerNames names)?  $default,) {final _that = this;
switch (_that) {
case _ActivityState() when $default != null:
return $default(_that.today,_that.loaded,_that.query,_that.filter,_that.entries,_that.categories,_that.names);case _:
  return null;

}
}

}

/// @nodoc


class _ActivityState implements ActivityState {
  const _ActivityState({required this.today, this.loaded = false, this.query = '', this.filter = ActivityFilter.all,  List<Entry> entries = const <Entry>[],  List<Category> categories = const <Category>[], this.names = const PayerNames(nameA: '', nameB: '')}): _entries = entries,_categories = categories;
  

@override final  DateTime today;
@override@JsonKey() final  bool loaded;
/// Applied search text, trimmed; empty means no search.
@override@JsonKey() final  String query;
@override@JsonKey() final  ActivityFilter filter;
/// Every live entry, newest first.
 final  List<Entry> _entries;
/// Every live entry, newest first.
@override@JsonKey() List<Entry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

/// Every category, deleted and archived included, to label and search.
 final  List<Category> _categories;
/// Every category, deleted and archived included, to label and search.
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

@override@JsonKey() final  PayerNames names;

/// Create a copy of ActivityState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActivityStateCopyWith<_ActivityState> get copyWith => __$ActivityStateCopyWithImpl<_ActivityState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActivityState&&(identical(other.today, today) || other.today == today)&&(identical(other.loaded, loaded) || other.loaded == loaded)&&(identical(other.query, query) || other.query == query)&&(identical(other.filter, filter) || other.filter == filter)&&const DeepCollectionEquality().equals(other.entries, _entries)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.names, names) || other.names == names));
}


@override
int get hashCode {
    return Object.hash(runtimeType,today,loaded,query,filter,const DeepCollectionEquality().hash(_entries),const DeepCollectionEquality().hash(_categories),names);
}

@override
String toString() {
    return 'ActivityState(today: $today, loaded: $loaded, query: $query, filter: $filter, entries: $entries, categories: $categories, names: $names)';
}


}

/// @nodoc
abstract mixin class _$ActivityStateCopyWith<$Res> implements $ActivityStateCopyWith<$Res> {
  factory _$ActivityStateCopyWith(_ActivityState value, $Res Function(_ActivityState) _then) = __$ActivityStateCopyWithImpl;
@override @useResult
$Res call({
 DateTime today, bool loaded, String query, ActivityFilter filter, List<Entry> entries, List<Category> categories, PayerNames names
});




}
/// @nodoc
class __$ActivityStateCopyWithImpl<$Res>
    implements _$ActivityStateCopyWith<$Res> {
  __$ActivityStateCopyWithImpl(this._self, this._then);

  final _ActivityState _self;
  final $Res Function(_ActivityState) _then;

/// Create a copy of ActivityState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? today = null,Object? loaded = null,Object? query = null,Object? filter = null,Object? entries = null,Object? categories = null,Object? names = null,}) {
  return _then(_ActivityState(
today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ActivityFilter,entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<Entry>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as PayerNames,
  ));
}


}

// dart format on
