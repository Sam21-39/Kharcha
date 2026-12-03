// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Profile {

 String get householdId; String get selfSlot; String get nameA; String get nameB; String? get supabaseUserId; String? get email; bool get onboarded; bool get faceIdLock; bool get reminderEnabled; String get reminderTime; bool get reminderSkipIfLogged; String get lastPaymentMode; String? get sheetSpreadsheetId; DateTime? get sheetLastSyncedAt; bool get sheetAutoSync; bool get sheetWifiOnly;
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileCopyWith<Profile> get copyWith => _$ProfileCopyWithImpl<Profile>(this as Profile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Profile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Profile&&(identical(other.householdId, _this.householdId) || other.householdId == _this.householdId)&&(identical(other.selfSlot, _this.selfSlot) || other.selfSlot == _this.selfSlot)&&(identical(other.nameA, _this.nameA) || other.nameA == _this.nameA)&&(identical(other.nameB, _this.nameB) || other.nameB == _this.nameB)&&(identical(other.supabaseUserId, _this.supabaseUserId) || other.supabaseUserId == _this.supabaseUserId)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.onboarded, _this.onboarded) || other.onboarded == _this.onboarded)&&(identical(other.faceIdLock, _this.faceIdLock) || other.faceIdLock == _this.faceIdLock)&&(identical(other.reminderEnabled, _this.reminderEnabled) || other.reminderEnabled == _this.reminderEnabled)&&(identical(other.reminderTime, _this.reminderTime) || other.reminderTime == _this.reminderTime)&&(identical(other.reminderSkipIfLogged, _this.reminderSkipIfLogged) || other.reminderSkipIfLogged == _this.reminderSkipIfLogged)&&(identical(other.lastPaymentMode, _this.lastPaymentMode) || other.lastPaymentMode == _this.lastPaymentMode)&&(identical(other.sheetSpreadsheetId, _this.sheetSpreadsheetId) || other.sheetSpreadsheetId == _this.sheetSpreadsheetId)&&(identical(other.sheetLastSyncedAt, _this.sheetLastSyncedAt) || other.sheetLastSyncedAt == _this.sheetLastSyncedAt)&&(identical(other.sheetAutoSync, _this.sheetAutoSync) || other.sheetAutoSync == _this.sheetAutoSync)&&(identical(other.sheetWifiOnly, _this.sheetWifiOnly) || other.sheetWifiOnly == _this.sheetWifiOnly));
}


@override
int get hashCode {
  final _this = this as Profile;
  return Object.hash(runtimeType,_this.householdId,_this.selfSlot,_this.nameA,_this.nameB,_this.supabaseUserId,_this.email,_this.onboarded,_this.faceIdLock,_this.reminderEnabled,_this.reminderTime,_this.reminderSkipIfLogged,_this.lastPaymentMode,_this.sheetSpreadsheetId,_this.sheetLastSyncedAt,_this.sheetAutoSync,_this.sheetWifiOnly);
}

@override
String toString() {
  final _this = this as Profile;
  return 'Profile(householdId: ${_this.householdId}, selfSlot: ${_this.selfSlot}, nameA: ${_this.nameA}, nameB: ${_this.nameB}, supabaseUserId: ${_this.supabaseUserId}, email: ${_this.email}, onboarded: ${_this.onboarded}, faceIdLock: ${_this.faceIdLock}, reminderEnabled: ${_this.reminderEnabled}, reminderTime: ${_this.reminderTime}, reminderSkipIfLogged: ${_this.reminderSkipIfLogged}, lastPaymentMode: ${_this.lastPaymentMode}, sheetSpreadsheetId: ${_this.sheetSpreadsheetId}, sheetLastSyncedAt: ${_this.sheetLastSyncedAt}, sheetAutoSync: ${_this.sheetAutoSync}, sheetWifiOnly: ${_this.sheetWifiOnly})';
}


}

