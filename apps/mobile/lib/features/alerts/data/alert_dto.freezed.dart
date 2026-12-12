// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alert_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AlertDto {

@JsonKey(fromJson: _int) int get id;@JsonKey(fromJson: _text) String get alertType;@JsonKey(fromJson: _text) String get status;@JsonKey(fromJson: _text) String get createdAt;@JsonKey(fromJson: _text) String get firstName;@JsonKey(fromJson: _text) String get lastName;@JsonKey(fromJson: _text) String get patientPhone;@JsonKey(fromJson: _text) String get topicName;@JsonKey(fromJson: _intOrNull) int? get questionCount;@JsonKey(fromJson: _text) String get dosage;
/// Create a copy of AlertDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertDtoCopyWith<AlertDto> get copyWith => _$AlertDtoCopyWithImpl<AlertDto>(this as AlertDto, _$identity);

  /// Serializes this AlertDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlertDto&&(identical(other.id, id) || other.id == id)&&(identical(other.alertType, alertType) || other.alertType == alertType)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.patientPhone, patientPhone) || other.patientPhone == patientPhone)&&(identical(other.topicName, topicName) || other.topicName == topicName)&&(identical(other.questionCount, questionCount) || other.questionCount == questionCount)&&(identical(other.dosage, dosage) || other.dosage == dosage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,alertType,status,createdAt,firstName,lastName,patientPhone,topicName,questionCount,dosage);

@override
String toString() {
  return 'AlertDto(id: $id, alertType: $alertType, status: $status, createdAt: $createdAt, firstName: $firstName, lastName: $lastName, patientPhone: $patientPhone, topicName: $topicName, questionCount: $questionCount, dosage: $dosage)';
}


}

