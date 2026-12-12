// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'care_space_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ElderlyMemberDto {

@JsonKey(fromJson: _int) int get id;@JsonKey(fromJson: _text) String get firstName;@JsonKey(fromJson: _text) String get lastName;@JsonKey(fromJson: _optional) String? get email;@JsonKey(fromJson: _optional) String? get phone;@JsonKey(fromJson: _intOrNull) int? get age;@JsonKey(fromJson: _text) String get careLevel;@JsonKey(fromJson: _text) String get medicalNotes;@JsonKey(fromJson: _text) String get bloodGroup;@JsonKey(fromJson: _text) String get allergies;@JsonKey(fromJson: _text) String get chronicConditions;@JsonKey(fromJson: _text) String get emergencyContactName;@JsonKey(fromJson: _text) String get emergencyContactPhone;@JsonKey(fromJson: _text) String get primaryDoctorName;@JsonKey(fromJson: _text) String get primaryDoctorPhone;
/// Create a copy of ElderlyMemberDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ElderlyMemberDtoCopyWith<ElderlyMemberDto> get copyWith => _$ElderlyMemberDtoCopyWithImpl<ElderlyMemberDto>(this as ElderlyMemberDto, _$identity);

  /// Serializes this ElderlyMemberDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ElderlyMemberDto&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.age, age) || other.age == age)&&(identical(other.careLevel, careLevel) || other.careLevel == careLevel)&&(identical(other.medicalNotes, medicalNotes) || other.medicalNotes == medicalNotes)&&(identical(other.bloodGroup, bloodGroup) || other.bloodGroup == bloodGroup)&&(identical(other.allergies, allergies) || other.allergies == allergies)&&(identical(other.chronicConditions, chronicConditions) || other.chronicConditions == chronicConditions)&&(identical(other.emergencyContactName, emergencyContactName) || other.emergencyContactName == emergencyContactName)&&(identical(other.emergencyContactPhone, emergencyContactPhone) || other.emergencyContactPhone == emergencyContactPhone)&&(identical(other.primaryDoctorName, primaryDoctorName) || other.primaryDoctorName == primaryDoctorName)&&(identical(other.primaryDoctorPhone, primaryDoctorPhone) || other.primaryDoctorPhone == primaryDoctorPhone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,firstName,lastName,email,phone,age,careLevel,medicalNotes,bloodGroup,allergies,chronicConditions,emergencyContactName,emergencyContactPhone,primaryDoctorName,primaryDoctorPhone);

@override
String toString() {
  return 'ElderlyMemberDto(id: $id, firstName: $firstName, lastName: $lastName, email: $email, phone: $phone, age: $age, careLevel: $careLevel, medicalNotes: $medicalNotes, bloodGroup: $bloodGroup, allergies: $allergies, chronicConditions: $chronicConditions, emergencyContactName: $emergencyContactName, emergencyContactPhone: $emergencyContactPhone, primaryDoctorName: $primaryDoctorName, primaryDoctorPhone: $primaryDoctorPhone)';
}


}