/// @nodoc
abstract mixin class $ProfileCopyWith<$Res>  {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) _then) = _$ProfileCopyWithImpl;
@useResult
$Res call({
 String householdId, String selfSlot, String nameA, String nameB, String? supabaseUserId, String? email, bool onboarded, bool faceIdLock, bool reminderEnabled, String reminderTime, bool reminderSkipIfLogged, String lastPaymentMode, String? sheetSpreadsheetId, DateTime? sheetLastSyncedAt, bool sheetAutoSync, bool sheetWifiOnly
});




}
/// @nodoc
class _$ProfileCopyWithImpl<$Res>
    implements $ProfileCopyWith<$Res> {
  _$ProfileCopyWithImpl(this._self, this._then);

  final Profile _self;
  final $Res Function(Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? householdId = null,Object? selfSlot = null,Object? nameA = null,Object? nameB = null,Object? supabaseUserId = freezed,Object? email = freezed,Object? onboarded = null,Object? faceIdLock = null,Object? reminderEnabled = null,Object? reminderTime = null,Object? reminderSkipIfLogged = null,Object? lastPaymentMode = null,Object? sheetSpreadsheetId = freezed,Object? sheetLastSyncedAt = freezed,Object? sheetAutoSync = null,Object? sheetWifiOnly = null,}) {
  return _then(Profile(
householdId: null == householdId ? _self.householdId : householdId // ignore: cast_nullable_to_non_nullable
as String,selfSlot: null == selfSlot ? _self.selfSlot : selfSlot // ignore: cast_nullable_to_non_nullable
as String,nameA: null == nameA ? _self.nameA : nameA // ignore: cast_nullable_to_non_nullable
as String,nameB: null == nameB ? _self.nameB : nameB // ignore: cast_nullable_to_non_nullable
as String,supabaseUserId: freezed == supabaseUserId ? _self.supabaseUserId : supabaseUserId // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,onboarded: null == onboarded ? _self.onboarded : onboarded // ignore: cast_nullable_to_non_nullable
as bool,faceIdLock: null == faceIdLock ? _self.faceIdLock : faceIdLock // ignore: cast_nullable_to_non_nullable
as bool,reminderEnabled: null == reminderEnabled ? _self.reminderEnabled : reminderEnabled // ignore: cast_nullable_to_non_nullable
as bool,reminderTime: null == reminderTime ? _self.reminderTime : reminderTime // ignore: cast_nullable_to_non_nullable
as String,reminderSkipIfLogged: null == reminderSkipIfLogged ? _self.reminderSkipIfLogged : reminderSkipIfLogged // ignore: cast_nullable_to_non_nullable
as bool,lastPaymentMode: null == lastPaymentMode ? _self.lastPaymentMode : lastPaymentMode // ignore: cast_nullable_to_non_nullable
as String,sheetSpreadsheetId: freezed == sheetSpreadsheetId ? _self.sheetSpreadsheetId : sheetSpreadsheetId // ignore: cast_nullable_to_non_nullable
as String?,sheetLastSyncedAt: freezed == sheetLastSyncedAt ? _self.sheetLastSyncedAt : sheetLastSyncedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,sheetAutoSync: null == sheetAutoSync ? _self.sheetAutoSync : sheetAutoSync // ignore: cast_nullable_to_non_nullable
as bool,sheetWifiOnly: null == sheetWifiOnly ? _self.sheetWifiOnly : sheetWifiOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Profile].
extension ProfilePatterns on Profile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Profile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Profile value)  $default,){
final _that = this;
switch (_that) {
case _Profile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Profile value)?  $default,){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String householdId,  String selfSlot,  String nameA,  String nameB,  String? supabaseUserId,  String? email,  bool onboarded,  bool faceIdLock,  bool reminderEnabled,  String reminderTime,  bool reminderSkipIfLogged,  String lastPaymentMode,  String? sheetSpreadsheetId,  DateTime? sheetLastSyncedAt,  bool sheetAutoSync,  bool sheetWifiOnly)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.householdId,_that.selfSlot,_that.nameA,_that.nameB,_that.supabaseUserId,_that.email,_that.onboarded,_that.faceIdLock,_that.reminderEnabled,_that.reminderTime,_that.reminderSkipIfLogged,_that.lastPaymentMode,_that.sheetSpreadsheetId,_that.sheetLastSyncedAt,_that.sheetAutoSync,_that.sheetWifiOnly);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String householdId,  String selfSlot,  String nameA,  String nameB,  String? supabaseUserId,  String? email,  bool onboarded,  bool faceIdLock,  bool reminderEnabled,  String reminderTime,  bool reminderSkipIfLogged,  String lastPaymentMode,  String? sheetSpreadsheetId,  DateTime? sheetLastSyncedAt,  bool sheetAutoSync,  bool sheetWifiOnly)  $default,) {final _that = this;
switch (_that) {
case _Profile():
return $default(_that.householdId,_that.selfSlot,_that.nameA,_that.nameB,_that.supabaseUserId,_that.email,_that.onboarded,_that.faceIdLock,_that.reminderEnabled,_that.reminderTime,_that.reminderSkipIfLogged,_that.lastPaymentMode,_that.sheetSpreadsheetId,_that.sheetLastSyncedAt,_that.sheetAutoSync,_that.sheetWifiOnly);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String householdId,  String selfSlot,  String nameA,  String nameB,  String? supabaseUserId,  String? email,  bool onboarded,  bool faceIdLock,  bool reminderEnabled,  String reminderTime,  bool reminderSkipIfLogged,  String lastPaymentMode,  String? sheetSpreadsheetId,  DateTime? sheetLastSyncedAt,  bool sheetAutoSync,  bool sheetWifiOnly)?  $default,) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.householdId,_that.selfSlot,_that.nameA,_that.nameB,_that.supabaseUserId,_that.email,_that.onboarded,_that.faceIdLock,_that.reminderEnabled,_that.reminderTime,_that.reminderSkipIfLogged,_that.lastPaymentMode,_that.sheetSpreadsheetId,_that.sheetLastSyncedAt,_that.sheetAutoSync,_that.sheetWifiOnly);case _:
  return null;

}
}

}

