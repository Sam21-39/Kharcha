// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Entry {

 String get id; String get householdId; Kind get kind; Paise get amount; DateTime get occurredOn; Payer get payer; String? get categoryId; String? get incomeSource; Payer? get payee; Split get split; String? get paymentMode; String? get note; String? get recurringRuleId; EntrySource get source; DateTime? get clientModifiedAt;
/// Create a copy of Entry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EntryCopyWith<Entry> get copyWith => _$EntryCopyWithImpl<Entry>(this as Entry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Entry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Entry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.householdId, _this.householdId) || other.householdId == _this.householdId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.occurredOn, _this.occurredOn) || other.occurredOn == _this.occurredOn)&&(identical(other.payer, _this.payer) || other.payer == _this.payer)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.incomeSource, _this.incomeSource) || other.incomeSource == _this.incomeSource)&&(identical(other.payee, _this.payee) || other.payee == _this.payee)&&(identical(other.split, _this.split) || other.split == _this.split)&&(identical(other.paymentMode, _this.paymentMode) || other.paymentMode == _this.paymentMode)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.recurringRuleId, _this.recurringRuleId) || other.recurringRuleId == _this.recurringRuleId)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.clientModifiedAt, _this.clientModifiedAt) || other.clientModifiedAt == _this.clientModifiedAt));
}


@override
int get hashCode {
  final _this = this as Entry;
  return Object.hash(runtimeType,_this.id,_this.householdId,_this.kind,_this.amount,_this.occurredOn,_this.payer,_this.categoryId,_this.incomeSource,_this.payee,_this.split,_this.paymentMode,_this.note,_this.recurringRuleId,_this.source,_this.clientModifiedAt);
}

@override
String toString() {
  final _this = this as Entry;
  return 'Entry(id: ${_this.id}, householdId: ${_this.householdId}, kind: ${_this.kind}, amount: ${_this.amount}, occurredOn: ${_this.occurredOn}, payer: ${_this.payer}, categoryId: ${_this.categoryId}, incomeSource: ${_this.incomeSource}, payee: ${_this.payee}, split: ${_this.split}, paymentMode: ${_this.paymentMode}, note: ${_this.note}, recurringRuleId: ${_this.recurringRuleId}, source: ${_this.source}, clientModifiedAt: ${_this.clientModifiedAt})';
}


}

