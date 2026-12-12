// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mood_card_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MoodCardState {

 TodayMood? get today; bool get loadFailed;/// The person tapped "Change" after answering.
 bool get changing;/// The answer being saved (its button shows a loader; the others wait).
 Mood? get submitting; MoodCheckInResult? get result; Failure? get submitError;
/// Create a copy of MoodCardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoodCardStateCopyWith<MoodCardState> get copyWith => _$MoodCardStateCopyWithImpl<MoodCardState>(this as MoodCardState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoodCardState&&(identical(other.today, today) || other.today == today)&&(identical(other.loadFailed, loadFailed) || other.loadFailed == loadFailed)&&(identical(other.changing, changing) || other.changing == changing)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.result, result) || other.result == result)&&(identical(other.submitError, submitError) || other.submitError == submitError));
}


@override
int get hashCode => Object.hash(runtimeType,today,loadFailed,changing,submitting,result,submitError);

@override
String toString() {
  return 'MoodCardState(today: $today, loadFailed: $loadFailed, changing: $changing, submitting: $submitting, result: $result, submitError: $submitError)';
}


}

/// @nodoc
abstract mixin class $MoodCardStateCopyWith<$Res>  {
  factory $MoodCardStateCopyWith(MoodCardState value, $Res Function(MoodCardState) _then) = _$MoodCardStateCopyWithImpl;
@useResult
$Res call({
 TodayMood? today, bool loadFailed, bool changing, Mood? submitting, MoodCheckInResult? result, Failure? submitError
});


$TodayMoodCopyWith<$Res>? get today;$MoodCheckInResultCopyWith<$Res>? get result;

}
/// @nodoc
class _$MoodCardStateCopyWithImpl<$Res>
    implements $MoodCardStateCopyWith<$Res> {
  _$MoodCardStateCopyWithImpl(this._self, this._then);

  final MoodCardState _self;
  final $Res Function(MoodCardState) _then;

/// Create a copy of MoodCardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? today = freezed,Object? loadFailed = null,Object? changing = null,Object? submitting = freezed,Object? result = freezed,Object? submitError = freezed,}) {
  return _then(_self.copyWith(
today: freezed == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as TodayMood?,loadFailed: null == loadFailed ? _self.loadFailed : loadFailed // ignore: cast_nullable_to_non_nullable
as bool,changing: null == changing ? _self.changing : changing // ignore: cast_nullable_to_non_nullable
as bool,submitting: freezed == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as Mood?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as MoodCheckInResult?,submitError: freezed == submitError ? _self.submitError : submitError // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of MoodCardState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TodayMoodCopyWith<$Res>? get today {
    if (_self.today == null) {
    return null;
  }

  return $TodayMoodCopyWith<$Res>(_self.today!, (value) {
    return _then(_self.copyWith(today: value));
  });
}/// Create a copy of MoodCardState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoodCheckInResultCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $MoodCheckInResultCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}
}


/// Adds pattern-matching-related methods to [MoodCardState].
extension MoodCardStatePatterns on MoodCardState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoodCardState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoodCardState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoodCardState value)  $default,){
final _that = this;
switch (_that) {
case _MoodCardState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoodCardState value)?  $default,){
final _that = this;
switch (_that) {
case _MoodCardState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TodayMood? today,  bool loadFailed,  bool changing,  Mood? submitting,  MoodCheckInResult? result,  Failure? submitError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoodCardState() when $default != null:
return $default(_that.today,_that.loadFailed,_that.changing,_that.submitting,_that.result,_that.submitError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TodayMood? today,  bool loadFailed,  bool changing,  Mood? submitting,  MoodCheckInResult? result,  Failure? submitError)  $default,) {final _that = this;
switch (_that) {
case _MoodCardState():
return $default(_that.today,_that.loadFailed,_that.changing,_that.submitting,_that.result,_that.submitError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TodayMood? today,  bool loadFailed,  bool changing,  Mood? submitting,  MoodCheckInResult? result,  Failure? submitError)?  $default,) {final _that = this;
switch (_that) {
case _MoodCardState() when $default != null:
return $default(_that.today,_that.loadFailed,_that.changing,_that.submitting,_that.result,_that.submitError);case _:
  return null;

}
}

}

/// @nodoc


class _MoodCardState extends MoodCardState {
  const _MoodCardState({this.today, this.loadFailed = false, this.changing = false, this.submitting, this.result, this.submitError}): super._();
  

@override final  TodayMood? today;
@override@JsonKey() final  bool loadFailed;
/// The person tapped "Change" after answering.
@override@JsonKey() final  bool changing;
/// The answer being saved (its button shows a loader; the others wait).
@override final  Mood? submitting;
@override final  MoodCheckInResult? result;
@override final  Failure? submitError;

/// Create a copy of MoodCardState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoodCardStateCopyWith<_MoodCardState> get copyWith => __$MoodCardStateCopyWithImpl<_MoodCardState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoodCardState&&(identical(other.today, today) || other.today == today)&&(identical(other.loadFailed, loadFailed) || other.loadFailed == loadFailed)&&(identical(other.changing, changing) || other.changing == changing)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.result, result) || other.result == result)&&(identical(other.submitError, submitError) || other.submitError == submitError));
}


@override
int get hashCode => Object.hash(runtimeType,today,loadFailed,changing,submitting,result,submitError);

@override
String toString() {
  return 'MoodCardState(today: $today, loadFailed: $loadFailed, changing: $changing, submitting: $submitting, result: $result, submitError: $submitError)';
}


}

/// @nodoc
abstract mixin class _$MoodCardStateCopyWith<$Res> implements $MoodCardStateCopyWith<$Res> {
  factory _$MoodCardStateCopyWith(_MoodCardState value, $Res Function(_MoodCardState) _then) = __$MoodCardStateCopyWithImpl;
@override @useResult
$Res call({
 TodayMood? today, bool loadFailed, bool changing, Mood? submitting, MoodCheckInResult? result, Failure? submitError
});


@override $TodayMoodCopyWith<$Res>? get today;@override $MoodCheckInResultCopyWith<$Res>? get result;

}
/// @nodoc
class __$MoodCardStateCopyWithImpl<$Res>
    implements _$MoodCardStateCopyWith<$Res> {
  __$MoodCardStateCopyWithImpl(this._self, this._then);

  final _MoodCardState _self;
  final $Res Function(_MoodCardState) _then;

/// Create a copy of MoodCardState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? today = freezed,Object? loadFailed = null,Object? changing = null,Object? submitting = freezed,Object? result = freezed,Object? submitError = freezed,}) {
  return _then(_MoodCardState(
today: freezed == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as TodayMood?,loadFailed: null == loadFailed ? _self.loadFailed : loadFailed // ignore: cast_nullable_to_non_nullable
as bool,changing: null == changing ? _self.changing : changing // ignore: cast_nullable_to_non_nullable
as bool,submitting: freezed == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as Mood?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as MoodCheckInResult?,submitError: freezed == submitError ? _self.submitError : submitError // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of MoodCardState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TodayMoodCopyWith<$Res>? get today {
    if (_self.today == null) {
    return null;
  }

  return $TodayMoodCopyWith<$Res>(_self.today!, (value) {
    return _then(_self.copyWith(today: value));
  });
}/// Create a copy of MoodCardState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoodCheckInResultCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $MoodCheckInResultCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}
}

// dart format on
