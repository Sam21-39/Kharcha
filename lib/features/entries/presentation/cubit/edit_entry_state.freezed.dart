// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'edit_entry_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EditEntryState {

 EditEntryStatus get status;/// Today, for date labels; set by load.
 DateTime? get today;/// The entry as stored.
 Entry? get original;/// The entry with the user's edits (its amount is the last valid one).
 Entry? get draft;/// What is in the amount field.
 String get amountText;/// Repeat toggle: whether the entry has a rule once saved.
 bool get repeat;/// The live rule the entry is linked to, if any; set by load.
 String? get ruleId;/// Whether [draft] differs from [original] once both are normalized, or
/// the repeat toggle differs from the stored rule.
 bool get dirty; PayerNames get names; List<Category> get categories;
/// Create a copy of EditEntryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EditEntryStateCopyWith<EditEntryState> get copyWith => _$EditEntryStateCopyWithImpl<EditEntryState>(this as EditEntryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EditEntryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EditEntryState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.today, _this.today) || other.today == _this.today)&&(identical(other.original, _this.original) || other.original == _this.original)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.amountText, _this.amountText) || other.amountText == _this.amountText)&&(identical(other.repeat, _this.repeat) || other.repeat == _this.repeat)&&(identical(other.ruleId, _this.ruleId) || other.ruleId == _this.ruleId)&&(identical(other.dirty, _this.dirty) || other.dirty == _this.dirty)&&(identical(other.names, _this.names) || other.names == _this.names)&&const DeepCollectionEquality().equals(other.categories, _this.categories));
}


@override
int get hashCode {
  final _this = this as EditEntryState;
  return Object.hash(runtimeType,_this.status,_this.today,_this.original,_this.draft,_this.amountText,_this.repeat,_this.ruleId,_this.dirty,_this.names,const DeepCollectionEquality().hash(_this.categories));
}

@override
String toString() {
  final _this = this as EditEntryState;
  return 'EditEntryState(status: ${_this.status}, today: ${_this.today}, original: ${_this.original}, draft: ${_this.draft}, amountText: ${_this.amountText}, repeat: ${_this.repeat}, ruleId: ${_this.ruleId}, dirty: ${_this.dirty}, names: ${_this.names}, categories: ${_this.categories})';
}


}

/// @nodoc
abstract mixin class $EditEntryStateCopyWith<$Res>  {
  factory $EditEntryStateCopyWith(EditEntryState value, $Res Function(EditEntryState) _then) = _$EditEntryStateCopyWithImpl;
@useResult
$Res call({
 EditEntryStatus status, DateTime? today, Entry? original, Entry? draft, String amountText, bool repeat, String? ruleId, bool dirty, PayerNames names, List<Category> categories
});


$EntryCopyWith<$Res>? get original;$EntryCopyWith<$Res>? get draft;

}
/// @nodoc
class _$EditEntryStateCopyWithImpl<$Res>
    implements $EditEntryStateCopyWith<$Res> {
  _$EditEntryStateCopyWithImpl(this._self, this._then);

  final EditEntryState _self;
  final $Res Function(EditEntryState) _then;

/// Create a copy of EditEntryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? today = freezed,Object? original = freezed,Object? draft = freezed,Object? amountText = null,Object? repeat = null,Object? ruleId = freezed,Object? dirty = null,Object? names = null,Object? categories = null,}) {
  return _then(EditEntryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EditEntryStatus,today: freezed == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime?,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Entry?,draft: freezed == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as Entry?,amountText: null == amountText ? _self.amountText : amountText // ignore: cast_nullable_to_non_nullable
as String,repeat: null == repeat ? _self.repeat : repeat // ignore: cast_nullable_to_non_nullable
as bool,ruleId: freezed == ruleId ? _self.ruleId : ruleId // ignore: cast_nullable_to_non_nullable
as String?,dirty: null == dirty ? _self.dirty : dirty // ignore: cast_nullable_to_non_nullable
as bool,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as PayerNames,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}
/// Create a copy of EditEntryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $EntryCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}/// Create a copy of EditEntryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryCopyWith<$Res>? get draft {
    if (_self.draft == null) {
    return null;
  }

  return $EntryCopyWith<$Res>(_self.draft!, (value) {
    return _then(_self.copyWith(draft: value));
  });
}
}


