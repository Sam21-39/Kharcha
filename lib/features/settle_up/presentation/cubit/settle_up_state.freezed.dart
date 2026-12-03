// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settle_up_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SettleUpState {

 bool get loaded; MonthKey? get month; PayerNames get names; SettleUp get settle; List<SettleLine> get lines; bool get settling;
/// Create a copy of SettleUpState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettleUpStateCopyWith<SettleUpState> get copyWith => _$SettleUpStateCopyWithImpl<SettleUpState>(this as SettleUpState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SettleUpState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettleUpState&&(identical(other.loaded, _this.loaded) || other.loaded == _this.loaded)&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.names, _this.names) || other.names == _this.names)&&(identical(other.settle, _this.settle) || other.settle == _this.settle)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&(identical(other.settling, _this.settling) || other.settling == _this.settling));
}


@override
int get hashCode {
  final _this = this as SettleUpState;
  return Object.hash(runtimeType,_this.loaded,_this.month,_this.names,_this.settle,const DeepCollectionEquality().hash(_this.lines),_this.settling);
}

@override
String toString() {
  final _this = this as SettleUpState;
  return 'SettleUpState(loaded: ${_this.loaded}, month: ${_this.month}, names: ${_this.names}, settle: ${_this.settle}, lines: ${_this.lines}, settling: ${_this.settling})';
}


}

/// @nodoc
abstract mixin class $SettleUpStateCopyWith<$Res>  {
  factory $SettleUpStateCopyWith(SettleUpState value, $Res Function(SettleUpState) _then) = _$SettleUpStateCopyWithImpl;
@useResult
$Res call({
 bool loaded, MonthKey? month, PayerNames names, SettleUp settle, List<SettleLine> lines, bool settling
});




}
/// @nodoc
class _$SettleUpStateCopyWithImpl<$Res>
    implements $SettleUpStateCopyWith<$Res> {
  _$SettleUpStateCopyWithImpl(this._self, this._then);

  final SettleUpState _self;
  final $Res Function(SettleUpState) _then;

/// Create a copy of SettleUpState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loaded = null,Object? month = freezed,Object? names = null,Object? settle = null,Object? lines = null,Object? settling = null,}) {
  return _then(SettleUpState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as MonthKey?,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as PayerNames,settle: null == settle ? _self.settle : settle // ignore: cast_nullable_to_non_nullable
as SettleUp,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<SettleLine>,settling: null == settling ? _self.settling : settling // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SettleUpState].
extension SettleUpStatePatterns on SettleUpState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SettleUpState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SettleUpState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SettleUpState value)  $default,){
final _that = this;
switch (_that) {
case _SettleUpState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SettleUpState value)?  $default,){
final _that = this;
switch (_that) {
case _SettleUpState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loaded,  MonthKey? month,  PayerNames names,  SettleUp settle,  List<SettleLine> lines,  bool settling)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SettleUpState() when $default != null:
return $default(_that.loaded,_that.month,_that.names,_that.settle,_that.lines,_that.settling);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loaded,  MonthKey? month,  PayerNames names,  SettleUp settle,  List<SettleLine> lines,  bool settling)  $default,) {final _that = this;
switch (_that) {
case _SettleUpState():
return $default(_that.loaded,_that.month,_that.names,_that.settle,_that.lines,_that.settling);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loaded,  MonthKey? month,  PayerNames names,  SettleUp settle,  List<SettleLine> lines,  bool settling)?  $default,) {final _that = this;
switch (_that) {
case _SettleUpState() when $default != null:
return $default(_that.loaded,_that.month,_that.names,_that.settle,_that.lines,_that.settling);case _:
  return null;

}
}

}

/// @nodoc


class _SettleUpState implements SettleUpState {
  const _SettleUpState({this.loaded = false, this.month, this.names = const PayerNames(nameA: '', nameB: ''), this.settle = const (balance: Paise.zero, sharedTotal: Paise.zero),  List<SettleLine> lines = const <SettleLine>[], this.settling = false}): _lines = lines;
  

@override@JsonKey() final  bool loaded;
@override final  MonthKey? month;
@override@JsonKey() final  PayerNames names;
@override@JsonKey() final  SettleUp settle;
 final  List<SettleLine> _lines;
@override@JsonKey() List<SettleLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

@override@JsonKey() final  bool settling;

/// Create a copy of SettleUpState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettleUpStateCopyWith<_SettleUpState> get copyWith => __$SettleUpStateCopyWithImpl<_SettleUpState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettleUpState&&(identical(other.loaded, loaded) || other.loaded == loaded)&&(identical(other.month, month) || other.month == month)&&(identical(other.names, names) || other.names == names)&&(identical(other.settle, settle) || other.settle == settle)&&const DeepCollectionEquality().equals(other.lines, _lines)&&(identical(other.settling, settling) || other.settling == settling));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loaded,month,names,settle,const DeepCollectionEquality().hash(_lines),settling);
}

@override
String toString() {
    return 'SettleUpState(loaded: $loaded, month: $month, names: $names, settle: $settle, lines: $lines, settling: $settling)';
}


}

/// @nodoc
abstract mixin class _$SettleUpStateCopyWith<$Res> implements $SettleUpStateCopyWith<$Res> {
  factory _$SettleUpStateCopyWith(_SettleUpState value, $Res Function(_SettleUpState) _then) = __$SettleUpStateCopyWithImpl;
@override @useResult
$Res call({
 bool loaded, MonthKey? month, PayerNames names, SettleUp settle, List<SettleLine> lines, bool settling
});




}
/// @nodoc
class __$SettleUpStateCopyWithImpl<$Res>
    implements _$SettleUpStateCopyWith<$Res> {
  __$SettleUpStateCopyWithImpl(this._self, this._then);

  final _SettleUpState _self;
  final $Res Function(_SettleUpState) _then;

/// Create a copy of SettleUpState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loaded = null,Object? month = freezed,Object? names = null,Object? settle = null,Object? lines = null,Object? settling = null,}) {
  return _then(_SettleUpState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as MonthKey?,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as PayerNames,settle: null == settle ? _self.settle : settle // ignore: cast_nullable_to_non_nullable
as SettleUp,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<SettleLine>,settling: null == settling ? _self.settling : settling // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