/// @nodoc
abstract mixin class $EntryCopyWith<$Res>  {
  factory $EntryCopyWith(Entry value, $Res Function(Entry) _then) = _$EntryCopyWithImpl;
@useResult
$Res call({
 String id, String householdId, Kind kind, Paise amount, DateTime occurredOn, Payer payer, String? categoryId, String? incomeSource, Payer? payee, Split split, String? paymentMode, String? note, String? recurringRuleId, EntrySource source, DateTime? clientModifiedAt
});




}
/// @nodoc
class _$EntryCopyWithImpl<$Res>
    implements $EntryCopyWith<$Res> {
  _$EntryCopyWithImpl(this._self, this._then);

  final Entry _self;
  final $Res Function(Entry) _then;

/// Create a copy of Entry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? householdId = null,Object? kind = null,Object? amount = null,Object? occurredOn = null,Object? payer = null,Object? categoryId = freezed,Object? incomeSource = freezed,Object? payee = freezed,Object? split = null,Object? paymentMode = freezed,Object? note = freezed,Object? recurringRuleId = freezed,Object? source = null,Object? clientModifiedAt = freezed,}) {
  return _then(Entry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,householdId: null == householdId ? _self.householdId : householdId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as Kind,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Paise,occurredOn: null == occurredOn ? _self.occurredOn : occurredOn // ignore: cast_nullable_to_non_nullable
as DateTime,payer: null == payer ? _self.payer : payer // ignore: cast_nullable_to_non_nullable
as Payer,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,incomeSource: freezed == incomeSource ? _self.incomeSource : incomeSource // ignore: cast_nullable_to_non_nullable
as String?,payee: freezed == payee ? _self.payee : payee // ignore: cast_nullable_to_non_nullable
as Payer?,split: null == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as Split,paymentMode: freezed == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,recurringRuleId: freezed == recurringRuleId ? _self.recurringRuleId : recurringRuleId // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as EntrySource,clientModifiedAt: freezed == clientModifiedAt ? _self.clientModifiedAt : clientModifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Entry].
extension EntryPatterns on Entry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Entry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Entry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Entry value)  $default,){
final _that = this;
switch (_that) {
case _Entry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Entry value)?  $default,){
final _that = this;
switch (_that) {
case _Entry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String householdId,  Kind kind,  Paise amount,  DateTime occurredOn,  Payer payer,  String? categoryId,  String? incomeSource,  Payer? payee,  Split split,  String? paymentMode,  String? note,  String? recurringRuleId,  EntrySource source,  DateTime? clientModifiedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Entry() when $default != null:
return $default(_that.id,_that.householdId,_that.kind,_that.amount,_that.occurredOn,_that.payer,_that.categoryId,_that.incomeSource,_that.payee,_that.split,_that.paymentMode,_that.note,_that.recurringRuleId,_that.source,_that.clientModifiedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String householdId,  Kind kind,  Paise amount,  DateTime occurredOn,  Payer payer,  String? categoryId,  String? incomeSource,  Payer? payee,  Split split,  String? paymentMode,  String? note,  String? recurringRuleId,  EntrySource source,  DateTime? clientModifiedAt)  $default,) {final _that = this;
switch (_that) {
case _Entry():
return $default(_that.id,_that.householdId,_that.kind,_that.amount,_that.occurredOn,_that.payer,_that.categoryId,_that.incomeSource,_that.payee,_that.split,_that.paymentMode,_that.note,_that.recurringRuleId,_that.source,_that.clientModifiedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String householdId,  Kind kind,  Paise amount,  DateTime occurredOn,  Payer payer,  String? categoryId,  String? incomeSource,  Payer? payee,  Split split,  String? paymentMode,  String? note,  String? recurringRuleId,  EntrySource source,  DateTime? clientModifiedAt)?  $default,) {final _that = this;
switch (_that) {
case _Entry() when $default != null:
return $default(_that.id,_that.householdId,_that.kind,_that.amount,_that.occurredOn,_that.payer,_that.categoryId,_that.incomeSource,_that.payee,_that.split,_that.paymentMode,_that.note,_that.recurringRuleId,_that.source,_that.clientModifiedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Entry implements Entry {
  const _Entry({required this.id, required this.householdId, required this.kind, required this.amount, required this.occurredOn, required this.payer, this.categoryId, this.incomeSource, this.payee, this.split = Split.both, this.paymentMode, this.note, this.recurringRuleId, this.source = EntrySource.app, this.clientModifiedAt});
  

@override final  String id;
@override final  String householdId;
@override final  Kind kind;
@override final  Paise amount;
@override final  DateTime occurredOn;
@override final  Payer payer;
@override final  String? categoryId;
@override final  String? incomeSource;
@override final  Payer? payee;
@override@JsonKey() final  Split split;
@override final  String? paymentMode;
@override final  String? note;
@override final  String? recurringRuleId;
@override@JsonKey() final  EntrySource source;
@override final  DateTime? clientModifiedAt;

/// Create a copy of Entry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EntryCopyWith<_Entry> get copyWith => __$EntryCopyWithImpl<_Entry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Entry&&(identical(other.id, id) || other.id == id)&&(identical(other.householdId, householdId) || other.householdId == householdId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.occurredOn, occurredOn) || other.occurredOn == occurredOn)&&(identical(other.payer, payer) || other.payer == payer)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.incomeSource, incomeSource) || other.incomeSource == incomeSource)&&(identical(other.payee, payee) || other.payee == payee)&&(identical(other.split, split) || other.split == split)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.note, note) || other.note == note)&&(identical(other.recurringRuleId, recurringRuleId) || other.recurringRuleId == recurringRuleId)&&(identical(other.source, source) || other.source == source)&&(identical(other.clientModifiedAt, clientModifiedAt) || other.clientModifiedAt == clientModifiedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,householdId,kind,amount,occurredOn,payer,categoryId,incomeSource,payee,split,paymentMode,note,recurringRuleId,source,clientModifiedAt);
}

@override
String toString() {
    return 'Entry(id: $id, householdId: $householdId, kind: $kind, amount: $amount, occurredOn: $occurredOn, payer: $payer, categoryId: $categoryId, incomeSource: $incomeSource, payee: $payee, split: $split, paymentMode: $paymentMode, note: $note, recurringRuleId: $recurringRuleId, source: $source, clientModifiedAt: $clientModifiedAt)';
}


}

/// @nodoc
abstract mixin class _$EntryCopyWith<$Res> implements $EntryCopyWith<$Res> {
  factory _$EntryCopyWith(_Entry value, $Res Function(_Entry) _then) = __$EntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String householdId, Kind kind, Paise amount, DateTime occurredOn, Payer payer, String? categoryId, String? incomeSource, Payer? payee, Split split, String? paymentMode, String? note, String? recurringRuleId, EntrySource source, DateTime? clientModifiedAt
});




}
/// @nodoc
class __$EntryCopyWithImpl<$Res>
    implements _$EntryCopyWith<$Res> {
  __$EntryCopyWithImpl(this._self, this._then);

  final _Entry _self;
  final $Res Function(_Entry) _then;

/// Create a copy of Entry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? householdId = null,Object? kind = null,Object? amount = null,Object? occurredOn = null,Object? payer = null,Object? categoryId = freezed,Object? incomeSource = freezed,Object? payee = freezed,Object? split = null,Object? paymentMode = freezed,Object? note = freezed,Object? recurringRuleId = freezed,Object? source = null,Object? clientModifiedAt = freezed,}) {
  return _then(_Entry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,householdId: null == householdId ? _self.householdId : householdId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as Kind,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Paise,occurredOn: null == occurredOn ? _self.occurredOn : occurredOn // ignore: cast_nullable_to_non_nullable
as DateTime,payer: null == payer ? _self.payer : payer // ignore: cast_nullable_to_non_nullable
as Payer,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,incomeSource: freezed == incomeSource ? _self.incomeSource : incomeSource // ignore: cast_nullable_to_non_nullable
as String?,payee: freezed == payee ? _self.payee : payee // ignore: cast_nullable_to_non_nullable
as Payer?,split: null == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as Split,paymentMode: freezed == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,recurringRuleId: freezed == recurringRuleId ? _self.recurringRuleId : recurringRuleId // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as EntrySource,clientModifiedAt: freezed == clientModifiedAt ? _self.clientModifiedAt : clientModifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
