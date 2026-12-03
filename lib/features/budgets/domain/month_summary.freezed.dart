// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'month_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MonthSummary {

 Paise get spent; Paise get saved; Paise get income; Paise get left; Paise get okPerDay; MonthStatus get status;
/// Create a copy of MonthSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthSummaryCopyWith<MonthSummary> get copyWith => _$MonthSummaryCopyWithImpl<MonthSummary>(this as MonthSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthSummary&&(identical(other.spent, _this.spent) || other.spent == _this.spent)&&(identical(other.saved, _this.saved) || other.saved == _this.saved)&&(identical(other.income, _this.income) || other.income == _this.income)&&(identical(other.left, _this.left) || other.left == _this.left)&&(identical(other.okPerDay, _this.okPerDay) || other.okPerDay == _this.okPerDay)&&(identical(other.status, _this.status) || other.status == _this.status));
}


@override
int get hashCode {
  final _this = this as MonthSummary;
  return Object.hash(runtimeType,_this.spent,_this.saved,_this.income,_this.left,_this.okPerDay,_this.status);
}

@override
String toString() {
  final _this = this as MonthSummary;
  return 'MonthSummary(spent: ${_this.spent}, saved: ${_this.saved}, income: ${_this.income}, left: ${_this.left}, okPerDay: ${_this.okPerDay}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $MonthSummaryCopyWith<$Res>  {
  factory $MonthSummaryCopyWith(MonthSummary value, $Res Function(MonthSummary) _then) = _$MonthSummaryCopyWithImpl;
@useResult
$Res call({
 Paise spent, Paise saved, Paise income, Paise left, Paise okPerDay, MonthStatus status
});




}
/// @nodoc
class _$MonthSummaryCopyWithImpl<$Res>
    implements $MonthSummaryCopyWith<$Res> {
  _$MonthSummaryCopyWithImpl(this._self, this._then);

  final MonthSummary _self;
  final $Res Function(MonthSummary) _then;

/// Create a copy of MonthSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? spent = null,Object? saved = null,Object? income = null,Object? left = null,Object? okPerDay = null,Object? status = null,}) {
  return _then(MonthSummary(
spent: null == spent ? _self.spent : spent // ignore: cast_nullable_to_non_nullable
as Paise,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as Paise,income: null == income ? _self.income : income // ignore: cast_nullable_to_non_nullable
as Paise,left: null == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as Paise,okPerDay: null == okPerDay ? _self.okPerDay : okPerDay // ignore: cast_nullable_to_non_nullable
as Paise,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MonthStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthSummary].
extension MonthSummaryPatterns on MonthSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthSummary value)  $default,){
final _that = this;
switch (_that) {
case _MonthSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthSummary value)?  $default,){
final _that = this;
switch (_that) {
case _MonthSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Paise spent,  Paise saved,  Paise income,  Paise left,  Paise okPerDay,  MonthStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthSummary() when $default != null:
return $default(_that.spent,_that.saved,_that.income,_that.left,_that.okPerDay,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Paise spent,  Paise saved,  Paise income,  Paise left,  Paise okPerDay,  MonthStatus status)  $default,) {final _that = this;
switch (_that) {
case _MonthSummary():
return $default(_that.spent,_that.saved,_that.income,_that.left,_that.okPerDay,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Paise spent,  Paise saved,  Paise income,  Paise left,  Paise okPerDay,  MonthStatus status)?  $default,) {final _that = this;
switch (_that) {
case _MonthSummary() when $default != null:
return $default(_that.spent,_that.saved,_that.income,_that.left,_that.okPerDay,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _MonthSummary implements MonthSummary {
  const _MonthSummary({required this.spent, required this.saved, required this.income, required this.left, required this.okPerDay, required this.status});
  

@override final  Paise spent;
@override final  Paise saved;
@override final  Paise income;
@override final  Paise left;
@override final  Paise okPerDay;
@override final  MonthStatus status;

/// Create a copy of MonthSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthSummaryCopyWith<_MonthSummary> get copyWith => __$MonthSummaryCopyWithImpl<_MonthSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthSummary&&(identical(other.spent, spent) || other.spent == spent)&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.income, income) || other.income == income)&&(identical(other.left, left) || other.left == left)&&(identical(other.okPerDay, okPerDay) || other.okPerDay == okPerDay)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode {
    return Object.hash(runtimeType,spent,saved,income,left,okPerDay,status);
}

@override
String toString() {
    return 'MonthSummary(spent: $spent, saved: $saved, income: $income, left: $left, okPerDay: $okPerDay, status: $status)';
}


}

/// @nodoc
abstract mixin class _$MonthSummaryCopyWith<$Res> implements $MonthSummaryCopyWith<$Res> {
  factory _$MonthSummaryCopyWith(_MonthSummary value, $Res Function(_MonthSummary) _then) = __$MonthSummaryCopyWithImpl;
@override @useResult
$Res call({
 Paise spent, Paise saved, Paise income, Paise left, Paise okPerDay, MonthStatus status
});




}
/// @nodoc
class __$MonthSummaryCopyWithImpl<$Res>
    implements _$MonthSummaryCopyWith<$Res> {
  __$MonthSummaryCopyWithImpl(this._self, this._then);

  final _MonthSummary _self;
  final $Res Function(_MonthSummary) _then;

/// Create a copy of MonthSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? spent = null,Object? saved = null,Object? income = null,Object? left = null,Object? okPerDay = null,Object? status = null,}) {
  return _then(_MonthSummary(
spent: null == spent ? _self.spent : spent // ignore: cast_nullable_to_non_nullable
as Paise,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as Paise,income: null == income ? _self.income : income // ignore: cast_nullable_to_non_nullable
as Paise,left: null == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as Paise,okPerDay: null == okPerDay ? _self.okPerDay : okPerDay // ignore: cast_nullable_to_non_nullable
as Paise,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MonthStatus,
  ));
}


}

// dart format on
