// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reminder_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReminderDto {

@JsonKey(fromJson: _intOrNull) int? get id;@JsonKey(fromJson: _text) String get title;@JsonKey(fromJson: _text) String get timeOfDay;@JsonKey(fromJson: _text) String get repeatType;@JsonKey(fromJson: _intOrNull) int? get elderlyId;@JsonKey(fromJson: _text) String get elderlyFirstName;@JsonKey(fromJson: _text) String get elderlyLastName;
/// Create a copy of ReminderDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReminderDtoCopyWith<ReminderDto> get copyWith => _$ReminderDtoCopyWithImpl<ReminderDto>(this as ReminderDto, _$identity);

  /// Serializes this ReminderDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReminderDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay)&&(identical(other.repeatType, repeatType) || other.repeatType == repeatType)&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.elderlyFirstName, elderlyFirstName) || other.elderlyFirstName == elderlyFirstName)&&(identical(other.elderlyLastName, elderlyLastName) || other.elderlyLastName == elderlyLastName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,timeOfDay,repeatType,elderlyId,elderlyFirstName,elderlyLastName);

@override
String toString() {
  return 'ReminderDto(id: $id, title: $title, timeOfDay: $timeOfDay, repeatType: $repeatType, elderlyId: $elderlyId, elderlyFirstName: $elderlyFirstName, elderlyLastName: $elderlyLastName)';
}


}

