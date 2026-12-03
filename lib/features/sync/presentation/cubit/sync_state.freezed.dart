// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SyncState()';
}


}

/// @nodoc
class $SyncStateCopyWith<$Res>  {
$SyncStateCopyWith(SyncState _, $Res Function(SyncState) __);
}


/// Adds pattern-matching-related methods to [SyncState].
extension SyncStatePatterns on SyncState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SyncIdle value)?  idle,TResult Function( SyncSyncing value)?  syncing,TResult Function( SyncOk value)?  ok,TResult Function( SyncOffline value)?  offline,TResult Function( SyncAuthExpired value)?  authExpired,TResult Function( SyncStuck value)?  stuck,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SyncIdle() when idle != null:
return idle(_that);case SyncSyncing() when syncing != null:
return syncing(_that);case SyncOk() when ok != null:
return ok(_that);case SyncOffline() when offline != null:
return offline(_that);case SyncAuthExpired() when authExpired != null:
return authExpired(_that);case SyncStuck() when stuck != null:
return stuck(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SyncIdle value)  idle,required TResult Function( SyncSyncing value)  syncing,required TResult Function( SyncOk value)  ok,required TResult Function( SyncOffline value)  offline,required TResult Function( SyncAuthExpired value)  authExpired,required TResult Function( SyncStuck value)  stuck,}){
final _that = this;
switch (_that) {
case SyncIdle():
return idle(_that);case SyncSyncing():
return syncing(_that);case SyncOk():
return ok(_that);case SyncOffline():
return offline(_that);case SyncAuthExpired():
return authExpired(_that);case SyncStuck():
return stuck(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SyncIdle value)?  idle,TResult? Function( SyncSyncing value)?  syncing,TResult? Function( SyncOk value)?  ok,TResult? Function( SyncOffline value)?  offline,TResult? Function( SyncAuthExpired value)?  authExpired,TResult? Function( SyncStuck value)?  stuck,}){
final _that = this;
switch (_that) {
case SyncIdle() when idle != null:
return idle(_that);case SyncSyncing() when syncing != null:
return syncing(_that);case SyncOk() when ok != null:
return ok(_that);case SyncOffline() when offline != null:
return offline(_that);case SyncAuthExpired() when authExpired != null:
return authExpired(_that);case SyncStuck() when stuck != null:
return stuck(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function( DateTime? lastSyncedAt)?  syncing,TResult Function( DateTime lastSyncedAt)?  ok,TResult Function( DateTime? lastSyncedAt)?  offline,TResult Function()?  authExpired,TResult Function( int count,  String oldestError)?  stuck,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SyncIdle() when idle != null:
return idle();case SyncSyncing() when syncing != null:
return syncing(_that.lastSyncedAt);case SyncOk() when ok != null:
return ok(_that.lastSyncedAt);case SyncOffline() when offline != null:
return offline(_that.lastSyncedAt);case SyncAuthExpired() when authExpired != null:
return authExpired();case SyncStuck() when stuck != null:
return stuck(_that.count,_that.oldestError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function( DateTime? lastSyncedAt)  syncing,required TResult Function( DateTime lastSyncedAt)  ok,required TResult Function( DateTime? lastSyncedAt)  offline,required TResult Function()  authExpired,required TResult Function( int count,  String oldestError)  stuck,}) {final _that = this;
switch (_that) {
case SyncIdle():
return idle();case SyncSyncing():
return syncing(_that.lastSyncedAt);case SyncOk():
return ok(_that.lastSyncedAt);case SyncOffline():
return offline(_that.lastSyncedAt);case SyncAuthExpired():
return authExpired();case SyncStuck():
return stuck(_that.count,_that.oldestError);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function( DateTime? lastSyncedAt)?  syncing,TResult? Function( DateTime lastSyncedAt)?  ok,TResult? Function( DateTime? lastSyncedAt)?  offline,TResult? Function()?  authExpired,TResult? Function( int count,  String oldestError)?  stuck,}) {final _that = this;
switch (_that) {
case SyncIdle() when idle != null:
return idle();case SyncSyncing() when syncing != null:
return syncing(_that.lastSyncedAt);case SyncOk() when ok != null:
return ok(_that.lastSyncedAt);case SyncOffline() when offline != null:
return offline(_that.lastSyncedAt);case SyncAuthExpired() when authExpired != null:
return authExpired();case SyncStuck() when stuck != null:
return stuck(_that.count,_that.oldestError);case _:
  return null;

}
}

}

/// @nodoc


class SyncIdle implements SyncState {
  const SyncIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SyncState.idle()';
}


}




/// @nodoc


class SyncSyncing implements SyncState {
  const SyncSyncing({this.lastSyncedAt});
  

 final  DateTime? lastSyncedAt;

/// Create a copy of SyncState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncSyncingCopyWith<SyncSyncing> get copyWith => _$SyncSyncingCopyWithImpl<SyncSyncing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncSyncing&&(identical(other.lastSyncedAt, lastSyncedAt) || other.lastSyncedAt == lastSyncedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,lastSyncedAt);
}

@override
String toString() {
    return 'SyncState.syncing(lastSyncedAt: $lastSyncedAt)';
}


}

