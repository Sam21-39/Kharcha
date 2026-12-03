// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_entry_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AddEntryState {

 DateTime get today; DateTime get date; PayerNames get names; String get digits; Kind get kind; List<Category> get categories; Category? get category; String? get incomeSource; Payer get payer; Split get split; String get paymentMode; String get note; bool get repeat; AddEntryStatus get status; bool get pushedOverBudget;
/// Create a copy of AddEntryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddEntryStateCopyWith<AddEntryState> get copyWith => _$AddEntryStateCopyWithImpl<AddEntryState>(this as AddEntryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AddEntryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddEntryState&&(identical(other.today, _this.today) || other.today == _this.today)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.names, _this.names) || other.names == _this.names)&&(identical(other.digits, _this.digits) || other.digits == _this.digits)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.incomeSource, _this.incomeSource) || other.incomeSource == _this.incomeSource)&&(identical(other.payer, _this.payer) || other.payer == _this.payer)&&(identical(other.split, _this.split) || other.split == _this.split)&&(identical(other.paymentMode, _this.paymentMode) || other.paymentMode == _this.paymentMode)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.repeat, _this.repeat) || other.repeat == _this.repeat)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.pushedOverBudget, _this.pushedOverBudget) || other.pushedOverBudget == _this.pushedOverBudget));
}


@override
int get hashCode {
  final _this = this as AddEntryState;
  return Object.hash(runtimeType,_this.today,_this.date,_this.names,_this.digits,_this.kind,const DeepCollectionEquality().hash(_this.categories),_this.category,_this.incomeSource,_this.payer,_this.split,_this.paymentMode,_this.note,_this.repeat,_this.status,_this.pushedOverBudget);
}

@override
String toString() {
  final _this = this as AddEntryState;
  return 'AddEntryState(today: ${_this.today}, date: ${_this.date}, names: ${_this.names}, digits: ${_this.digits}, kind: ${_this.kind}, categories: ${_this.categories}, category: ${_this.category}, incomeSource: ${_this.incomeSource}, payer: ${_this.payer}, split: ${_this.split}, paymentMode: ${_this.paymentMode}, note: ${_this.note}, repeat: ${_this.repeat}, status: ${_this.status}, pushedOverBudget: ${_this.pushedOverBudget})';
}


}

/// @nodoc
abstract mixin class $AddEntryStateCopyWith<$Res>  {
  factory $AddEntryStateCopyWith(AddEntryState value, $Res Function(AddEntryState) _then) = _$AddEntryStateCopyWithImpl;
@useResult
$Res call({
 DateTime today, DateTime date, PayerNames names, String digits, Kind kind, List<Category> categories, Category? category, String? incomeSource, Payer payer, Split split, String paymentMode, String note, bool repeat, AddEntryStatus status, bool pushedOverBudget
});


$CategoryCopyWith<$Res>? get category;

}
/// @nodoc
class _$AddEntryStateCopyWithImpl<$Res>
    implements $AddEntryStateCopyWith<$Res> {
  _$AddEntryStateCopyWithImpl(this._self, this._then);

  final AddEntryState _self;
  final $Res Function(AddEntryState) _then;

/// Create a copy of AddEntryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? today = null,Object? date = null,Object? names = null,Object? digits = null,Object? kind = null,Object? categories = null,Object? category = freezed,Object? incomeSource = freezed,Object? payer = null,Object? split = null,Object? paymentMode = null,Object? note = null,Object? repeat = null,Object? status = null,Object? pushedOverBudget = null,}) {
  return _then(AddEntryState(
today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as PayerNames,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as Kind,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Category?,incomeSource: freezed == incomeSource ? _self.incomeSource : incomeSource // ignore: cast_nullable_to_non_nullable
as String?,payer: null == payer ? _self.payer : payer // ignore: cast_nullable_to_non_nullable
as Payer,split: null == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as Split,paymentMode: null == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,repeat: null == repeat ? _self.repeat : repeat // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AddEntryStatus,pushedOverBudget: null == pushedOverBudget ? _self.pushedOverBudget : pushedOverBudget // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AddEntryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $CategoryCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}


/// Adds pattern-matching-related methods to [AddEntryState].
extension AddEntryStatePatterns on AddEntryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddEntryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddEntryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddEntryState value)  $default,){
final _that = this;
switch (_that) {
case _AddEntryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddEntryState value)?  $default,){
final _that = this;
switch (_that) {
case _AddEntryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime today,  DateTime date,  PayerNames names,  String digits,  Kind kind,  List<Category> categories,  Category? category,  String? incomeSource,  Payer payer,  Split split,  String paymentMode,  String note,  bool repeat,  AddEntryStatus status,  bool pushedOverBudget)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddEntryState() when $default != null:
return $default(_that.today,_that.date,_that.names,_that.digits,_that.kind,_that.categories,_that.category,_that.incomeSource,_that.payer,_that.split,_that.paymentMode,_that.note,_that.repeat,_that.status,_that.pushedOverBudget);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime today,  DateTime date,  PayerNames names,  String digits,  Kind kind,  List<Category> categories,  Category? category,  String? incomeSource,  Payer payer,  Split split,  String paymentMode,  String note,  bool repeat,  AddEntryStatus status,  bool pushedOverBudget)  $default,) {final _that = this;
switch (_that) {
case _AddEntryState():
return $default(_that.today,_that.date,_that.names,_that.digits,_that.kind,_that.categories,_that.category,_that.incomeSource,_that.payer,_that.split,_that.paymentMode,_that.note,_that.repeat,_that.status,_that.pushedOverBudget);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime today,  DateTime date,  PayerNames names,  String digits,  Kind kind,  List<Category> categories,  Category? category,  String? incomeSource,  Payer payer,  Split split,  String paymentMode,  String note,  bool repeat,  AddEntryStatus status,  bool pushedOverBudget)?  $default,) {final _that = this;
switch (_that) {
case _AddEntryState() when $default != null:
return $default(_that.today,_that.date,_that.names,_that.digits,_that.kind,_that.categories,_that.category,_that.incomeSource,_that.payer,_that.split,_that.paymentMode,_that.note,_that.repeat,_that.status,_that.pushedOverBudget);case _:
  return null;

}
}

}