/// @nodoc


class _Profile implements Profile {
  const _Profile({required this.householdId, this.selfSlot = 'A', this.nameA = '', this.nameB = '', this.supabaseUserId, this.email, this.onboarded = false, this.faceIdLock = true, this.reminderEnabled = true, this.reminderTime = '21:00', this.reminderSkipIfLogged = true, this.lastPaymentMode = 'UPI', this.sheetSpreadsheetId, this.sheetLastSyncedAt, this.sheetAutoSync = true, this.sheetWifiOnly = false});
  

@override final  String householdId;
@override@JsonKey() final  String selfSlot;
@override@JsonKey() final  String nameA;
@override@JsonKey() final  String nameB;
@override final  String? supabaseUserId;
@override final  String? email;
@override@JsonKey() final  bool onboarded;
@override@JsonKey() final  bool faceIdLock;
@override@JsonKey() final  bool reminderEnabled;
@override@JsonKey() final  String reminderTime;
@override@JsonKey() final  bool reminderSkipIfLogged;
@override@JsonKey() final  String lastPaymentMode;
@override final  String? sheetSpreadsheetId;
@override final  DateTime? sheetLastSyncedAt;
@override@JsonKey() final  bool sheetAutoSync;
@override@JsonKey() final  bool sheetWifiOnly;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileCopyWith<_Profile> get copyWith => __$ProfileCopyWithImpl<_Profile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Profile&&(identical(other.householdId, householdId) || other.householdId == householdId)&&(identical(other.selfSlot, selfSlot) || other.selfSlot == selfSlot)&&(identical(other.nameA, nameA) || other.nameA == nameA)&&(identical(other.nameB, nameB) || other.nameB == nameB)&&(identical(other.supabaseUserId, supabaseUserId) || other.supabaseUserId == supabaseUserId)&&(identical(other.email, email) || other.email == email)&&(identical(other.onboarded, onboarded) || other.onboarded == onboarded)&&(identical(other.faceIdLock, faceIdLock) || other.faceIdLock == faceIdLock)&&(identical(other.reminderEnabled, reminderEnabled) || other.reminderEnabled == reminderEnabled)&&(identical(other.reminderTime, reminderTime) || other.reminderTime == reminderTime)&&(identical(other.reminderSkipIfLogged, reminderSkipIfLogged) || other.reminderSkipIfLogged == reminderSkipIfLogged)&&(identical(other.lastPaymentMode, lastPaymentMode) || other.lastPaymentMode == lastPaymentMode)&&(identical(other.sheetSpreadsheetId, sheetSpreadsheetId) || other.sheetSpreadsheetId == sheetSpreadsheetId)&&(identical(other.sheetLastSyncedAt, sheetLastSyncedAt) || other.sheetLastSyncedAt == sheetLastSyncedAt)&&(identical(other.sheetAutoSync, sheetAutoSync) || other.sheetAutoSync == sheetAutoSync)&&(identical(other.sheetWifiOnly, sheetWifiOnly) || other.sheetWifiOnly == sheetWifiOnly));
}


