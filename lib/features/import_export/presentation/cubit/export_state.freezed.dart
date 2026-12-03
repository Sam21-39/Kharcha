// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ExportState()';
}


}

/// @nodoc
class $ExportStateCopyWith<$Res>  {
$ExportStateCopyWith(ExportState _, $Res Function(ExportState) __);
}


/// Adds pattern-matching-related methods to [ExportState].
extension ExportStatePatterns on ExportState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ExportIdle value)?  idle,TResult Function( ExportWorking value)?  working,TResult Function( ExportError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ExportIdle() when idle != null:
return idle(_that);case ExportWorking() when working != null:
return working(_that);case ExportError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ExportIdle value)  idle,required TResult Function( ExportWorking value)  working,required TResult Function( ExportError value)  error,}){
final _that = this;
switch (_that) {
case ExportIdle():
return idle(_that);case ExportWorking():
return working(_that);case ExportError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ExportIdle value)?  idle,TResult? Function( ExportWorking value)?  working,TResult? Function( ExportError value)?  error,}){
final _that = this;
switch (_that) {
case ExportIdle() when idle != null:
return idle(_that);case ExportWorking() when working != null:
return working(_that);case ExportError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  working,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ExportIdle() when idle != null:
return idle();case ExportWorking() when working != null:
return working();case ExportError() when error != null:
return error(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  working,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case ExportIdle():
return idle();case ExportWorking():
return working();case ExportError():
return error(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  working,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case ExportIdle() when idle != null:
return idle();case ExportWorking() when working != null:
return working();case ExportError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class ExportIdle implements ExportState {
  const ExportIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ExportState.idle()';
}


}




/// @nodoc


class ExportWorking implements ExportState {
  const ExportWorking();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportWorking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ExportState.working()';
}


}




/// @nodoc


class ExportError implements ExportState {
  const ExportError(this.message);
  

 final  String message;

/// Create a copy of ExportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportErrorCopyWith<ExportError> get copyWith => _$ExportErrorCopyWithImpl<ExportError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'ExportState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $ExportErrorCopyWith<$Res> implements $ExportStateCopyWith<$Res> {
  factory $ExportErrorCopyWith(ExportError value, $Res Function(ExportError) _then) = _$ExportErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$ExportErrorCopyWithImpl<$Res>
    implements $ExportErrorCopyWith<$Res> {
  _$ExportErrorCopyWithImpl(this._self, this._then);

  final ExportError _self;
  final $Res Function(ExportError) _then;

/// Create a copy of ExportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(ExportError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
