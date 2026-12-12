// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VoiceState {

 bool get listening; double get soundLevel;/// Words heard so far while listening (shown in the composer).
 String get transcript;/// The message being read aloud, if any.
 String? get speakingMessageId;/// Answers are read aloud as they arrive.
 bool get readAloud;/// Conversation mode: after an answer is read aloud the mic opens again.
 bool get handsFree; VoiceNotice? get notice;
/// Create a copy of VoiceState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceStateCopyWith<VoiceState> get copyWith => _$VoiceStateCopyWithImpl<VoiceState>(this as VoiceState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceState&&(identical(other.listening, listening) || other.listening == listening)&&(identical(other.soundLevel, soundLevel) || other.soundLevel == soundLevel)&&(identical(other.transcript, transcript) || other.transcript == transcript)&&(identical(other.speakingMessageId, speakingMessageId) || other.speakingMessageId == speakingMessageId)&&(identical(other.readAloud, readAloud) || other.readAloud == readAloud)&&(identical(other.handsFree, handsFree) || other.handsFree == handsFree)&&(identical(other.notice, notice) || other.notice == notice));
}


@override
int get hashCode => Object.hash(runtimeType,listening,soundLevel,transcript,speakingMessageId,readAloud,handsFree,notice);

@override
String toString() {
  return 'VoiceState(listening: $listening, soundLevel: $soundLevel, transcript: $transcript, speakingMessageId: $speakingMessageId, readAloud: $readAloud, handsFree: $handsFree, notice: $notice)';
}


}

/// @nodoc
abstract mixin class $VoiceStateCopyWith<$Res>  {
  factory $VoiceStateCopyWith(VoiceState value, $Res Function(VoiceState) _then) = _$VoiceStateCopyWithImpl;
@useResult
$Res call({
 bool listening, double soundLevel, String transcript, String? speakingMessageId, bool readAloud, bool handsFree, VoiceNotice? notice
});




}
/// @nodoc
class _$VoiceStateCopyWithImpl<$Res>
    implements $VoiceStateCopyWith<$Res> {
  _$VoiceStateCopyWithImpl(this._self, this._then);

  final VoiceState _self;
  final $Res Function(VoiceState) _then;

/// Create a copy of VoiceState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? listening = null,Object? soundLevel = null,Object? transcript = null,Object? speakingMessageId = freezed,Object? readAloud = null,Object? handsFree = null,Object? notice = freezed,}) {
  return _then(_self.copyWith(
listening: null == listening ? _self.listening : listening // ignore: cast_nullable_to_non_nullable
as bool,soundLevel: null == soundLevel ? _self.soundLevel : soundLevel // ignore: cast_nullable_to_non_nullable
as double,transcript: null == transcript ? _self.transcript : transcript // ignore: cast_nullable_to_non_nullable
as String,speakingMessageId: freezed == speakingMessageId ? _self.speakingMessageId : speakingMessageId // ignore: cast_nullable_to_non_nullable
as String?,readAloud: null == readAloud ? _self.readAloud : readAloud // ignore: cast_nullable_to_non_nullable
as bool,handsFree: null == handsFree ? _self.handsFree : handsFree // ignore: cast_nullable_to_non_nullable
as bool,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as VoiceNotice?,
  ));
}

}