@override
int get hashCode {
    return Object.hash(runtimeType,householdId,selfSlot,nameA,nameB,supabaseUserId,email,onboarded,faceIdLock,reminderEnabled,reminderTime,reminderSkipIfLogged,lastPaymentMode,sheetSpreadsheetId,sheetLastSyncedAt,sheetAutoSync,sheetWifiOnly);
}

@override
String toString() {
    return 'Profile(householdId: $householdId, selfSlot: $selfSlot, nameA: $nameA, nameB: $nameB, supabaseUserId: $supabaseUserId, email: $email, onboarded: $onboarded, faceIdLock: $faceIdLock, reminderEnabled: $reminderEnabled, reminderTime: $reminderTime, reminderSkipIfLogged: $reminderSkipIfLogged, lastPaymentMode: $lastPaymentMode, sheetSpreadsheetId: $sheetSpreadsheetId, sheetLastSyncedAt: $sheetLastSyncedAt, sheetAutoSync: $sheetAutoSync, sheetWifiOnly: $sheetWifiOnly)';
}


}

/// @nodoc
abstract mixin class _$ProfileCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$ProfileCopyWith(_Profile value, $Res Function(_Profile) _then) = __$ProfileCopyWithImpl;
@override @useResult
$Res call({
 String householdId, String selfSlot, String nameA, String nameB, String? supabaseUserId, String? email, bool onboarded, bool faceIdLock, bool reminderEnabled, String reminderTime, bool reminderSkipIfLogged, String lastPaymentMode, String? sheetSpreadsheetId, DateTime? sheetLastSyncedAt, bool sheetAutoSync, bool sheetWifiOnly
});




}
/// @nodoc
class __$ProfileCopyWithImpl<$Res>
    implements _$ProfileCopyWith<$Res> {
  __$ProfileCopyWithImpl(this._self, this._then);

  final _Profile _self;
  final $Res Function(_Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? householdId = null,Object? selfSlot = null,Object? nameA = null,Object? nameB = null,Object? supabaseUserId = freezed,Object? email = freezed,Object? onboarded = null,Object? faceIdLock = null,Object? reminderEnabled = null,Object? reminderTime = null,Object? reminderSkipIfLogged = null,Object? lastPaymentMode = null,Object? sheetSpreadsheetId = freezed,Object? sheetLastSyncedAt = freezed,Object? sheetAutoSync = null,Object? sheetWifiOnly = null,}) {
  return _then(_Profile(
householdId: null == householdId ? _self.householdId : householdId // ignore: cast_nullable_to_non_nullable
as String,selfSlot: null == selfSlot ? _self.selfSlot : selfSlot // ignore: cast_nullable_to_non_nullable
as String,nameA: null == nameA ? _self.nameA : nameA // ignore: cast_nullable_to_non_nullable
as String,nameB: null == nameB ? _self.nameB : nameB // ignore: cast_nullable_to_non_nullable
as String,supabaseUserId: freezed == supabaseUserId ? _self.supabaseUserId : supabaseUserId // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,onboarded: null == onboarded ? _self.onboarded : onboarded // ignore: cast_nullable_to_non_nullable
as bool,faceIdLock: null == faceIdLock ? _self.faceIdLock : faceIdLock // ignore: cast_nullable_to_non_nullable
as bool,reminderEnabled: null == reminderEnabled ? _self.reminderEnabled : reminderEnabled // ignore: cast_nullable_to_non_nullable
as bool,reminderTime: null == reminderTime ? _self.reminderTime : reminderTime // ignore: cast_nullable_to_non_nullable
as String,reminderSkipIfLogged: null == reminderSkipIfLogged ? _self.reminderSkipIfLogged : reminderSkipIfLogged // ignore: cast_nullable_to_non_nullable
as bool,lastPaymentMode: null == lastPaymentMode ? _self.lastPaymentMode : lastPaymentMode // ignore: cast_nullable_to_non_nullable
as String,sheetSpreadsheetId: freezed == sheetSpreadsheetId ? _self.sheetSpreadsheetId : sheetSpreadsheetId // ignore: cast_nullable_to_non_nullable
as String?,sheetLastSyncedAt: freezed == sheetLastSyncedAt ? _self.sheetLastSyncedAt : sheetLastSyncedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,sheetAutoSync: null == sheetAutoSync ? _self.sheetAutoSync : sheetAutoSync // ignore: cast_nullable_to_non_nullable
as bool,sheetWifiOnly: null == sheetWifiOnly ? _self.sheetWifiOnly : sheetWifiOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