/// @nodoc
abstract mixin class $ElderlyMemberDtoCopyWith<$Res>  {
  factory $ElderlyMemberDtoCopyWith(ElderlyMemberDto value, $Res Function(ElderlyMemberDto) _then) = _$ElderlyMemberDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _int) int id,@JsonKey(fromJson: _text) String firstName,@JsonKey(fromJson: _text) String lastName,@JsonKey(fromJson: _optional) String? email,@JsonKey(fromJson: _optional) String? phone,@JsonKey(fromJson: _intOrNull) int? age,@JsonKey(fromJson: _text) String careLevel,@JsonKey(fromJson: _text) String medicalNotes,@JsonKey(fromJson: _text) String bloodGroup,@JsonKey(fromJson: _text) String allergies,@JsonKey(fromJson: _text) String chronicConditions,@JsonKey(fromJson: _text) String emergencyContactName,@JsonKey(fromJson: _text) String emergencyContactPhone,@JsonKey(fromJson: _text) String primaryDoctorName,@JsonKey(fromJson: _text) String primaryDoctorPhone
});




}
/// @nodoc
class _$ElderlyMemberDtoCopyWithImpl<$Res>
    implements $ElderlyMemberDtoCopyWith<$Res> {
  _$ElderlyMemberDtoCopyWithImpl(this._self, this._then);

  final ElderlyMemberDto _self;
  final $Res Function(ElderlyMemberDto) _then;

/// Create a copy of ElderlyMemberDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? email = freezed,Object? phone = freezed,Object? age = freezed,Object? careLevel = null,Object? medicalNotes = null,Object? bloodGroup = null,Object? allergies = null,Object? chronicConditions = null,Object? emergencyContactName = null,Object? emergencyContactPhone = null,Object? primaryDoctorName = null,Object? primaryDoctorPhone = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int?,careLevel: null == careLevel ? _self.careLevel : careLevel // ignore: cast_nullable_to_non_nullable
as String,medicalNotes: null == medicalNotes ? _self.medicalNotes : medicalNotes // ignore: cast_nullable_to_non_nullable
as String,bloodGroup: null == bloodGroup ? _self.bloodGroup : bloodGroup // ignore: cast_nullable_to_non_nullable
as String,allergies: null == allergies ? _self.allergies : allergies // ignore: cast_nullable_to_non_nullable
as String,chronicConditions: null == chronicConditions ? _self.chronicConditions : chronicConditions // ignore: cast_nullable_to_non_nullable
as String,emergencyContactName: null == emergencyContactName ? _self.emergencyContactName : emergencyContactName // ignore: cast_nullable_to_non_nullable
as String,emergencyContactPhone: null == emergencyContactPhone ? _self.emergencyContactPhone : emergencyContactPhone // ignore: cast_nullable_to_non_nullable
as String,primaryDoctorName: null == primaryDoctorName ? _self.primaryDoctorName : primaryDoctorName // ignore: cast_nullable_to_non_nullable
as String,primaryDoctorPhone: null == primaryDoctorPhone ? _self.primaryDoctorPhone : primaryDoctorPhone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ElderlyMemberDto].
extension ElderlyMemberDtoPatterns on ElderlyMemberDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ElderlyMemberDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ElderlyMemberDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ElderlyMemberDto value)  $default,){
final _that = this;
switch (_that) {
case _ElderlyMemberDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ElderlyMemberDto value)?  $default,){
final _that = this;
switch (_that) {
case _ElderlyMemberDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String firstName, @JsonKey(fromJson: _text)  String lastName, @JsonKey(fromJson: _optional)  String? email, @JsonKey(fromJson: _optional)  String? phone, @JsonKey(fromJson: _intOrNull)  int? age, @JsonKey(fromJson: _text)  String careLevel, @JsonKey(fromJson: _text)  String medicalNotes, @JsonKey(fromJson: _text)  String bloodGroup, @JsonKey(fromJson: _text)  String allergies, @JsonKey(fromJson: _text)  String chronicConditions, @JsonKey(fromJson: _text)  String emergencyContactName, @JsonKey(fromJson: _text)  String emergencyContactPhone, @JsonKey(fromJson: _text)  String primaryDoctorName, @JsonKey(fromJson: _text)  String primaryDoctorPhone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ElderlyMemberDto() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.phone,_that.age,_that.careLevel,_that.medicalNotes,_that.bloodGroup,_that.allergies,_that.chronicConditions,_that.emergencyContactName,_that.emergencyContactPhone,_that.primaryDoctorName,_that.primaryDoctorPhone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String firstName, @JsonKey(fromJson: _text)  String lastName, @JsonKey(fromJson: _optional)  String? email, @JsonKey(fromJson: _optional)  String? phone, @JsonKey(fromJson: _intOrNull)  int? age, @JsonKey(fromJson: _text)  String careLevel, @JsonKey(fromJson: _text)  String medicalNotes, @JsonKey(fromJson: _text)  String bloodGroup, @JsonKey(fromJson: _text)  String allergies, @JsonKey(fromJson: _text)  String chronicConditions, @JsonKey(fromJson: _text)  String emergencyContactName, @JsonKey(fromJson: _text)  String emergencyContactPhone, @JsonKey(fromJson: _text)  String primaryDoctorName, @JsonKey(fromJson: _text)  String primaryDoctorPhone)  $default,) {final _that = this;
switch (_that) {
case _ElderlyMemberDto():
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.phone,_that.age,_that.careLevel,_that.medicalNotes,_that.bloodGroup,_that.allergies,_that.chronicConditions,_that.emergencyContactName,_that.emergencyContactPhone,_that.primaryDoctorName,_that.primaryDoctorPhone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String firstName, @JsonKey(fromJson: _text)  String lastName, @JsonKey(fromJson: _optional)  String? email, @JsonKey(fromJson: _optional)  String? phone, @JsonKey(fromJson: _intOrNull)  int? age, @JsonKey(fromJson: _text)  String careLevel, @JsonKey(fromJson: _text)  String medicalNotes, @JsonKey(fromJson: _text)  String bloodGroup, @JsonKey(fromJson: _text)  String allergies, @JsonKey(fromJson: _text)  String chronicConditions, @JsonKey(fromJson: _text)  String emergencyContactName, @JsonKey(fromJson: _text)  String emergencyContactPhone, @JsonKey(fromJson: _text)  String primaryDoctorName, @JsonKey(fromJson: _text)  String primaryDoctorPhone)?  $default,) {final _that = this;
switch (_that) {
case _ElderlyMemberDto() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.phone,_that.age,_that.careLevel,_that.medicalNotes,_that.bloodGroup,_that.allergies,_that.chronicConditions,_that.emergencyContactName,_that.emergencyContactPhone,_that.primaryDoctorName,_that.primaryDoctorPhone);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ElderlyMemberDto extends ElderlyMemberDto {
  const _ElderlyMemberDto({@JsonKey(fromJson: _int) required this.id, @JsonKey(fromJson: _text) this.firstName = '', @JsonKey(fromJson: _text) this.lastName = '', @JsonKey(fromJson: _optional) this.email, @JsonKey(fromJson: _optional) this.phone, @JsonKey(fromJson: _intOrNull) this.age, @JsonKey(fromJson: _text) this.careLevel = '', @JsonKey(fromJson: _text) this.medicalNotes = '', @JsonKey(fromJson: _text) this.bloodGroup = '', @JsonKey(fromJson: _text) this.allergies = '', @JsonKey(fromJson: _text) this.chronicConditions = '', @JsonKey(fromJson: _text) this.emergencyContactName = '', @JsonKey(fromJson: _text) this.emergencyContactPhone = '', @JsonKey(fromJson: _text) this.primaryDoctorName = '', @JsonKey(fromJson: _text) this.primaryDoctorPhone = ''}): super._();
  factory _ElderlyMemberDto.fromJson(Map<String, dynamic> json) => _$ElderlyMemberDtoFromJson(json);

@override@JsonKey(fromJson: _int) final  int id;
@override@JsonKey(fromJson: _text) final  String firstName;
@override@JsonKey(fromJson: _text) final  String lastName;
@override@JsonKey(fromJson: _optional) final  String? email;
@override@JsonKey(fromJson: _optional) final  String? phone;
@override@JsonKey(fromJson: _intOrNull) final  int? age;
@override@JsonKey(fromJson: _text) final  String careLevel;
@override@JsonKey(fromJson: _text) final  String medicalNotes;
@override@JsonKey(fromJson: _text) final  String bloodGroup;
@override@JsonKey(fromJson: _text) final  String allergies;
@override@JsonKey(fromJson: _text) final  String chronicConditions;
@override@JsonKey(fromJson: _text) final  String emergencyContactName;
@override@JsonKey(fromJson: _text) final  String emergencyContactPhone;
@override@JsonKey(fromJson: _text) final  String primaryDoctorName;
@override@JsonKey(fromJson: _text) final  String primaryDoctorPhone;

/// Create a copy of ElderlyMemberDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ElderlyMemberDtoCopyWith<_ElderlyMemberDto> get copyWith => __$ElderlyMemberDtoCopyWithImpl<_ElderlyMemberDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ElderlyMemberDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ElderlyMemberDto&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.age, age) || other.age == age)&&(identical(other.careLevel, careLevel) || other.careLevel == careLevel)&&(identical(other.medicalNotes, medicalNotes) || other.medicalNotes == medicalNotes)&&(identical(other.bloodGroup, bloodGroup) || other.bloodGroup == bloodGroup)&&(identical(other.allergies, allergies) || other.allergies == allergies)&&(identical(other.chronicConditions, chronicConditions) || other.chronicConditions == chronicConditions)&&(identical(other.emergencyContactName, emergencyContactName) || other.emergencyContactName == emergencyContactName)&&(identical(other.emergencyContactPhone, emergencyContactPhone) || other.emergencyContactPhone == emergencyContactPhone)&&(identical(other.primaryDoctorName, primaryDoctorName) || other.primaryDoctorName == primaryDoctorName)&&(identical(other.primaryDoctorPhone, primaryDoctorPhone) || other.primaryDoctorPhone == primaryDoctorPhone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,firstName,lastName,email,phone,age,careLevel,medicalNotes,bloodGroup,allergies,chronicConditions,emergencyContactName,emergencyContactPhone,primaryDoctorName,primaryDoctorPhone);

@override
String toString() {
  return 'ElderlyMemberDto(id: $id, firstName: $firstName, lastName: $lastName, email: $email, phone: $phone, age: $age, careLevel: $careLevel, medicalNotes: $medicalNotes, bloodGroup: $bloodGroup, allergies: $allergies, chronicConditions: $chronicConditions, emergencyContactName: $emergencyContactName, emergencyContactPhone: $emergencyContactPhone, primaryDoctorName: $primaryDoctorName, primaryDoctorPhone: $primaryDoctorPhone)';
}


}

/// @nodoc
abstract mixin class _$ElderlyMemberDtoCopyWith<$Res> implements $ElderlyMemberDtoCopyWith<$Res> {
  factory _$ElderlyMemberDtoCopyWith(_ElderlyMemberDto value, $Res Function(_ElderlyMemberDto) _then) = __$ElderlyMemberDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _int) int id,@JsonKey(fromJson: _text) String firstName,@JsonKey(fromJson: _text) String lastName,@JsonKey(fromJson: _optional) String? email,@JsonKey(fromJson: _optional) String? phone,@JsonKey(fromJson: _intOrNull) int? age,@JsonKey(fromJson: _text) String careLevel,@JsonKey(fromJson: _text) String medicalNotes,@JsonKey(fromJson: _text) String bloodGroup,@JsonKey(fromJson: _text) String allergies,@JsonKey(fromJson: _text) String chronicConditions,@JsonKey(fromJson: _text) String emergencyContactName,@JsonKey(fromJson: _text) String emergencyContactPhone,@JsonKey(fromJson: _text) String primaryDoctorName,@JsonKey(fromJson: _text) String primaryDoctorPhone
});




}
/// @nodoc
class __$ElderlyMemberDtoCopyWithImpl<$Res>
    implements _$ElderlyMemberDtoCopyWith<$Res> {
  __$ElderlyMemberDtoCopyWithImpl(this._self, this._then);

  final _ElderlyMemberDto _self;
  final $Res Function(_ElderlyMemberDto) _then;

/// Create a copy of ElderlyMemberDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? email = freezed,Object? phone = freezed,Object? age = freezed,Object? careLevel = null,Object? medicalNotes = null,Object? bloodGroup = null,Object? allergies = null,Object? chronicConditions = null,Object? emergencyContactName = null,Object? emergencyContactPhone = null,Object? primaryDoctorName = null,Object? primaryDoctorPhone = null,}) {
  return _then(_ElderlyMemberDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int?,careLevel: null == careLevel ? _self.careLevel : careLevel // ignore: cast_nullable_to_non_nullable
as String,medicalNotes: null == medicalNotes ? _self.medicalNotes : medicalNotes // ignore: cast_nullable_to_non_nullable
as String,bloodGroup: null == bloodGroup ? _self.bloodGroup : bloodGroup // ignore: cast_nullable_to_non_nullable
as String,allergies: null == allergies ? _self.allergies : allergies // ignore: cast_nullable_to_non_nullable
as String,chronicConditions: null == chronicConditions ? _self.chronicConditions : chronicConditions // ignore: cast_nullable_to_non_nullable
as String,emergencyContactName: null == emergencyContactName ? _self.emergencyContactName : emergencyContactName // ignore: cast_nullable_to_non_nullable
as String,emergencyContactPhone: null == emergencyContactPhone ? _self.emergencyContactPhone : emergencyContactPhone // ignore: cast_nullable_to_non_nullable
as String,primaryDoctorName: null == primaryDoctorName ? _self.primaryDoctorName : primaryDoctorName // ignore: cast_nullable_to_non_nullable
as String,primaryDoctorPhone: null == primaryDoctorPhone ? _self.primaryDoctorPhone : primaryDoctorPhone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CareSpaceDto {

@JsonKey(fromJson: _int) int get id;@JsonKey(fromJson: _text) String get name;@JsonKey(fromJson: _text) String get familyCode;
/// Create a copy of CareSpaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CareSpaceDtoCopyWith<CareSpaceDto> get copyWith => _$CareSpaceDtoCopyWithImpl<CareSpaceDto>(this as CareSpaceDto, _$identity);

  /// Serializes this CareSpaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CareSpaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.familyCode, familyCode) || other.familyCode == familyCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,familyCode);

@override
String toString() {
  return 'CareSpaceDto(id: $id, name: $name, familyCode: $familyCode)';
}


}

/// @nodoc
abstract mixin class $CareSpaceDtoCopyWith<$Res>  {
  factory $CareSpaceDtoCopyWith(CareSpaceDto value, $Res Function(CareSpaceDto) _then) = _$CareSpaceDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _int) int id,@JsonKey(fromJson: _text) String name,@JsonKey(fromJson: _text) String familyCode
});




}
/// @nodoc
class _$CareSpaceDtoCopyWithImpl<$Res>
    implements $CareSpaceDtoCopyWith<$Res> {
  _$CareSpaceDtoCopyWithImpl(this._self, this._then);

  final CareSpaceDto _self;
  final $Res Function(CareSpaceDto) _then;

/// Create a copy of CareSpaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? familyCode = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,familyCode: null == familyCode ? _self.familyCode : familyCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CareSpaceDto].
extension CareSpaceDtoPatterns on CareSpaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CareSpaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CareSpaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CareSpaceDto value)  $default,){
final _that = this;
switch (_that) {
case _CareSpaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CareSpaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _CareSpaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String name, @JsonKey(fromJson: _text)  String familyCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CareSpaceDto() when $default != null:
return $default(_that.id,_that.name,_that.familyCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String name, @JsonKey(fromJson: _text)  String familyCode)  $default,) {final _that = this;
switch (_that) {
case _CareSpaceDto():
return $default(_that.id,_that.name,_that.familyCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String name, @JsonKey(fromJson: _text)  String familyCode)?  $default,) {final _that = this;
switch (_that) {
case _CareSpaceDto() when $default != null:
return $default(_that.id,_that.name,_that.familyCode);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CareSpaceDto extends CareSpaceDto {
  const _CareSpaceDto({@JsonKey(fromJson: _int) required this.id, @JsonKey(fromJson: _text) this.name = '', @JsonKey(fromJson: _text) this.familyCode = ''}): super._();
  factory _CareSpaceDto.fromJson(Map<String, dynamic> json) => _$CareSpaceDtoFromJson(json);

@override@JsonKey(fromJson: _int) final  int id;
@override@JsonKey(fromJson: _text) final  String name;
@override@JsonKey(fromJson: _text) final  String familyCode;

/// Create a copy of CareSpaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CareSpaceDtoCopyWith<_CareSpaceDto> get copyWith => __$CareSpaceDtoCopyWithImpl<_CareSpaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CareSpaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CareSpaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.familyCode, familyCode) || other.familyCode == familyCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,familyCode);

@override
String toString() {
  return 'CareSpaceDto(id: $id, name: $name, familyCode: $familyCode)';
}


}

/// @nodoc
abstract mixin class _$CareSpaceDtoCopyWith<$Res> implements $CareSpaceDtoCopyWith<$Res> {
  factory _$CareSpaceDtoCopyWith(_CareSpaceDto value, $Res Function(_CareSpaceDto) _then) = __$CareSpaceDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _int) int id,@JsonKey(fromJson: _text) String name,@JsonKey(fromJson: _text) String familyCode
});




}
/// @nodoc
class __$CareSpaceDtoCopyWithImpl<$Res>
    implements _$CareSpaceDtoCopyWith<$Res> {
  __$CareSpaceDtoCopyWithImpl(this._self, this._then);

  final _CareSpaceDto _self;
  final $Res Function(_CareSpaceDto) _then;

/// Create a copy of CareSpaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? familyCode = null,}) {
  return _then(_CareSpaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,familyCode: null == familyCode ? _self.familyCode : familyCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CareMemberDto {

@JsonKey(fromJson: _int) int get id;@JsonKey(fromJson: _text) String get role;@JsonKey(fromJson: _text) String get firstName;@JsonKey(fromJson: _text) String get lastName;@JsonKey(fromJson: _text) String get email;@JsonKey(fromJson: _optional) String? get phone;
/// Create a copy of CareMemberDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CareMemberDtoCopyWith<CareMemberDto> get copyWith => _$CareMemberDtoCopyWithImpl<CareMemberDto>(this as CareMemberDto, _$identity);

  /// Serializes this CareMemberDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CareMemberDto&&(identical(other.id, id) || other.id == id)&&(identical(other.role, role) || other.role == role)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,role,firstName,lastName,email,phone);

@override
String toString() {
  return 'CareMemberDto(id: $id, role: $role, firstName: $firstName, lastName: $lastName, email: $email, phone: $phone)';
}


}

/// @nodoc
abstract mixin class $CareMemberDtoCopyWith<$Res>  {
  factory $CareMemberDtoCopyWith(CareMemberDto value, $Res Function(CareMemberDto) _then) = _$CareMemberDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _int) int id,@JsonKey(fromJson: _text) String role,@JsonKey(fromJson: _text) String firstName,@JsonKey(fromJson: _text) String lastName,@JsonKey(fromJson: _text) String email,@JsonKey(fromJson: _optional) String? phone
});




}
/// @nodoc
class _$CareMemberDtoCopyWithImpl<$Res>
    implements $CareMemberDtoCopyWith<$Res> {
  _$CareMemberDtoCopyWithImpl(this._self, this._then);

  final CareMemberDto _self;
  final $Res Function(CareMemberDto) _then;

/// Create a copy of CareMemberDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? role = null,Object? firstName = null,Object? lastName = null,Object? email = null,Object? phone = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CareMemberDto].
extension CareMemberDtoPatterns on CareMemberDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CareMemberDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CareMemberDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CareMemberDto value)  $default,){
final _that = this;
switch (_that) {
case _CareMemberDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CareMemberDto value)?  $default,){
final _that = this;
switch (_that) {
case _CareMemberDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String role, @JsonKey(fromJson: _text)  String firstName, @JsonKey(fromJson: _text)  String lastName, @JsonKey(fromJson: _text)  String email, @JsonKey(fromJson: _optional)  String? phone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CareMemberDto() when $default != null:
return $default(_that.id,_that.role,_that.firstName,_that.lastName,_that.email,_that.phone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String role, @JsonKey(fromJson: _text)  String firstName, @JsonKey(fromJson: _text)  String lastName, @JsonKey(fromJson: _text)  String email, @JsonKey(fromJson: _optional)  String? phone)  $default,) {final _that = this;
switch (_that) {
case _CareMemberDto():
return $default(_that.id,_that.role,_that.firstName,_that.lastName,_that.email,_that.phone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String role, @JsonKey(fromJson: _text)  String firstName, @JsonKey(fromJson: _text)  String lastName, @JsonKey(fromJson: _text)  String email, @JsonKey(fromJson: _optional)  String? phone)?  $default,) {final _that = this;
switch (_that) {
case _CareMemberDto() when $default != null:
return $default(_that.id,_that.role,_that.firstName,_that.lastName,_that.email,_that.phone);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CareMemberDto extends CareMemberDto {
  const _CareMemberDto({@JsonKey(fromJson: _int) required this.id, @JsonKey(fromJson: _text) this.role = '', @JsonKey(fromJson: _text) this.firstName = '', @JsonKey(fromJson: _text) this.lastName = '', @JsonKey(fromJson: _text) this.email = '', @JsonKey(fromJson: _optional) this.phone}): super._();
  factory _CareMemberDto.fromJson(Map<String, dynamic> json) => _$CareMemberDtoFromJson(json);

@override@JsonKey(fromJson: _int) final  int id;
@override@JsonKey(fromJson: _text) final  String role;
@override@JsonKey(fromJson: _text) final  String firstName;
@override@JsonKey(fromJson: _text) final  String lastName;
@override@JsonKey(fromJson: _text) final  String email;
@override@JsonKey(fromJson: _optional) final  String? phone;

/// Create a copy of CareMemberDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CareMemberDtoCopyWith<_CareMemberDto> get copyWith => __$CareMemberDtoCopyWithImpl<_CareMemberDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CareMemberDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CareMemberDto&&(identical(other.id, id) || other.id == id)&&(identical(other.role, role) || other.role == role)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,role,firstName,lastName,email,phone);

@override
String toString() {
  return 'CareMemberDto(id: $id, role: $role, firstName: $firstName, lastName: $lastName, email: $email, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$CareMemberDtoCopyWith<$Res> implements $CareMemberDtoCopyWith<$Res> {
  factory _$CareMemberDtoCopyWith(_CareMemberDto value, $Res Function(_CareMemberDto) _then) = __$CareMemberDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _int) int id,@JsonKey(fromJson: _text) String role,@JsonKey(fromJson: _text) String firstName,@JsonKey(fromJson: _text) String lastName,@JsonKey(fromJson: _text) String email,@JsonKey(fromJson: _optional) String? phone
});




}
/// @nodoc
class __$CareMemberDtoCopyWithImpl<$Res>
    implements _$CareMemberDtoCopyWith<$Res> {
  __$CareMemberDtoCopyWithImpl(this._self, this._then);

  final _CareMemberDto _self;
  final $Res Function(_CareMemberDto) _then;

/// Create a copy of CareMemberDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? role = null,Object? firstName = null,Object? lastName = null,Object? email = null,Object? phone = freezed,}) {
  return _then(_CareMemberDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
