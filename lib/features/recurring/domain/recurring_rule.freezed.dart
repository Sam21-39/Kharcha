// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recurring_rule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecurringTemplate {

 Kind get kind; Paise get amount; Payer get payer; String? get categoryId; String? get incomeSource; Split get split; String? get paymentMode; String? get note;
/// Create a copy of RecurringTemplate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecurringTemplateCopyWith<RecurringTemplate> get copyWith => _$RecurringTemplateCopyWithImpl<RecurringTemplate>(this as RecurringTemplate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecurringTemplate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecurringTemplate&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.payer, _this.payer) || other.payer == _this.payer)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.incomeSource, _this.incomeSource) || other.incomeSource == _this.incomeSource)&&(identical(other.split, _this.split) || other.split == _this.split)&&(identical(other.paymentMode, _this.paymentMode) || other.paymentMode == _this.paymentMode)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as RecurringTemplate;
  return Object.hash(runtimeType,_this.kind,_this.amount,_this.payer,_this.categoryId,_this.incomeSource,_this.split,_this.paymentMode,_this.note);
}

@override
String toString() {
  final _this = this as RecurringTemplate;
  return 'RecurringTemplate(kind: ${_this.kind}, amount: ${_this.amount}, payer: ${_this.payer}, categoryId: ${_this.categoryId}, incomeSource: ${_this.incomeSource}, split: ${_this.split}, paymentMode: ${_this.paymentMode}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $RecurringTemplateCopyWith<$Res>  {
  factory $RecurringTemplateCopyWith(RecurringTemplate value, $Res Function(RecurringTemplate) _then) = _$RecurringTemplateCopyWithImpl;
@useResult
$Res call({
 Kind kind, Paise amount, Payer payer, String? categoryId, String? incomeSource, Split split, String? paymentMode, String? note
});




}
/// @nodoc
class _$RecurringTemplateCopyWithImpl<$Res>
    implements $RecurringTemplateCopyWith<$Res> {
  _$RecurringTemplateCopyWithImpl(this._self, this._then);

  final RecurringTemplate _self;
  final $Res Function(RecurringTemplate) _then;

/// Create a copy of RecurringTemplate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? amount = null,Object? payer = null,Object? categoryId = freezed,Object? incomeSource = freezed,Object? split = null,Object? paymentMode = freezed,Object? note = freezed,}) {
  return _then(RecurringTemplate(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as Kind,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Paise,payer: null == payer ? _self.payer : payer // ignore: cast_nullable_to_non_nullable
as Payer,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,incomeSource: freezed == incomeSource ? _self.incomeSource : incomeSource // ignore: cast_nullable_to_non_nullable
as String?,split: null == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as Split,paymentMode: freezed == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecurringTemplate].
extension RecurringTemplatePatterns on RecurringTemplate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecurringTemplate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecurringTemplate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecurringTemplate value)  $default,){
final _that = this;
switch (_that) {
case _RecurringTemplate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecurringTemplate value)?  $default,){
final _that = this;
switch (_that) {
case _RecurringTemplate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Kind kind,  Paise amount,  Payer payer,  String? categoryId,  String? incomeSource,  Split split,  String? paymentMode,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecurringTemplate() when $default != null:
return $default(_that.kind,_that.amount,_that.payer,_that.categoryId,_that.incomeSource,_that.split,_that.paymentMode,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Kind kind,  Paise amount,  Payer payer,  String? categoryId,  String? incomeSource,  Split split,  String? paymentMode,  String? note)  $default,) {final _that = this;
switch (_that) {
case _RecurringTemplate():
return $default(_that.kind,_that.amount,_that.payer,_that.categoryId,_that.incomeSource,_that.split,_that.paymentMode,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Kind kind,  Paise amount,  Payer payer,  String? categoryId,  String? incomeSource,  Split split,  String? paymentMode,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _RecurringTemplate() when $default != null:
return $default(_that.kind,_that.amount,_that.payer,_that.categoryId,_that.incomeSource,_that.split,_that.paymentMode,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _RecurringTemplate implements RecurringTemplate {
  const _RecurringTemplate({required this.kind, required this.amount, required this.payer, this.categoryId, this.incomeSource, this.split = Split.both, this.paymentMode, this.note});
  

@override final  Kind kind;
@override final  Paise amount;
@override final  Payer payer;
@override final  String? categoryId;
@override final  String? incomeSource;
@override@JsonKey() final  Split split;
@override final  String? paymentMode;
@override final  String? note;

/// Create a copy of RecurringTemplate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecurringTemplateCopyWith<_RecurringTemplate> get copyWith => __$RecurringTemplateCopyWithImpl<_RecurringTemplate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecurringTemplate&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.payer, payer) || other.payer == payer)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.incomeSource, incomeSource) || other.incomeSource == incomeSource)&&(identical(other.split, split) || other.split == split)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,amount,payer,categoryId,incomeSource,split,paymentMode,note);
}

@override
String toString() {
    return 'RecurringTemplate(kind: $kind, amount: $amount, payer: $payer, categoryId: $categoryId, incomeSource: $incomeSource, split: $split, paymentMode: $paymentMode, note: $note)';
}


}

/// @nodoc
abstract mixin class _$RecurringTemplateCopyWith<$Res> implements $RecurringTemplateCopyWith<$Res> {
  factory _$RecurringTemplateCopyWith(_RecurringTemplate value, $Res Function(_RecurringTemplate) _then) = __$RecurringTemplateCopyWithImpl;
@override @useResult
$Res call({
 Kind kind, Paise amount, Payer payer, String? categoryId, String? incomeSource, Split split, String? paymentMode, String? note
});




}
/// @nodoc
class __$RecurringTemplateCopyWithImpl<$Res>
    implements _$RecurringTemplateCopyWith<$Res> {
  __$RecurringTemplateCopyWithImpl(this._self, this._then);

  final _RecurringTemplate _self;
  final $Res Function(_RecurringTemplate) _then;

/// Create a copy of RecurringTemplate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? amount = null,Object? payer = null,Object? categoryId = freezed,Object? incomeSource = freezed,Object? split = null,Object? paymentMode = freezed,Object? note = freezed,}) {
  return _then(_RecurringTemplate(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as Kind,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Paise,payer: null == payer ? _self.payer : payer // ignore: cast_nullable_to_non_nullable
as Payer,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,incomeSource: freezed == incomeSource ? _self.incomeSource : incomeSource // ignore: cast_nullable_to_non_nullable
as String?,split: null == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as Split,paymentMode: freezed == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$RecurringRule {

 String get id; String get householdId; RecurringTemplate get template; int get dayOfMonth; DateTime get startsOn; DateTime? get endsOn;/// Months in which nothing is generated.
 List<MonthKey> get skippedMonths; bool get paused;
/// Create a copy of RecurringRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecurringRuleCopyWith<RecurringRule> get copyWith => _$RecurringRuleCopyWithImpl<RecurringRule>(this as RecurringRule, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecurringRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecurringRule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.householdId, _this.householdId) || other.householdId == _this.householdId)&&(identical(other.template, _this.template) || other.template == _this.template)&&(identical(other.dayOfMonth, _this.dayOfMonth) || other.dayOfMonth == _this.dayOfMonth)&&(identical(other.startsOn, _this.startsOn) || other.startsOn == _this.startsOn)&&(identical(other.endsOn, _this.endsOn) || other.endsOn == _this.endsOn)&&const DeepCollectionEquality().equals(other.skippedMonths, _this.skippedMonths)&&(identical(other.paused, _this.paused) || other.paused == _this.paused));
}


@override
int get hashCode {
  final _this = this as RecurringRule;
  return Object.hash(runtimeType,_this.id,_this.householdId,_this.template,_this.dayOfMonth,_this.startsOn,_this.endsOn,const DeepCollectionEquality().hash(_this.skippedMonths),_this.paused);
}

@override
String toString() {
  final _this = this as RecurringRule;
  return 'RecurringRule(id: ${_this.id}, householdId: ${_this.householdId}, template: ${_this.template}, dayOfMonth: ${_this.dayOfMonth}, startsOn: ${_this.startsOn}, endsOn: ${_this.endsOn}, skippedMonths: ${_this.skippedMonths}, paused: ${_this.paused})';
}


}

/// @nodoc
abstract mixin class $RecurringRuleCopyWith<$Res>  {
  factory $RecurringRuleCopyWith(RecurringRule value, $Res Function(RecurringRule) _then) = _$RecurringRuleCopyWithImpl;
@useResult
$Res call({
 String id, String householdId, RecurringTemplate template, int dayOfMonth, DateTime startsOn, DateTime? endsOn, List<MonthKey> skippedMonths, bool paused
});


$RecurringTemplateCopyWith<$Res> get template;

}
/// @nodoc
class _$RecurringRuleCopyWithImpl<$Res>
    implements $RecurringRuleCopyWith<$Res> {
  _$RecurringRuleCopyWithImpl(this._self, this._then);

  final RecurringRule _self;
  final $Res Function(RecurringRule) _then;

/// Create a copy of RecurringRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? householdId = null,Object? template = null,Object? dayOfMonth = null,Object? startsOn = null,Object? endsOn = freezed,Object? skippedMonths = null,Object? paused = null,}) {
  return _then(RecurringRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,householdId: null == householdId ? _self.householdId : householdId // ignore: cast_nullable_to_non_nullable
as String,template: null == template ? _self.template : template // ignore: cast_nullable_to_non_nullable
as RecurringTemplate,dayOfMonth: null == dayOfMonth ? _self.dayOfMonth : dayOfMonth // ignore: cast_nullable_to_non_nullable
as int,startsOn: null == startsOn ? _self.startsOn : startsOn // ignore: cast_nullable_to_non_nullable
as DateTime,endsOn: freezed == endsOn ? _self.endsOn : endsOn // ignore: cast_nullable_to_non_nullable
as DateTime?,skippedMonths: null == skippedMonths ? _self.skippedMonths : skippedMonths // ignore: cast_nullable_to_non_nullable
as List<MonthKey>,paused: null == paused ? _self.paused : paused // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of RecurringRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecurringTemplateCopyWith<$Res> get template {
  
  return $RecurringTemplateCopyWith<$Res>(_self.template, (value) {
    return _then(_self.copyWith(template: value));
  });
}
}


/// Adds pattern-matching-related methods to [RecurringRule].
extension RecurringRulePatterns on RecurringRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecurringRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecurringRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecurringRule value)  $default,){
final _that = this;
switch (_that) {
case _RecurringRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecurringRule value)?  $default,){
final _that = this;
switch (_that) {
case _RecurringRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String householdId,  RecurringTemplate template,  int dayOfMonth,  DateTime startsOn,  DateTime? endsOn,  List<MonthKey> skippedMonths,  bool paused)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecurringRule() when $default != null:
return $default(_that.id,_that.householdId,_that.template,_that.dayOfMonth,_that.startsOn,_that.endsOn,_that.skippedMonths,_that.paused);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String householdId,  RecurringTemplate template,  int dayOfMonth,  DateTime startsOn,  DateTime? endsOn,  List<MonthKey> skippedMonths,  bool paused)  $default,) {final _that = this;
switch (_that) {
case _RecurringRule():
return $default(_that.id,_that.householdId,_that.template,_that.dayOfMonth,_that.startsOn,_that.endsOn,_that.skippedMonths,_that.paused);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String householdId,  RecurringTemplate template,  int dayOfMonth,  DateTime startsOn,  DateTime? endsOn,  List<MonthKey> skippedMonths,  bool paused)?  $default,) {final _that = this;
switch (_that) {
case _RecurringRule() when $default != null:
return $default(_that.id,_that.householdId,_that.template,_that.dayOfMonth,_that.startsOn,_that.endsOn,_that.skippedMonths,_that.paused);case _:
  return null;

}
}

}

/// @nodoc


class _RecurringRule implements RecurringRule {
  const _RecurringRule({required this.id, required this.householdId, required this.template, required this.dayOfMonth, required this.startsOn, this.endsOn,  List<MonthKey> skippedMonths = const <MonthKey>[], this.paused = false}): _skippedMonths = skippedMonths;
  

@override final  String id;
@override final  String householdId;
@override final  RecurringTemplate template;
@override final  int dayOfMonth;
@override final  DateTime startsOn;
@override final  DateTime? endsOn;
/// Months in which nothing is generated.
 final  List<MonthKey> _skippedMonths;
/// Months in which nothing is generated.
@override@JsonKey() List<MonthKey> get skippedMonths {
  if (_skippedMonths is EqualUnmodifiableListView) return _skippedMonths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skippedMonths);
}

@override@JsonKey() final  bool paused;

/// Create a copy of RecurringRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecurringRuleCopyWith<_RecurringRule> get copyWith => __$RecurringRuleCopyWithImpl<_RecurringRule>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecurringRule&&(identical(other.id, id) || other.id == id)&&(identical(other.householdId, householdId) || other.householdId == householdId)&&(identical(other.template, template) || other.template == template)&&(identical(other.dayOfMonth, dayOfMonth) || other.dayOfMonth == dayOfMonth)&&(identical(other.startsOn, startsOn) || other.startsOn == startsOn)&&(identical(other.endsOn, endsOn) || other.endsOn == endsOn)&&const DeepCollectionEquality().equals(other.skippedMonths, _skippedMonths)&&(identical(other.paused, paused) || other.paused == paused));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,householdId,template,dayOfMonth,startsOn,endsOn,const DeepCollectionEquality().hash(_skippedMonths),paused);
}

@override
String toString() {
    return 'RecurringRule(id: $id, householdId: $householdId, template: $template, dayOfMonth: $dayOfMonth, startsOn: $startsOn, endsOn: $endsOn, skippedMonths: $skippedMonths, paused: $paused)';
}


}

