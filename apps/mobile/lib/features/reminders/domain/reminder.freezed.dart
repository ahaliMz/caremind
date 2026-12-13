// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reminder.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HealthReminder {

/// Null for a reminder added offline that has not synced yet.
 int? get id; String get title; ClockTime? get time; RepeatType get repeat;/// Null: for every elderly member of the care space.
 int? get elderlyId; String get elderlyName;
/// Create a copy of HealthReminder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HealthReminderCopyWith<HealthReminder> get copyWith => _$HealthReminderCopyWithImpl<HealthReminder>(this as HealthReminder, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HealthReminder&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.time, time) || other.time == time)&&(identical(other.repeat, repeat) || other.repeat == repeat)&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.elderlyName, elderlyName) || other.elderlyName == elderlyName));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,time,repeat,elderlyId,elderlyName);

@override
String toString() {
  return 'HealthReminder(id: $id, title: $title, time: $time, repeat: $repeat, elderlyId: $elderlyId, elderlyName: $elderlyName)';
}


}

/// @nodoc
abstract mixin class $HealthReminderCopyWith<$Res>  {
  factory $HealthReminderCopyWith(HealthReminder value, $Res Function(HealthReminder) _then) = _$HealthReminderCopyWithImpl;
@useResult
$Res call({
 int? id, String title, ClockTime? time, RepeatType repeat, int? elderlyId, String elderlyName
});


$ClockTimeCopyWith<$Res>? get time;

}
/// @nodoc
class _$HealthReminderCopyWithImpl<$Res>
    implements $HealthReminderCopyWith<$Res> {
  _$HealthReminderCopyWithImpl(this._self, this._then);

  final HealthReminder _self;
  final $Res Function(HealthReminder) _then;

/// Create a copy of HealthReminder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? title = null,Object? time = freezed,Object? repeat = null,Object? elderlyId = freezed,Object? elderlyName = null,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as ClockTime?,repeat: null == repeat ? _self.repeat : repeat // ignore: cast_nullable_to_non_nullable
as RepeatType,elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,elderlyName: null == elderlyName ? _self.elderlyName : elderlyName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of HealthReminder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClockTimeCopyWith<$Res>? get time {
    if (_self.time == null) {
    return null;
  }

  return $ClockTimeCopyWith<$Res>(_self.time!, (value) {
    return _then(_self.copyWith(time: value));
  });
}
}


