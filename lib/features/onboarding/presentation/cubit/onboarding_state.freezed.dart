// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OnboardingState {

 bool get loaded;/// Every live category, in display order.
 List<Category> get categories;/// Ids of the categories that get a field, in field order.
 List<String> get shownIds;/// Text of each field, by category id.
 Map<String, String> get drafts; bool get faceId; bool get reminder; bool get finishing;
/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingStateCopyWith<OnboardingState> get copyWith => _$OnboardingStateCopyWithImpl<OnboardingState>(this as OnboardingState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OnboardingState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingState&&(identical(other.loaded, _this.loaded) || other.loaded == _this.loaded)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&const DeepCollectionEquality().equals(other.shownIds, _this.shownIds)&&const DeepCollectionEquality().equals(other.drafts, _this.drafts)&&(identical(other.faceId, _this.faceId) || other.faceId == _this.faceId)&&(identical(other.reminder, _this.reminder) || other.reminder == _this.reminder)&&(identical(other.finishing, _this.finishing) || other.finishing == _this.finishing));
}


@override
int get hashCode {
  final _this = this as OnboardingState;
  return Object.hash(runtimeType,_this.loaded,const DeepCollectionEquality().hash(_this.categories),const DeepCollectionEquality().hash(_this.shownIds),const DeepCollectionEquality().hash(_this.drafts),_this.faceId,_this.reminder,_this.finishing);
}

@override
String toString() {
  final _this = this as OnboardingState;
  return 'OnboardingState(loaded: ${_this.loaded}, categories: ${_this.categories}, shownIds: ${_this.shownIds}, drafts: ${_this.drafts}, faceId: ${_this.faceId}, reminder: ${_this.reminder}, finishing: ${_this.finishing})';
}


}

/// @nodoc
abstract mixin class $OnboardingStateCopyWith<$Res>  {
  factory $OnboardingStateCopyWith(OnboardingState value, $Res Function(OnboardingState) _then) = _$OnboardingStateCopyWithImpl;
@useResult
$Res call({
 bool loaded, List<Category> categories, List<String> shownIds, Map<String, String> drafts, bool faceId, bool reminder, bool finishing
});




}
/// @nodoc
class _$OnboardingStateCopyWithImpl<$Res>
    implements $OnboardingStateCopyWith<$Res> {
  _$OnboardingStateCopyWithImpl(this._self, this._then);

  final OnboardingState _self;
  final $Res Function(OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loaded = null,Object? categories = null,Object? shownIds = null,Object? drafts = null,Object? faceId = null,Object? reminder = null,Object? finishing = null,}) {
  return _then(OnboardingState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,shownIds: null == shownIds ? _self.shownIds : shownIds // ignore: cast_nullable_to_non_nullable
as List<String>,drafts: null == drafts ? _self.drafts : drafts // ignore: cast_nullable_to_non_nullable
as Map<String, String>,faceId: null == faceId ? _self.faceId : faceId // ignore: cast_nullable_to_non_nullable
as bool,reminder: null == reminder ? _self.reminder : reminder // ignore: cast_nullable_to_non_nullable
as bool,finishing: null == finishing ? _self.finishing : finishing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OnboardingState].
extension OnboardingStatePatterns on OnboardingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OnboardingState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OnboardingState value)  $default,){
final _that = this;
switch (_that) {
case _OnboardingState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OnboardingState value)?  $default,){
final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loaded,  List<Category> categories,  List<String> shownIds,  Map<String, String> drafts,  bool faceId,  bool reminder,  bool finishing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
return $default(_that.loaded,_that.categories,_that.shownIds,_that.drafts,_that.faceId,_that.reminder,_that.finishing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loaded,  List<Category> categories,  List<String> shownIds,  Map<String, String> drafts,  bool faceId,  bool reminder,  bool finishing)  $default,) {final _that = this;
switch (_that) {
case _OnboardingState():
return $default(_that.loaded,_that.categories,_that.shownIds,_that.drafts,_that.faceId,_that.reminder,_that.finishing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loaded,  List<Category> categories,  List<String> shownIds,  Map<String, String> drafts,  bool faceId,  bool reminder,  bool finishing)?  $default,) {final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
return $default(_that.loaded,_that.categories,_that.shownIds,_that.drafts,_that.faceId,_that.reminder,_that.finishing);case _:
  return null;

}
}

}