/// @nodoc
abstract mixin class $AlertDtoCopyWith<$Res>  {
  factory $AlertDtoCopyWith(AlertDto value, $Res Function(AlertDto) _then) = _$AlertDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _int) int id,@JsonKey(fromJson: _text) String alertType,@JsonKey(fromJson: _text) String status,@JsonKey(fromJson: _text) String createdAt,@JsonKey(fromJson: _text) String firstName,@JsonKey(fromJson: _text) String lastName,@JsonKey(fromJson: _text) String patientPhone,@JsonKey(fromJson: _text) String topicName,@JsonKey(fromJson: _intOrNull) int? questionCount,@JsonKey(fromJson: _text) String dosage
});




}
/// @nodoc
class _$AlertDtoCopyWithImpl<$Res>
    implements $AlertDtoCopyWith<$Res> {
  _$AlertDtoCopyWithImpl(this._self, this._then);

  final AlertDto _self;
  final $Res Function(AlertDto) _then;

/// Create a copy of AlertDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? alertType = null,Object? status = null,Object? createdAt = null,Object? firstName = null,Object? lastName = null,Object? patientPhone = null,Object? topicName = null,Object? questionCount = freezed,Object? dosage = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,alertType: null == alertType ? _self.alertType : alertType // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,patientPhone: null == patientPhone ? _self.patientPhone : patientPhone // ignore: cast_nullable_to_non_nullable
as String,topicName: null == topicName ? _self.topicName : topicName // ignore: cast_nullable_to_non_nullable
as String,questionCount: freezed == questionCount ? _self.questionCount : questionCount // ignore: cast_nullable_to_non_nullable
as int?,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AlertDto].
extension AlertDtoPatterns on AlertDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlertDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlertDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlertDto value)  $default,){
final _that = this;
switch (_that) {
case _AlertDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlertDto value)?  $default,){
final _that = this;
switch (_that) {
case _AlertDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String alertType, @JsonKey(fromJson: _text)  String status, @JsonKey(fromJson: _text)  String createdAt, @JsonKey(fromJson: _text)  String firstName, @JsonKey(fromJson: _text)  String lastName, @JsonKey(fromJson: _text)  String patientPhone, @JsonKey(fromJson: _text)  String topicName, @JsonKey(fromJson: _intOrNull)  int? questionCount, @JsonKey(fromJson: _text)  String dosage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlertDto() when $default != null:
return $default(_that.id,_that.alertType,_that.status,_that.createdAt,_that.firstName,_that.lastName,_that.patientPhone,_that.topicName,_that.questionCount,_that.dosage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String alertType, @JsonKey(fromJson: _text)  String status, @JsonKey(fromJson: _text)  String createdAt, @JsonKey(fromJson: _text)  String firstName, @JsonKey(fromJson: _text)  String lastName, @JsonKey(fromJson: _text)  String patientPhone, @JsonKey(fromJson: _text)  String topicName, @JsonKey(fromJson: _intOrNull)  int? questionCount, @JsonKey(fromJson: _text)  String dosage)  $default,) {final _that = this;
switch (_that) {
case _AlertDto():
return $default(_that.id,_that.alertType,_that.status,_that.createdAt,_that.firstName,_that.lastName,_that.patientPhone,_that.topicName,_that.questionCount,_that.dosage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String alertType, @JsonKey(fromJson: _text)  String status, @JsonKey(fromJson: _text)  String createdAt, @JsonKey(fromJson: _text)  String firstName, @JsonKey(fromJson: _text)  String lastName, @JsonKey(fromJson: _text)  String patientPhone, @JsonKey(fromJson: _text)  String topicName, @JsonKey(fromJson: _intOrNull)  int? questionCount, @JsonKey(fromJson: _text)  String dosage)?  $default,) {final _that = this;
switch (_that) {
case _AlertDto() when $default != null:
return $default(_that.id,_that.alertType,_that.status,_that.createdAt,_that.firstName,_that.lastName,_that.patientPhone,_that.topicName,_that.questionCount,_that.dosage);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _AlertDto extends AlertDto {
  const _AlertDto({@JsonKey(fromJson: _int) required this.id, @JsonKey(fromJson: _text) this.alertType = '', @JsonKey(fromJson: _text) this.status = '', @JsonKey(fromJson: _text) this.createdAt = '', @JsonKey(fromJson: _text) this.firstName = '', @JsonKey(fromJson: _text) this.lastName = '', @JsonKey(fromJson: _text) this.patientPhone = '', @JsonKey(fromJson: _text) this.topicName = '', @JsonKey(fromJson: _intOrNull) this.questionCount, @JsonKey(fromJson: _text) this.dosage = ''}): super._();
  factory _AlertDto.fromJson(Map<String, dynamic> json) => _$AlertDtoFromJson(json);

@override@JsonKey(fromJson: _int) final  int id;
@override@JsonKey(fromJson: _text) final  String alertType;
@override@JsonKey(fromJson: _text) final  String status;
@override@JsonKey(fromJson: _text) final  String createdAt;
@override@JsonKey(fromJson: _text) final  String firstName;
@override@JsonKey(fromJson: _text) final  String lastName;
@override@JsonKey(fromJson: _text) final  String patientPhone;
@override@JsonKey(fromJson: _text) final  String topicName;
@override@JsonKey(fromJson: _intOrNull) final  int? questionCount;
@override@JsonKey(fromJson: _text) final  String dosage;

/// Create a copy of AlertDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertDtoCopyWith<_AlertDto> get copyWith => __$AlertDtoCopyWithImpl<_AlertDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AlertDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlertDto&&(identical(other.id, id) || other.id == id)&&(identical(other.alertType, alertType) || other.alertType == alertType)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.patientPhone, patientPhone) || other.patientPhone == patientPhone)&&(identical(other.topicName, topicName) || other.topicName == topicName)&&(identical(other.questionCount, questionCount) || other.questionCount == questionCount)&&(identical(other.dosage, dosage) || other.dosage == dosage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,alertType,status,createdAt,firstName,lastName,patientPhone,topicName,questionCount,dosage);

@override
String toString() {
  return 'AlertDto(id: $id, alertType: $alertType, status: $status, createdAt: $createdAt, firstName: $firstName, lastName: $lastName, patientPhone: $patientPhone, topicName: $topicName, questionCount: $questionCount, dosage: $dosage)';
}


}

/// @nodoc
abstract mixin class _$AlertDtoCopyWith<$Res> implements $AlertDtoCopyWith<$Res> {
  factory _$AlertDtoCopyWith(_AlertDto value, $Res Function(_AlertDto) _then) = __$AlertDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _int) int id,@JsonKey(fromJson: _text) String alertType,@JsonKey(fromJson: _text) String status,@JsonKey(fromJson: _text) String createdAt,@JsonKey(fromJson: _text) String firstName,@JsonKey(fromJson: _text) String lastName,@JsonKey(fromJson: _text) String patientPhone,@JsonKey(fromJson: _text) String topicName,@JsonKey(fromJson: _intOrNull) int? questionCount,@JsonKey(fromJson: _text) String dosage
});




}
/// @nodoc
class __$AlertDtoCopyWithImpl<$Res>
    implements _$AlertDtoCopyWith<$Res> {
  __$AlertDtoCopyWithImpl(this._self, this._then);

  final _AlertDto _self;
  final $Res Function(_AlertDto) _then;

/// Create a copy of AlertDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? alertType = null,Object? status = null,Object? createdAt = null,Object? firstName = null,Object? lastName = null,Object? patientPhone = null,Object? topicName = null,Object? questionCount = freezed,Object? dosage = null,}) {
  return _then(_AlertDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,alertType: null == alertType ? _self.alertType : alertType // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,patientPhone: null == patientPhone ? _self.patientPhone : patientPhone // ignore: cast_nullable_to_non_nullable
as String,topicName: null == topicName ? _self.topicName : topicName // ignore: cast_nullable_to_non_nullable
as String,questionCount: freezed == questionCount ? _self.questionCount : questionCount // ignore: cast_nullable_to_non_nullable
as int?,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