/// Adds pattern-matching-related methods to [HealthReminder].
extension HealthReminderPatterns on HealthReminder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HealthReminder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HealthReminder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HealthReminder value)  $default,){
final _that = this;
switch (_that) {
case _HealthReminder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HealthReminder value)?  $default,){
final _that = this;
switch (_that) {
case _HealthReminder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String title,  ClockTime? time,  RepeatType repeat,  int? elderlyId,  String elderlyName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HealthReminder() when $default != null:
return $default(_that.id,_that.title,_that.time,_that.repeat,_that.elderlyId,_that.elderlyName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String title,  ClockTime? time,  RepeatType repeat,  int? elderlyId,  String elderlyName)  $default,) {final _that = this;
switch (_that) {
case _HealthReminder():
return $default(_that.id,_that.title,_that.time,_that.repeat,_that.elderlyId,_that.elderlyName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String title,  ClockTime? time,  RepeatType repeat,  int? elderlyId,  String elderlyName)?  $default,) {final _that = this;
switch (_that) {
case _HealthReminder() when $default != null:
return $default(_that.id,_that.title,_that.time,_that.repeat,_that.elderlyId,_that.elderlyName);case _:
  return null;

}
}

}

/// @nodoc


class _HealthReminder extends HealthReminder {
  const _HealthReminder({this.id, required this.title, this.time, this.repeat = RepeatType.daily, this.elderlyId, this.elderlyName = ''}): super._();
  

/// Null for a reminder added offline that has not synced yet.
@override final  int? id;
@override final  String title;
@override final  ClockTime? time;
@override@JsonKey() final  RepeatType repeat;
/// Null: for every elderly member of the care space.
@override final  int? elderlyId;
@override@JsonKey() final  String elderlyName;

/// Create a copy of HealthReminder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HealthReminderCopyWith<_HealthReminder> get copyWith => __$HealthReminderCopyWithImpl<_HealthReminder>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HealthReminder&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.time, time) || other.time == time)&&(identical(other.repeat, repeat) || other.repeat == repeat)&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.elderlyName, elderlyName) || other.elderlyName == elderlyName));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,time,repeat,elderlyId,elderlyName);

@override
String toString() {
  return 'HealthReminder(id: $id, title: $title, time: $time, repeat: $repeat, elderlyId: $elderlyId, elderlyName: $elderlyName)';
}


}

/// @nodoc
abstract mixin class _$HealthReminderCopyWith<$Res> implements $HealthReminderCopyWith<$Res> {
  factory _$HealthReminderCopyWith(_HealthReminder value, $Res Function(_HealthReminder) _then) = __$HealthReminderCopyWithImpl;
@override @useResult
$Res call({
 int? id, String title, ClockTime? time, RepeatType repeat, int? elderlyId, String elderlyName
});


@override $ClockTimeCopyWith<$Res>? get time;

}
/// @nodoc
class __$HealthReminderCopyWithImpl<$Res>
    implements _$HealthReminderCopyWith<$Res> {
  __$HealthReminderCopyWithImpl(this._self, this._then);

  final _HealthReminder _self;
  final $Res Function(_HealthReminder) _then;

/// Create a copy of HealthReminder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? title = null,Object? time = freezed,Object? repeat = null,Object? elderlyId = freezed,Object? elderlyName = null,}) {
  return _then(_HealthReminder(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as ClockTime?,repeat: null == repeat ? _self.repeat : repeat // ignore: cast_nullable_to_non_nullable
as RepeatType,elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,elderlyName: null == elderlyName ? _self.elderlyName : elderlyName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of HealthReminder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClockTimeCopyWith<$Res>? get time {
    if (_self.time == null) {
    return null;
  }

  return $ClockTimeCopyWith<$Res>(_self.time!, (value) {
    return _then(_self.copyWith(time: value));
  });
}
}

/// @nodoc
mixin _$ReminderDraft {

/// Who it is for; null for everyone (caregiver) or oneself (elderly).
 int? get elderlyId; String get title; ClockTime get time; RepeatType get repeat;
/// Create a copy of ReminderDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReminderDraftCopyWith<ReminderDraft> get copyWith => _$ReminderDraftCopyWithImpl<ReminderDraft>(this as ReminderDraft, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReminderDraft&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.title, title) || other.title == title)&&(identical(other.time, time) || other.time == time)&&(identical(other.repeat, repeat) || other.repeat == repeat));
}


@override
int get hashCode => Object.hash(runtimeType,elderlyId,title,time,repeat);

@override
String toString() {
  return 'ReminderDraft(elderlyId: $elderlyId, title: $title, time: $time, repeat: $repeat)';
}


}

/// @nodoc
abstract mixin class $ReminderDraftCopyWith<$Res>  {
  factory $ReminderDraftCopyWith(ReminderDraft value, $Res Function(ReminderDraft) _then) = _$ReminderDraftCopyWithImpl;
@useResult
$Res call({
 int? elderlyId, String title, ClockTime time, RepeatType repeat
});


$ClockTimeCopyWith<$Res> get time;

}
/// @nodoc
class _$ReminderDraftCopyWithImpl<$Res>
    implements $ReminderDraftCopyWith<$Res> {
  _$ReminderDraftCopyWithImpl(this._self, this._then);

  final ReminderDraft _self;
  final $Res Function(ReminderDraft) _then;

/// Create a copy of ReminderDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? elderlyId = freezed,Object? title = null,Object? time = null,Object? repeat = null,}) {
  return _then(_self.copyWith(
elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as ClockTime,repeat: null == repeat ? _self.repeat : repeat // ignore: cast_nullable_to_non_nullable
as RepeatType,
  ));
}
/// Create a copy of ReminderDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClockTimeCopyWith<$Res> get time {
  
  return $ClockTimeCopyWith<$Res>(_self.time, (value) {
    return _then(_self.copyWith(time: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReminderDraft].
extension ReminderDraftPatterns on ReminderDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReminderDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReminderDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReminderDraft value)  $default,){
final _that = this;
switch (_that) {
case _ReminderDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReminderDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ReminderDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? elderlyId,  String title,  ClockTime time,  RepeatType repeat)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReminderDraft() when $default != null:
return $default(_that.elderlyId,_that.title,_that.time,_that.repeat);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? elderlyId,  String title,  ClockTime time,  RepeatType repeat)  $default,) {final _that = this;
switch (_that) {
case _ReminderDraft():
return $default(_that.elderlyId,_that.title,_that.time,_that.repeat);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? elderlyId,  String title,  ClockTime time,  RepeatType repeat)?  $default,) {final _that = this;
switch (_that) {
case _ReminderDraft() when $default != null:
return $default(_that.elderlyId,_that.title,_that.time,_that.repeat);case _:
  return null;

}
}

}

/// @nodoc


class _ReminderDraft implements ReminderDraft {
  const _ReminderDraft({this.elderlyId, required this.title, required this.time, this.repeat = RepeatType.daily});
  

/// Who it is for; null for everyone (caregiver) or oneself (elderly).
@override final  int? elderlyId;
@override final  String title;
@override final  ClockTime time;
@override@JsonKey() final  RepeatType repeat;

/// Create a copy of ReminderDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReminderDraftCopyWith<_ReminderDraft> get copyWith => __$ReminderDraftCopyWithImpl<_ReminderDraft>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReminderDraft&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.title, title) || other.title == title)&&(identical(other.time, time) || other.time == time)&&(identical(other.repeat, repeat) || other.repeat == repeat));
}


@override
int get hashCode => Object.hash(runtimeType,elderlyId,title,time,repeat);

@override
String toString() {
  return 'ReminderDraft(elderlyId: $elderlyId, title: $title, time: $time, repeat: $repeat)';
}


}

/// @nodoc
abstract mixin class _$ReminderDraftCopyWith<$Res> implements $ReminderDraftCopyWith<$Res> {
  factory _$ReminderDraftCopyWith(_ReminderDraft value, $Res Function(_ReminderDraft) _then) = __$ReminderDraftCopyWithImpl;
@override @useResult
$Res call({
 int? elderlyId, String title, ClockTime time, RepeatType repeat
});


@override $ClockTimeCopyWith<$Res> get time;

}
/// @nodoc
class __$ReminderDraftCopyWithImpl<$Res>
    implements _$ReminderDraftCopyWith<$Res> {
  __$ReminderDraftCopyWithImpl(this._self, this._then);

  final _ReminderDraft _self;
  final $Res Function(_ReminderDraft) _then;

/// Create a copy of ReminderDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? elderlyId = freezed,Object? title = null,Object? time = null,Object? repeat = null,}) {
  return _then(_ReminderDraft(
elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as ClockTime,repeat: null == repeat ? _self.repeat : repeat // ignore: cast_nullable_to_non_nullable
as RepeatType,
  ));
}

/// Create a copy of ReminderDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClockTimeCopyWith<$Res> get time {
  
  return $ClockTimeCopyWith<$Res>(_self.time, (value) {
    return _then(_self.copyWith(time: value));
  });
}
}

// dart format on