/// @nodoc
abstract mixin class $ReminderDtoCopyWith<$Res>  {
  factory $ReminderDtoCopyWith(ReminderDto value, $Res Function(ReminderDto) _then) = _$ReminderDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _intOrNull) int? id,@JsonKey(fromJson: _text) String title,@JsonKey(fromJson: _text) String timeOfDay,@JsonKey(fromJson: _text) String repeatType,@JsonKey(fromJson: _intOrNull) int? elderlyId,@JsonKey(fromJson: _text) String elderlyFirstName,@JsonKey(fromJson: _text) String elderlyLastName
});




}
/// @nodoc
class _$ReminderDtoCopyWithImpl<$Res>
    implements $ReminderDtoCopyWith<$Res> {
  _$ReminderDtoCopyWithImpl(this._self, this._then);

  final ReminderDto _self;
  final $Res Function(ReminderDto) _then;

/// Create a copy of ReminderDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? title = null,Object? timeOfDay = null,Object? repeatType = null,Object? elderlyId = freezed,Object? elderlyFirstName = null,Object? elderlyLastName = null,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,timeOfDay: null == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String,repeatType: null == repeatType ? _self.repeatType : repeatType // ignore: cast_nullable_to_non_nullable
as String,elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,elderlyFirstName: null == elderlyFirstName ? _self.elderlyFirstName : elderlyFirstName // ignore: cast_nullable_to_non_nullable
as String,elderlyLastName: null == elderlyLastName ? _self.elderlyLastName : elderlyLastName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReminderDto].
extension ReminderDtoPatterns on ReminderDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReminderDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReminderDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReminderDto value)  $default,){
final _that = this;
switch (_that) {
case _ReminderDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReminderDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReminderDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _intOrNull)  int? id, @JsonKey(fromJson: _text)  String title, @JsonKey(fromJson: _text)  String timeOfDay, @JsonKey(fromJson: _text)  String repeatType, @JsonKey(fromJson: _intOrNull)  int? elderlyId, @JsonKey(fromJson: _text)  String elderlyFirstName, @JsonKey(fromJson: _text)  String elderlyLastName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReminderDto() when $default != null:
return $default(_that.id,_that.title,_that.timeOfDay,_that.repeatType,_that.elderlyId,_that.elderlyFirstName,_that.elderlyLastName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _intOrNull)  int? id, @JsonKey(fromJson: _text)  String title, @JsonKey(fromJson: _text)  String timeOfDay, @JsonKey(fromJson: _text)  String repeatType, @JsonKey(fromJson: _intOrNull)  int? elderlyId, @JsonKey(fromJson: _text)  String elderlyFirstName, @JsonKey(fromJson: _text)  String elderlyLastName)  $default,) {final _that = this;
switch (_that) {
case _ReminderDto():
return $default(_that.id,_that.title,_that.timeOfDay,_that.repeatType,_that.elderlyId,_that.elderlyFirstName,_that.elderlyLastName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _intOrNull)  int? id, @JsonKey(fromJson: _text)  String title, @JsonKey(fromJson: _text)  String timeOfDay, @JsonKey(fromJson: _text)  String repeatType, @JsonKey(fromJson: _intOrNull)  int? elderlyId, @JsonKey(fromJson: _text)  String elderlyFirstName, @JsonKey(fromJson: _text)  String elderlyLastName)?  $default,) {final _that = this;
switch (_that) {
case _ReminderDto() when $default != null:
return $default(_that.id,_that.title,_that.timeOfDay,_that.repeatType,_that.elderlyId,_that.elderlyFirstName,_that.elderlyLastName);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ReminderDto extends ReminderDto {
  const _ReminderDto({@JsonKey(fromJson: _intOrNull) this.id, @JsonKey(fromJson: _text) this.title = '', @JsonKey(fromJson: _text) this.timeOfDay = '', @JsonKey(fromJson: _text) this.repeatType = '', @JsonKey(fromJson: _intOrNull) this.elderlyId, @JsonKey(fromJson: _text) this.elderlyFirstName = '', @JsonKey(fromJson: _text) this.elderlyLastName = ''}): super._();
  factory _ReminderDto.fromJson(Map<String, dynamic> json) => _$ReminderDtoFromJson(json);

@override@JsonKey(fromJson: _intOrNull) final  int? id;
@override@JsonKey(fromJson: _text) final  String title;
@override@JsonKey(fromJson: _text) final  String timeOfDay;
@override@JsonKey(fromJson: _text) final  String repeatType;
@override@JsonKey(fromJson: _intOrNull) final  int? elderlyId;
@override@JsonKey(fromJson: _text) final  String elderlyFirstName;
@override@JsonKey(fromJson: _text) final  String elderlyLastName;

/// Create a copy of ReminderDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReminderDtoCopyWith<_ReminderDto> get copyWith => __$ReminderDtoCopyWithImpl<_ReminderDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReminderDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReminderDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay)&&(identical(other.repeatType, repeatType) || other.repeatType == repeatType)&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.elderlyFirstName, elderlyFirstName) || other.elderlyFirstName == elderlyFirstName)&&(identical(other.elderlyLastName, elderlyLastName) || other.elderlyLastName == elderlyLastName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,timeOfDay,repeatType,elderlyId,elderlyFirstName,elderlyLastName);

@override
String toString() {
  return 'ReminderDto(id: $id, title: $title, timeOfDay: $timeOfDay, repeatType: $repeatType, elderlyId: $elderlyId, elderlyFirstName: $elderlyFirstName, elderlyLastName: $elderlyLastName)';
}


}

/// @nodoc
abstract mixin class _$ReminderDtoCopyWith<$Res> implements $ReminderDtoCopyWith<$Res> {
  factory _$ReminderDtoCopyWith(_ReminderDto value, $Res Function(_ReminderDto) _then) = __$ReminderDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _intOrNull) int? id,@JsonKey(fromJson: _text) String title,@JsonKey(fromJson: _text) String timeOfDay,@JsonKey(fromJson: _text) String repeatType,@JsonKey(fromJson: _intOrNull) int? elderlyId,@JsonKey(fromJson: _text) String elderlyFirstName,@JsonKey(fromJson: _text) String elderlyLastName
});




}
/// @nodoc
class __$ReminderDtoCopyWithImpl<$Res>
    implements _$ReminderDtoCopyWith<$Res> {
  __$ReminderDtoCopyWithImpl(this._self, this._then);

  final _ReminderDto _self;
  final $Res Function(_ReminderDto) _then;

/// Create a copy of ReminderDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? title = null,Object? timeOfDay = null,Object? repeatType = null,Object? elderlyId = freezed,Object? elderlyFirstName = null,Object? elderlyLastName = null,}) {
  return _then(_ReminderDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,timeOfDay: null == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String,repeatType: null == repeatType ? _self.repeatType : repeatType // ignore: cast_nullable_to_non_nullable
as String,elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,elderlyFirstName: null == elderlyFirstName ? _self.elderlyFirstName : elderlyFirstName // ignore: cast_nullable_to_non_nullable
as String,elderlyLastName: null == elderlyLastName ? _self.elderlyLastName : elderlyLastName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