/// @nodoc
abstract mixin class $SyncSyncingCopyWith<$Res> implements $SyncStateCopyWith<$Res> {
  factory $SyncSyncingCopyWith(SyncSyncing value, $Res Function(SyncSyncing) _then) = _$SyncSyncingCopyWithImpl;
@useResult
$Res call({
 DateTime? lastSyncedAt
});




}
/// @nodoc
class _$SyncSyncingCopyWithImpl<$Res>
    implements $SyncSyncingCopyWith<$Res> {
  _$SyncSyncingCopyWithImpl(this._self, this._then);

  final SyncSyncing _self;
  final $Res Function(SyncSyncing) _then;

/// Create a copy of SyncState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? lastSyncedAt = freezed,}) {
  return _then(SyncSyncing(
lastSyncedAt: freezed == lastSyncedAt ? _self.lastSyncedAt : lastSyncedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc


class SyncOk implements SyncState {
  const SyncOk({required this.lastSyncedAt});
  

 final  DateTime lastSyncedAt;

/// Create a copy of SyncState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncOkCopyWith<SyncOk> get copyWith => _$SyncOkCopyWithImpl<SyncOk>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncOk&&(identical(other.lastSyncedAt, lastSyncedAt) || other.lastSyncedAt == lastSyncedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,lastSyncedAt);
}

@override
String toString() {
    return 'SyncState.ok(lastSyncedAt: $lastSyncedAt)';
}


}

/// @nodoc
abstract mixin class $SyncOkCopyWith<$Res> implements $SyncStateCopyWith<$Res> {
  factory $SyncOkCopyWith(SyncOk value, $Res Function(SyncOk) _then) = _$SyncOkCopyWithImpl;
@useResult
$Res call({
 DateTime lastSyncedAt
});




}
/// @nodoc
class _$SyncOkCopyWithImpl<$Res>
    implements $SyncOkCopyWith<$Res> {
  _$SyncOkCopyWithImpl(this._self, this._then);

  final SyncOk _self;
  final $Res Function(SyncOk) _then;

/// Create a copy of SyncState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? lastSyncedAt = null,}) {
  return _then(SyncOk(
lastSyncedAt: null == lastSyncedAt ? _self.lastSyncedAt : lastSyncedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class SyncOffline implements SyncState {
  const SyncOffline({this.lastSyncedAt});
  

 final  DateTime? lastSyncedAt;

/// Create a copy of SyncState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncOfflineCopyWith<SyncOffline> get copyWith => _$SyncOfflineCopyWithImpl<SyncOffline>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncOffline&&(identical(other.lastSyncedAt, lastSyncedAt) || other.lastSyncedAt == lastSyncedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,lastSyncedAt);
}

@override
String toString() {
    return 'SyncState.offline(lastSyncedAt: $lastSyncedAt)';
}


}

/// @nodoc
abstract mixin class $SyncOfflineCopyWith<$Res> implements $SyncStateCopyWith<$Res> {
  factory $SyncOfflineCopyWith(SyncOffline value, $Res Function(SyncOffline) _then) = _$SyncOfflineCopyWithImpl;
@useResult
$Res call({
 DateTime? lastSyncedAt
});




}
/// @nodoc
class _$SyncOfflineCopyWithImpl<$Res>
    implements $SyncOfflineCopyWith<$Res> {
  _$SyncOfflineCopyWithImpl(this._self, this._then);

  final SyncOffline _self;
  final $Res Function(SyncOffline) _then;

/// Create a copy of SyncState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? lastSyncedAt = freezed,}) {
  return _then(SyncOffline(
lastSyncedAt: freezed == lastSyncedAt ? _self.lastSyncedAt : lastSyncedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc


class SyncAuthExpired implements SyncState {
  const SyncAuthExpired();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncAuthExpired);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SyncState.authExpired()';
}


}




/// @nodoc


class SyncStuck implements SyncState {
  const SyncStuck({required this.count, required this.oldestError});
  

 final  int count;
 final  String oldestError;

/// Create a copy of SyncState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncStuckCopyWith<SyncStuck> get copyWith => _$SyncStuckCopyWithImpl<SyncStuck>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncStuck&&(identical(other.count, count) || other.count == count)&&(identical(other.oldestError, oldestError) || other.oldestError == oldestError));
}


@override
int get hashCode {
    return Object.hash(runtimeType,count,oldestError);
}

@override
String toString() {
    return 'SyncState.stuck(count: $count, oldestError: $oldestError)';
}


}

/// @nodoc
abstract mixin class $SyncStuckCopyWith<$Res> implements $SyncStateCopyWith<$Res> {
  factory $SyncStuckCopyWith(SyncStuck value, $Res Function(SyncStuck) _then) = _$SyncStuckCopyWithImpl;
@useResult
$Res call({
 int count, String oldestError
});




}
/// @nodoc
class _$SyncStuckCopyWithImpl<$Res>
    implements $SyncStuckCopyWith<$Res> {
  _$SyncStuckCopyWithImpl(this._self, this._then);

  final SyncStuck _self;
  final $Res Function(SyncStuck) _then;

/// Create a copy of SyncState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? count = null,Object? oldestError = null,}) {
  return _then(SyncStuck(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,oldestError: null == oldestError ? _self.oldestError : oldestError // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