/// @nodoc
abstract mixin class _$RecurringRuleCopyWith<$Res> implements $RecurringRuleCopyWith<$Res> {
  factory _$RecurringRuleCopyWith(_RecurringRule value, $Res Function(_RecurringRule) _then) = __$RecurringRuleCopyWithImpl;
@override @useResult
$Res call({
 String id, String householdId, RecurringTemplate template, int dayOfMonth, DateTime startsOn, DateTime? endsOn, List<MonthKey> skippedMonths, bool paused
});


@override $RecurringTemplateCopyWith<$Res> get template;

}
/// @nodoc
class __$RecurringRuleCopyWithImpl<$Res>
    implements _$RecurringRuleCopyWith<$Res> {
  __$RecurringRuleCopyWithImpl(this._self, this._then);

  final _RecurringRule _self;
  final $Res Function(_RecurringRule) _then;

/// Create a copy of RecurringRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? householdId = null,Object? template = null,Object? dayOfMonth = null,Object? startsOn = null,Object? endsOn = freezed,Object? skippedMonths = null,Object? paused = null,}) {
  return _then(_RecurringRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,householdId: null == householdId ? _self.householdId : householdId // ignore: cast_nullable_to_non_nullable
as String,template: null == template ? _self.template : template // ignore: cast_nullable_to_non_nullable
as RecurringTemplate,dayOfMonth: null == dayOfMonth ? _self.dayOfMonth : dayOfMonth // ignore: cast_nullable_to_non_nullable
as int,startsOn: null == startsOn ? _self.startsOn : startsOn // ignore: cast_nullable_to_non_nullable
as DateTime,endsOn: freezed == endsOn ? _self.endsOn : endsOn // ignore: cast_nullable_to_non_nullable
as DateTime?,skippedMonths: null == skippedMonths ? _self._skippedMonths : skippedMonths // ignore: cast_nullable_to_non_nullable
as List<MonthKey>,paused: null == paused ? _self.paused : paused // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of RecurringRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecurringTemplateCopyWith<$Res> get template {
  
  return $RecurringTemplateCopyWith<$Res>(_self.template, (value) {
    return _then(_self.copyWith(template: value));
  });
}
}

// dart format on
