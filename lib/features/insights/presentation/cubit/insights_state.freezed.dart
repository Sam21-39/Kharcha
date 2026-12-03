// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'insights_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InsightsState {

 bool get loaded; InsightsPeriod get period; MonthKey? get month;/// Dates [period] covers.
 DateRange? get range;/// Spent in [period].
 Paise get total; List<CategorySlice> get breakdown;/// Income and spent for the last four months, whatever the [period].
 Trend get trend; List<PayerShare> get whoPaid; PayerNames get names;
/// Create a copy of InsightsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InsightsStateCopyWith<InsightsState> get copyWith => _$InsightsStateCopyWithImpl<InsightsState>(this as InsightsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InsightsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InsightsState&&(identical(other.loaded, _this.loaded) || other.loaded == _this.loaded)&&(identical(other.period, _this.period) || other.period == _this.period)&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.range, _this.range) || other.range == _this.range)&&(identical(other.total, _this.total) || other.total == _this.total)&&const DeepCollectionEquality().equals(other.breakdown, _this.breakdown)&&(identical(other.trend, _this.trend) || other.trend == _this.trend)&&const DeepCollectionEquality().equals(other.whoPaid, _this.whoPaid)&&(identical(other.names, _this.names) || other.names == _this.names));
}


@override
int get hashCode {
  final _this = this as InsightsState;
  return Object.hash(runtimeType,_this.loaded,_this.period,_this.month,_this.range,_this.total,const DeepCollectionEquality().hash(_this.breakdown),_this.trend,const DeepCollectionEquality().hash(_this.whoPaid),_this.names);
}

@override
String toString() {
  final _this = this as InsightsState;
  return 'InsightsState(loaded: ${_this.loaded}, period: ${_this.period}, month: ${_this.month}, range: ${_this.range}, total: ${_this.total}, breakdown: ${_this.breakdown}, trend: ${_this.trend}, whoPaid: ${_this.whoPaid}, names: ${_this.names})';
}


}

/// @nodoc
abstract mixin class $InsightsStateCopyWith<$Res>  {
  factory $InsightsStateCopyWith(InsightsState value, $Res Function(InsightsState) _then) = _$InsightsStateCopyWithImpl;
@useResult
$Res call({
 bool loaded, InsightsPeriod period, MonthKey? month, DateRange? range, Paise total, List<CategorySlice> breakdown, Trend trend, List<PayerShare> whoPaid, PayerNames names
});




}
/// @nodoc
class _$InsightsStateCopyWithImpl<$Res>
    implements $InsightsStateCopyWith<$Res> {
  _$InsightsStateCopyWithImpl(this._self, this._then);

  final InsightsState _self;
  final $Res Function(InsightsState) _then;

/// Create a copy of InsightsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loaded = null,Object? period = null,Object? month = freezed,Object? range = freezed,Object? total = null,Object? breakdown = null,Object? trend = null,Object? whoPaid = null,Object? names = null,}) {
  return _then(InsightsState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as InsightsPeriod,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as MonthKey?,range: freezed == range ? _self.range : range // ignore: cast_nullable_to_non_nullable
as DateRange?,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Paise,breakdown: null == breakdown ? _self.breakdown : breakdown // ignore: cast_nullable_to_non_nullable
as List<CategorySlice>,trend: null == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as Trend,whoPaid: null == whoPaid ? _self.whoPaid : whoPaid // ignore: cast_nullable_to_non_nullable
as List<PayerShare>,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as PayerNames,
  ));
}

}


/// Adds pattern-matching-related methods to [InsightsState].
extension InsightsStatePatterns on InsightsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InsightsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InsightsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InsightsState value)  $default,){
final _that = this;
switch (_that) {
case _InsightsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InsightsState value)?  $default,){
final _that = this;
switch (_that) {
case _InsightsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loaded,  InsightsPeriod period,  MonthKey? month,  DateRange? range,  Paise total,  List<CategorySlice> breakdown,  Trend trend,  List<PayerShare> whoPaid,  PayerNames names)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InsightsState() when $default != null:
return $default(_that.loaded,_that.period,_that.month,_that.range,_that.total,_that.breakdown,_that.trend,_that.whoPaid,_that.names);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loaded,  InsightsPeriod period,  MonthKey? month,  DateRange? range,  Paise total,  List<CategorySlice> breakdown,  Trend trend,  List<PayerShare> whoPaid,  PayerNames names)  $default,) {final _that = this;
switch (_that) {
case _InsightsState():
return $default(_that.loaded,_that.period,_that.month,_that.range,_that.total,_that.breakdown,_that.trend,_that.whoPaid,_that.names);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loaded,  InsightsPeriod period,  MonthKey? month,  DateRange? range,  Paise total,  List<CategorySlice> breakdown,  Trend trend,  List<PayerShare> whoPaid,  PayerNames names)?  $default,) {final _that = this;
switch (_that) {
case _InsightsState() when $default != null:
return $default(_that.loaded,_that.period,_that.month,_that.range,_that.total,_that.breakdown,_that.trend,_that.whoPaid,_that.names);case _:
  return null;

}
}

}

