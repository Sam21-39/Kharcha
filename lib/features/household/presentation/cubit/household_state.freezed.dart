// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'household_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HouseholdState {

 bool get loaded; String get nameA; String get nameB;
/// Create a copy of HouseholdState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HouseholdStateCopyWith<HouseholdState> get copyWith => _$HouseholdStateCopyWithImpl<HouseholdState>(this as HouseholdState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HouseholdState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HouseholdState&&(identical(other.loaded, _this.loaded) || other.loaded == _this.loaded)&&(identical(other.nameA, _this.nameA) || other.nameA == _this.nameA)&&(identical(other.nameB, _this.nameB) || other.nameB == _this.nameB));
}


@override
int get hashCode {
  final _this = this as HouseholdState;
  return Object.hash(runtimeType,_this.loaded,_this.nameA,_this.nameB);
}

@override
String toString() {
  final _this = this as HouseholdState;
  return 'HouseholdState(loaded: ${_this.loaded}, nameA: ${_this.nameA}, nameB: ${_this.nameB})';
}


}

/// @nodoc
abstract mixin class $HouseholdStateCopyWith<$Res>  {
  factory $HouseholdStateCopyWith(HouseholdState value, $Res Function(HouseholdState) _then) = _$HouseholdStateCopyWithImpl;
@useResult
$Res call({
 bool loaded, String nameA, String nameB
});




}
/// @nodoc
class _$HouseholdStateCopyWithImpl<$Res>
    implements $HouseholdStateCopyWith<$Res> {
  _$HouseholdStateCopyWithImpl(this._self, this._then);

  final HouseholdState _self;
  final $Res Function(HouseholdState) _then;

/// Create a copy of HouseholdState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loaded = null,Object? nameA = null,Object? nameB = null,}) {
  return _then(HouseholdState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,nameA: null == nameA ? _self.nameA : nameA // ignore: cast_nullable_to_non_nullable
as String,nameB: null == nameB ? _self.nameB : nameB // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HouseholdState].
extension HouseholdStatePatterns on HouseholdState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HouseholdState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HouseholdState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HouseholdState value)  $default,){
final _that = this;
switch (_that) {
case _HouseholdState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HouseholdState value)?  $default,){
final _that = this;
switch (_that) {
case _HouseholdState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loaded,  String nameA,  String nameB)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HouseholdState() when $default != null:
return $default(_that.loaded,_that.nameA,_that.nameB);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loaded,  String nameA,  String nameB)  $default,) {final _that = this;
switch (_that) {
case _HouseholdState():
return $default(_that.loaded,_that.nameA,_that.nameB);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loaded,  String nameA,  String nameB)?  $default,) {final _that = this;
switch (_that) {
case _HouseholdState() when $default != null:
return $default(_that.loaded,_that.nameA,_that.nameB);case _:
  return null;

}
}

}

/// @nodoc


class _HouseholdState implements HouseholdState {
  const _HouseholdState({this.loaded = false, this.nameA = '', this.nameB = ''});
  

@override@JsonKey() final  bool loaded;
@override@JsonKey() final  String nameA;
@override@JsonKey() final  String nameB;

/// Create a copy of HouseholdState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HouseholdStateCopyWith<_HouseholdState> get copyWith => __$HouseholdStateCopyWithImpl<_HouseholdState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HouseholdState&&(identical(other.loaded, loaded) || other.loaded == loaded)&&(identical(other.nameA, nameA) || other.nameA == nameA)&&(identical(other.nameB, nameB) || other.nameB == nameB));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loaded,nameA,nameB);
}

@override
String toString() {
    return 'HouseholdState(loaded: $loaded, nameA: $nameA, nameB: $nameB)';
}


}

/// @nodoc
abstract mixin class _$HouseholdStateCopyWith<$Res> implements $HouseholdStateCopyWith<$Res> {
  factory _$HouseholdStateCopyWith(_HouseholdState value, $Res Function(_HouseholdState) _then) = __$HouseholdStateCopyWithImpl;
@override @useResult
$Res call({
 bool loaded, String nameA, String nameB
});




}
/// @nodoc
class __$HouseholdStateCopyWithImpl<$Res>
    implements _$HouseholdStateCopyWith<$Res> {
  __$HouseholdStateCopyWithImpl(this._self, this._then);

  final _HouseholdState _self;
  final $Res Function(_HouseholdState) _then;

/// Create a copy of HouseholdState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loaded = null,Object? nameA = null,Object? nameB = null,}) {
  return _then(_HouseholdState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,nameA: null == nameA ? _self.nameA : nameA // ignore: cast_nullable_to_non_nullable
as String,nameB: null == nameB ? _self.nameB : nameB // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
