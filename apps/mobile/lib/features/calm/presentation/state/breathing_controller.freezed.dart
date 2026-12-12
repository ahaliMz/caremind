// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'breathing_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BreathingState {

 bool get running; BreathPhase? get phase;/// 1-based round while running.
 int get cycle; int get secondsLeft; bool get finished;/// Speak each step aloud.
 bool get voice;
/// Create a copy of BreathingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BreathingStateCopyWith<BreathingState> get copyWith => _$BreathingStateCopyWithImpl<BreathingState>(this as BreathingState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BreathingState&&(identical(other.running, running) || other.running == running)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.cycle, cycle) || other.cycle == cycle)&&(identical(other.secondsLeft, secondsLeft) || other.secondsLeft == secondsLeft)&&(identical(other.finished, finished) || other.finished == finished)&&(identical(other.voice, voice) || other.voice == voice));
}


@override
int get hashCode => Object.hash(runtimeType,running,phase,cycle,secondsLeft,finished,voice);

@override
String toString() {
  return 'BreathingState(running: $running, phase: $phase, cycle: $cycle, secondsLeft: $secondsLeft, finished: $finished, voice: $voice)';
}


}

/// @nodoc
abstract mixin class $BreathingStateCopyWith<$Res>  {
  factory $BreathingStateCopyWith(BreathingState value, $Res Function(BreathingState) _then) = _$BreathingStateCopyWithImpl;
@useResult
$Res call({
 bool running, BreathPhase? phase, int cycle, int secondsLeft, bool finished, bool voice
});




}
/// @nodoc
class _$BreathingStateCopyWithImpl<$Res>
    implements $BreathingStateCopyWith<$Res> {
  _$BreathingStateCopyWithImpl(this._self, this._then);

  final BreathingState _self;
  final $Res Function(BreathingState) _then;

/// Create a copy of BreathingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? running = null,Object? phase = freezed,Object? cycle = null,Object? secondsLeft = null,Object? finished = null,Object? voice = null,}) {
  return _then(_self.copyWith(
running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,phase: freezed == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as BreathPhase?,cycle: null == cycle ? _self.cycle : cycle // ignore: cast_nullable_to_non_nullable
as int,secondsLeft: null == secondsLeft ? _self.secondsLeft : secondsLeft // ignore: cast_nullable_to_non_nullable
as int,finished: null == finished ? _self.finished : finished // ignore: cast_nullable_to_non_nullable
as bool,voice: null == voice ? _self.voice : voice // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BreathingState].
extension BreathingStatePatterns on BreathingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BreathingState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BreathingState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BreathingState value)  $default,){
final _that = this;
switch (_that) {
case _BreathingState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BreathingState value)?  $default,){
final _that = this;
switch (_that) {
case _BreathingState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool running,  BreathPhase? phase,  int cycle,  int secondsLeft,  bool finished,  bool voice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BreathingState() when $default != null:
return $default(_that.running,_that.phase,_that.cycle,_that.secondsLeft,_that.finished,_that.voice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool running,  BreathPhase? phase,  int cycle,  int secondsLeft,  bool finished,  bool voice)  $default,) {final _that = this;
switch (_that) {
case _BreathingState():
return $default(_that.running,_that.phase,_that.cycle,_that.secondsLeft,_that.finished,_that.voice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool running,  BreathPhase? phase,  int cycle,  int secondsLeft,  bool finished,  bool voice)?  $default,) {final _that = this;
switch (_that) {
case _BreathingState() when $default != null:
return $default(_that.running,_that.phase,_that.cycle,_that.secondsLeft,_that.finished,_that.voice);case _:
  return null;

}
}

}

/// @nodoc


class _BreathingState implements BreathingState {
  const _BreathingState({this.running = false, this.phase, this.cycle = 0, this.secondsLeft = 0, this.finished = false, this.voice = true});
  

@override@JsonKey() final  bool running;
@override final  BreathPhase? phase;
/// 1-based round while running.
@override@JsonKey() final  int cycle;
@override@JsonKey() final  int secondsLeft;
@override@JsonKey() final  bool finished;
/// Speak each step aloud.
@override@JsonKey() final  bool voice;

/// Create a copy of BreathingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BreathingStateCopyWith<_BreathingState> get copyWith => __$BreathingStateCopyWithImpl<_BreathingState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BreathingState&&(identical(other.running, running) || other.running == running)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.cycle, cycle) || other.cycle == cycle)&&(identical(other.secondsLeft, secondsLeft) || other.secondsLeft == secondsLeft)&&(identical(other.finished, finished) || other.finished == finished)&&(identical(other.voice, voice) || other.voice == voice));
}


@override
int get hashCode => Object.hash(runtimeType,running,phase,cycle,secondsLeft,finished,voice);

@override
String toString() {
  return 'BreathingState(running: $running, phase: $phase, cycle: $cycle, secondsLeft: $secondsLeft, finished: $finished, voice: $voice)';
}


}

/// @nodoc
abstract mixin class _$BreathingStateCopyWith<$Res> implements $BreathingStateCopyWith<$Res> {
  factory _$BreathingStateCopyWith(_BreathingState value, $Res Function(_BreathingState) _then) = __$BreathingStateCopyWithImpl;
@override @useResult
$Res call({
 bool running, BreathPhase? phase, int cycle, int secondsLeft, bool finished, bool voice
});




}
/// @nodoc
class __$BreathingStateCopyWithImpl<$Res>
    implements _$BreathingStateCopyWith<$Res> {
  __$BreathingStateCopyWithImpl(this._self, this._then);

  final _BreathingState _self;
  final $Res Function(_BreathingState) _then;

/// Create a copy of BreathingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? running = null,Object? phase = freezed,Object? cycle = null,Object? secondsLeft = null,Object? finished = null,Object? voice = null,}) {
  return _then(_BreathingState(
running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,phase: freezed == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as BreathPhase?,cycle: null == cycle ? _self.cycle : cycle // ignore: cast_nullable_to_non_nullable
as int,secondsLeft: null == secondsLeft ? _self.secondsLeft : secondsLeft // ignore: cast_nullable_to_non_nullable
as int,finished: null == finished ? _self.finished : finished // ignore: cast_nullable_to_non_nullable
as bool,voice: null == voice ? _self.voice : voice // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