/// Adds pattern-matching-related methods to [VoiceState].
extension VoiceStatePatterns on VoiceState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VoiceState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoiceState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VoiceState value)  $default,){
final _that = this;
switch (_that) {
case _VoiceState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VoiceState value)?  $default,){
final _that = this;
switch (_that) {
case _VoiceState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool listening,  double soundLevel,  String transcript,  String? speakingMessageId,  bool readAloud,  bool handsFree,  VoiceNotice? notice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoiceState() when $default != null:
return $default(_that.listening,_that.soundLevel,_that.transcript,_that.speakingMessageId,_that.readAloud,_that.handsFree,_that.notice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool listening,  double soundLevel,  String transcript,  String? speakingMessageId,  bool readAloud,  bool handsFree,  VoiceNotice? notice)  $default,) {final _that = this;
switch (_that) {
case _VoiceState():
return $default(_that.listening,_that.soundLevel,_that.transcript,_that.speakingMessageId,_that.readAloud,_that.handsFree,_that.notice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool listening,  double soundLevel,  String transcript,  String? speakingMessageId,  bool readAloud,  bool handsFree,  VoiceNotice? notice)?  $default,) {final _that = this;
switch (_that) {
case _VoiceState() when $default != null:
return $default(_that.listening,_that.soundLevel,_that.transcript,_that.speakingMessageId,_that.readAloud,_that.handsFree,_that.notice);case _:
  return null;

}
}

}

/// @nodoc


class _VoiceState implements VoiceState {
  const _VoiceState({this.listening = false, this.soundLevel = 0, this.transcript = '', this.speakingMessageId, this.readAloud = true, this.handsFree = false, this.notice});
  

@override@JsonKey() final  bool listening;
@override@JsonKey() final  double soundLevel;
/// Words heard so far while listening (shown in the composer).
@override@JsonKey() final  String transcript;
/// The message being read aloud, if any.
@override final  String? speakingMessageId;
/// Answers are read aloud as they arrive.
@override@JsonKey() final  bool readAloud;
/// Conversation mode: after an answer is read aloud the mic opens again.
@override@JsonKey() final  bool handsFree;
@override final  VoiceNotice? notice;

/// Create a copy of VoiceState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceStateCopyWith<_VoiceState> get copyWith => __$VoiceStateCopyWithImpl<_VoiceState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceState&&(identical(other.listening, listening) || other.listening == listening)&&(identical(other.soundLevel, soundLevel) || other.soundLevel == soundLevel)&&(identical(other.transcript, transcript) || other.transcript == transcript)&&(identical(other.speakingMessageId, speakingMessageId) || other.speakingMessageId == speakingMessageId)&&(identical(other.readAloud, readAloud) || other.readAloud == readAloud)&&(identical(other.handsFree, handsFree) || other.handsFree == handsFree)&&(identical(other.notice, notice) || other.notice == notice));
}


@override
int get hashCode => Object.hash(runtimeType,listening,soundLevel,transcript,speakingMessageId,readAloud,handsFree,notice);

@override
String toString() {
  return 'VoiceState(listening: $listening, soundLevel: $soundLevel, transcript: $transcript, speakingMessageId: $speakingMessageId, readAloud: $readAloud, handsFree: $handsFree, notice: $notice)';
}


}

/// @nodoc
abstract mixin class _$VoiceStateCopyWith<$Res> implements $VoiceStateCopyWith<$Res> {
  factory _$VoiceStateCopyWith(_VoiceState value, $Res Function(_VoiceState) _then) = __$VoiceStateCopyWithImpl;
@override @useResult
$Res call({
 bool listening, double soundLevel, String transcript, String? speakingMessageId, bool readAloud, bool handsFree, VoiceNotice? notice
});




}
/// @nodoc
class __$VoiceStateCopyWithImpl<$Res>
    implements _$VoiceStateCopyWith<$Res> {
  __$VoiceStateCopyWithImpl(this._self, this._then);

  final _VoiceState _self;
  final $Res Function(_VoiceState) _then;

/// Create a copy of VoiceState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? listening = null,Object? soundLevel = null,Object? transcript = null,Object? speakingMessageId = freezed,Object? readAloud = null,Object? handsFree = null,Object? notice = freezed,}) {
  return _then(_VoiceState(
listening: null == listening ? _self.listening : listening // ignore: cast_nullable_to_non_nullable
as bool,soundLevel: null == soundLevel ? _self.soundLevel : soundLevel // ignore: cast_nullable_to_non_nullable
as double,transcript: null == transcript ? _self.transcript : transcript // ignore: cast_nullable_to_non_nullable
as String,speakingMessageId: freezed == speakingMessageId ? _self.speakingMessageId : speakingMessageId // ignore: cast_nullable_to_non_nullable
as String?,readAloud: null == readAloud ? _self.readAloud : readAloud // ignore: cast_nullable_to_non_nullable
as bool,handsFree: null == handsFree ? _self.handsFree : handsFree // ignore: cast_nullable_to_non_nullable
as bool,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as VoiceNotice?,
  ));
}


}

// dart format on