/// @nodoc


class _AddEntryState implements AddEntryState {
  const _AddEntryState({required this.today, required this.date, this.names = const PayerNames(nameA: '', nameB: ''), this.digits = '', this.kind = Kind.expense,  List<Category> categories = const <Category>[], this.category, this.incomeSource, this.payer = Payer.a, this.split = Split.both, this.paymentMode = 'UPI', this.note = '', this.repeat = false, this.status = AddEntryStatus.editing, this.pushedOverBudget = false}): _categories = categories;
  

@override final  DateTime today;
@override final  DateTime date;
@override@JsonKey() final  PayerNames names;
@override@JsonKey() final  String digits;
@override@JsonKey() final  Kind kind;
 final  List<Category> _categories;
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

@override final  Category? category;
@override final  String? incomeSource;
@override@JsonKey() final  Payer payer;
@override@JsonKey() final  Split split;
@override@JsonKey() final  String paymentMode;
@override@JsonKey() final  String note;
@override@JsonKey() final  bool repeat;
@override@JsonKey() final  AddEntryStatus status;
@override@JsonKey() final  bool pushedOverBudget;

/// Create a copy of AddEntryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddEntryStateCopyWith<_AddEntryState> get copyWith => __$AddEntryStateCopyWithImpl<_AddEntryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddEntryState&&(identical(other.today, today) || other.today == today)&&(identical(other.date, date) || other.date == date)&&(identical(other.names, names) || other.names == names)&&(identical(other.digits, digits) || other.digits == digits)&&(identical(other.kind, kind) || other.kind == kind)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.category, category) || other.category == category)&&(identical(other.incomeSource, incomeSource) || other.incomeSource == incomeSource)&&(identical(other.payer, payer) || other.payer == payer)&&(identical(other.split, split) || other.split == split)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.note, note) || other.note == note)&&(identical(other.repeat, repeat) || other.repeat == repeat)&&(identical(other.status, status) || other.status == status)&&(identical(other.pushedOverBudget, pushedOverBudget) || other.pushedOverBudget == pushedOverBudget));
}


@override
int get hashCode {
    return Object.hash(runtimeType,today,date,names,digits,kind,const DeepCollectionEquality().hash(_categories),category,incomeSource,payer,split,paymentMode,note,repeat,status,pushedOverBudget);
}

@override
String toString() {
    return 'AddEntryState(today: $today, date: $date, names: $names, digits: $digits, kind: $kind, categories: $categories, category: $category, incomeSource: $incomeSource, payer: $payer, split: $split, paymentMode: $paymentMode, note: $note, repeat: $repeat, status: $status, pushedOverBudget: $pushedOverBudget)';
}


}

/// @nodoc
abstract mixin class _$AddEntryStateCopyWith<$Res> implements $AddEntryStateCopyWith<$Res> {
  factory _$AddEntryStateCopyWith(_AddEntryState value, $Res Function(_AddEntryState) _then) = __$AddEntryStateCopyWithImpl;
@override @useResult
$Res call({
 DateTime today, DateTime date, PayerNames names, String digits, Kind kind, List<Category> categories, Category? category, String? incomeSource, Payer payer, Split split, String paymentMode, String note, bool repeat, AddEntryStatus status, bool pushedOverBudget
});


@override $CategoryCopyWith<$Res>? get category;

}
/// @nodoc
class __$AddEntryStateCopyWithImpl<$Res>
    implements _$AddEntryStateCopyWith<$Res> {
  __$AddEntryStateCopyWithImpl(this._self, this._then);

  final _AddEntryState _self;
  final $Res Function(_AddEntryState) _then;

/// Create a copy of AddEntryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? today = null,Object? date = null,Object? names = null,Object? digits = null,Object? kind = null,Object? categories = null,Object? category = freezed,Object? incomeSource = freezed,Object? payer = null,Object? split = null,Object? paymentMode = null,Object? note = null,Object? repeat = null,Object? status = null,Object? pushedOverBudget = null,}) {
  return _then(_AddEntryState(
today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as PayerNames,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as Kind,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Category?,incomeSource: freezed == incomeSource ? _self.incomeSource : incomeSource // ignore: cast_nullable_to_non_nullable
as String?,payer: null == payer ? _self.payer : payer // ignore: cast_nullable_to_non_nullable
as Payer,split: null == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as Split,paymentMode: null == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,repeat: null == repeat ? _self.repeat : repeat // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AddEntryStatus,pushedOverBudget: null == pushedOverBudget ? _self.pushedOverBudget : pushedOverBudget // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AddEntryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $CategoryCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}

// dart format on