/// @nodoc


class _InsightsState implements InsightsState {
  const _InsightsState({this.loaded = false, this.period = InsightsPeriod.month, this.month, this.range, this.total = Paise.zero,  List<CategorySlice> breakdown = const <CategorySlice>[], this.trend = const (months: <MonthTotals>[], trackingBegan: null),  List<PayerShare> whoPaid = const <PayerShare>[], this.names = const PayerNames(nameA: '', nameB: '')}): _breakdown = breakdown,_whoPaid = whoPaid;
  

@override@JsonKey() final  bool loaded;
@override@JsonKey() final  InsightsPeriod period;
@override final  MonthKey? month;
/// Dates [period] covers.
@override final  DateRange? range;
/// Spent in [period].
@override@JsonKey() final  Paise total;
 final  List<CategorySlice> _breakdown;
@override@JsonKey() List<CategorySlice> get breakdown {
  if (_breakdown is EqualUnmodifiableListView) return _breakdown;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_breakdown);
}

/// Income and spent for the last four months, whatever the [period].
@override@JsonKey() final  Trend trend;
 final  List<PayerShare> _whoPaid;
@override@JsonKey() List<PayerShare> get whoPaid {
  if (_whoPaid is EqualUnmodifiableListView) return _whoPaid;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_whoPaid);
}

@override@JsonKey() final  PayerNames names;

/// Create a copy of InsightsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InsightsStateCopyWith<_InsightsState> get copyWith => __$InsightsStateCopyWithImpl<_InsightsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InsightsState&&(identical(other.loaded, loaded) || other.loaded == loaded)&&(identical(other.period, period) || other.period == period)&&(identical(other.month, month) || other.month == month)&&(identical(other.range, range) || other.range == range)&&(identical(other.total, total) || other.total == total)&&const DeepCollectionEquality().equals(other.breakdown, _breakdown)&&(identical(other.trend, trend) || other.trend == trend)&&const DeepCollectionEquality().equals(other.whoPaid, _whoPaid)&&(identical(other.names, names) || other.names == names));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loaded,period,month,range,total,const DeepCollectionEquality().hash(_breakdown),trend,const DeepCollectionEquality().hash(_whoPaid),names);
}

@override
String toString() {
    return 'InsightsState(loaded: $loaded, period: $period, month: $month, range: $range, total: $total, breakdown: $breakdown, trend: $trend, whoPaid: $whoPaid, names: $names)';
}


}

/// @nodoc
abstract mixin class _$InsightsStateCopyWith<$Res> implements $InsightsStateCopyWith<$Res> {
  factory _$InsightsStateCopyWith(_InsightsState value, $Res Function(_InsightsState) _then) = __$InsightsStateCopyWithImpl;
@override @useResult
$Res call({
 bool loaded, InsightsPeriod period, MonthKey? month, DateRange? range, Paise total, List<CategorySlice> breakdown, Trend trend, List<PayerShare> whoPaid, PayerNames names
});




}
/// @nodoc
class __$InsightsStateCopyWithImpl<$Res>
    implements _$InsightsStateCopyWith<$Res> {
  __$InsightsStateCopyWithImpl(this._self, this._then);

  final _InsightsState _self;
  final $Res Function(_InsightsState) _then;

/// Create a copy of InsightsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loaded = null,Object? period = null,Object? month = freezed,Object? range = freezed,Object? total = null,Object? breakdown = null,Object? trend = null,Object? whoPaid = null,Object? names = null,}) {
  return _then(_InsightsState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as InsightsPeriod,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as MonthKey?,range: freezed == range ? _self.range : range // ignore: cast_nullable_to_non_nullable
as DateRange?,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Paise,breakdown: null == breakdown ? _self._breakdown : breakdown // ignore: cast_nullable_to_non_nullable
as List<CategorySlice>,trend: null == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as Trend,whoPaid: null == whoPaid ? _self._whoPaid : whoPaid // ignore: cast_nullable_to_non_nullable
as List<PayerShare>,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as PayerNames,
  ));
}


}

// dart format on