/// Adds pattern-matching-related methods to [EditEntryState].
extension EditEntryStatePatterns on EditEntryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EditEntryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EditEntryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EditEntryState value)  $default,){
final _that = this;
switch (_that) {
case _EditEntryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EditEntryState value)?  $default,){
final _that = this;
switch (_that) {
case _EditEntryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( EditEntryStatus status,  DateTime? today,  Entry? original,  Entry? draft,  String amountText,  bool repeat,  String? ruleId,  bool dirty,  PayerNames names,  List<Category> categories)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EditEntryState() when $default != null:
return $default(_that.status,_that.today,_that.original,_that.draft,_that.amountText,_that.repeat,_that.ruleId,_that.dirty,_that.names,_that.categories);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( EditEntryStatus status,  DateTime? today,  Entry? original,  Entry? draft,  String amountText,  bool repeat,  String? ruleId,  bool dirty,  PayerNames names,  List<Category> categories)  $default,) {final _that = this;
switch (_that) {
case _EditEntryState():
return $default(_that.status,_that.today,_that.original,_that.draft,_that.amountText,_that.repeat,_that.ruleId,_that.dirty,_that.names,_that.categories);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( EditEntryStatus status,  DateTime? today,  Entry? original,  Entry? draft,  String amountText,  bool repeat,  String? ruleId,  bool dirty,  PayerNames names,  List<Category> categories)?  $default,) {final _that = this;
switch (_that) {
case _EditEntryState() when $default != null:
return $default(_that.status,_that.today,_that.original,_that.draft,_that.amountText,_that.repeat,_that.ruleId,_that.dirty,_that.names,_that.categories);case _:
  return null;

}
}

}

/// @nodoc


class _EditEntryState implements EditEntryState {
  const _EditEntryState({this.status = EditEntryStatus.loading, this.today, this.original, this.draft, this.amountText = '', this.repeat = false, this.ruleId, this.dirty = false, this.names = const PayerNames(nameA: '', nameB: ''),  List<Category> categories = const <Category>[]}): _categories = categories;
  

@override@JsonKey() final  EditEntryStatus status;
/// Today, for date labels; set by load.
@override final  DateTime? today;
/// The entry as stored.
@override final  Entry? original;
/// The entry with the user's edits (its amount is the last valid one).
@override final  Entry? draft;
/// What is in the amount field.
@override@JsonKey() final  String amountText;
/// Repeat toggle: whether the entry has a rule once saved.
@override@JsonKey() final  bool repeat;
/// The live rule the entry is linked to, if any; set by load.
@override final  String? ruleId;
/// Whether [draft] differs from [original] once both are normalized, or
/// the repeat toggle differs from the stored rule.
@override@JsonKey() final  bool dirty;
@override@JsonKey() final  PayerNames names;
 final  List<Category> _categories;
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of EditEntryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EditEntryStateCopyWith<_EditEntryState> get copyWith => __$EditEntryStateCopyWithImpl<_EditEntryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EditEntryState&&(identical(other.status, status) || other.status == status)&&(identical(other.today, today) || other.today == today)&&(identical(other.original, original) || other.original == original)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.amountText, amountText) || other.amountText == amountText)&&(identical(other.repeat, repeat) || other.repeat == repeat)&&(identical(other.ruleId, ruleId) || other.ruleId == ruleId)&&(identical(other.dirty, dirty) || other.dirty == dirty)&&(identical(other.names, names) || other.names == names)&&const DeepCollectionEquality().equals(other.categories, _categories));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,today,original,draft,amountText,repeat,ruleId,dirty,names,const DeepCollectionEquality().hash(_categories));
}

@override
String toString() {
    return 'EditEntryState(status: $status, today: $today, original: $original, draft: $draft, amountText: $amountText, repeat: $repeat, ruleId: $ruleId, dirty: $dirty, names: $names, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$EditEntryStateCopyWith<$Res> implements $EditEntryStateCopyWith<$Res> {
  factory _$EditEntryStateCopyWith(_EditEntryState value, $Res Function(_EditEntryState) _then) = __$EditEntryStateCopyWithImpl;
@override @useResult
$Res call({
 EditEntryStatus status, DateTime? today, Entry? original, Entry? draft, String amountText, bool repeat, String? ruleId, bool dirty, PayerNames names, List<Category> categories
});


@override $EntryCopyWith<$Res>? get original;@override $EntryCopyWith<$Res>? get draft;

}
/// @nodoc
class __$EditEntryStateCopyWithImpl<$Res>
    implements _$EditEntryStateCopyWith<$Res> {
  __$EditEntryStateCopyWithImpl(this._self, this._then);

  final _EditEntryState _self;
  final $Res Function(_EditEntryState) _then;

/// Create a copy of EditEntryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? today = freezed,Object? original = freezed,Object? draft = freezed,Object? amountText = null,Object? repeat = null,Object? ruleId = freezed,Object? dirty = null,Object? names = null,Object? categories = null,}) {
  return _then(_EditEntryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EditEntryStatus,today: freezed == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime?,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Entry?,draft: freezed == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as Entry?,amountText: null == amountText ? _self.amountText : amountText // ignore: cast_nullable_to_non_nullable
as String,repeat: null == repeat ? _self.repeat : repeat // ignore: cast_nullable_to_non_nullable
as bool,ruleId: freezed == ruleId ? _self.ruleId : ruleId // ignore: cast_nullable_to_non_nullable
as String?,dirty: null == dirty ? _self.dirty : dirty // ignore: cast_nullable_to_non_nullable
as bool,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as PayerNames,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}

/// Create a copy of EditEntryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $EntryCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}/// Create a copy of EditEntryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryCopyWith<$Res>? get draft {
    if (_self.draft == null) {
    return null;
  }

  return $EntryCopyWith<$Res>(_self.draft!, (value) {
    return _then(_self.copyWith(draft: value));
  });
}
}

// dart format on