/// @nodoc


class _OnboardingState implements OnboardingState {
  const _OnboardingState({this.loaded = false,  List<Category> categories = const <Category>[],  List<String> shownIds = const <String>[],  Map<String, String> drafts = const <String, String>{}, this.faceId = true, this.reminder = true, this.finishing = false}): _categories = categories,_shownIds = shownIds,_drafts = drafts;
  

@override@JsonKey() final  bool loaded;
/// Every live category, in display order.
 final  List<Category> _categories;
/// Every live category, in display order.
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

/// Ids of the categories that get a field, in field order.
 final  List<String> _shownIds;
/// Ids of the categories that get a field, in field order.
@override@JsonKey() List<String> get shownIds {
  if (_shownIds is EqualUnmodifiableListView) return _shownIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_shownIds);
}

/// Text of each field, by category id.
 final  Map<String, String> _drafts;
/// Text of each field, by category id.
@override@JsonKey() Map<String, String> get drafts {
  if (_drafts is EqualUnmodifiableMapView) return _drafts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_drafts);
}

@override@JsonKey() final  bool faceId;
@override@JsonKey() final  bool reminder;
@override@JsonKey() final  bool finishing;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingStateCopyWith<_OnboardingState> get copyWith => __$OnboardingStateCopyWithImpl<_OnboardingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingState&&(identical(other.loaded, loaded) || other.loaded == loaded)&&const DeepCollectionEquality().equals(other.categories, _categories)&&const DeepCollectionEquality().equals(other.shownIds, _shownIds)&&const DeepCollectionEquality().equals(other.drafts, _drafts)&&(identical(other.faceId, faceId) || other.faceId == faceId)&&(identical(other.reminder, reminder) || other.reminder == reminder)&&(identical(other.finishing, finishing) || other.finishing == finishing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loaded,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_shownIds),const DeepCollectionEquality().hash(_drafts),faceId,reminder,finishing);
}

@override
String toString() {
    return 'OnboardingState(loaded: $loaded, categories: $categories, shownIds: $shownIds, drafts: $drafts, faceId: $faceId, reminder: $reminder, finishing: $finishing)';
}


}

/// @nodoc
abstract mixin class _$OnboardingStateCopyWith<$Res> implements $OnboardingStateCopyWith<$Res> {
  factory _$OnboardingStateCopyWith(_OnboardingState value, $Res Function(_OnboardingState) _then) = __$OnboardingStateCopyWithImpl;
@override @useResult
$Res call({
 bool loaded, List<Category> categories, List<String> shownIds, Map<String, String> drafts, bool faceId, bool reminder, bool finishing
});




}
/// @nodoc
class __$OnboardingStateCopyWithImpl<$Res>
    implements _$OnboardingStateCopyWith<$Res> {
  __$OnboardingStateCopyWithImpl(this._self, this._then);

  final _OnboardingState _self;
  final $Res Function(_OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loaded = null,Object? categories = null,Object? shownIds = null,Object? drafts = null,Object? faceId = null,Object? reminder = null,Object? finishing = null,}) {
  return _then(_OnboardingState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,shownIds: null == shownIds ? _self._shownIds : shownIds // ignore: cast_nullable_to_non_nullable
as List<String>,drafts: null == drafts ? _self._drafts : drafts // ignore: cast_nullable_to_non_nullable
as Map<String, String>,faceId: null == faceId ? _self.faceId : faceId // ignore: cast_nullable_to_non_nullable
as bool,reminder: null == reminder ? _self.reminder : reminder // ignore: cast_nullable_to_non_nullable
as bool,finishing: null == finishing ? _self.finishing : finishing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
