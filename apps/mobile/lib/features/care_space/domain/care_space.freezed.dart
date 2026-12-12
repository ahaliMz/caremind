// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'care_space.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ElderlyMember {

 int get id; String get firstName; String get lastName; String? get email; String? get phone; int? get age; String get careLevel; String get medicalNotes; String get bloodGroup; String get allergies; String get chronicConditions; String get emergencyContactName; String get emergencyContactPhone; String get primaryDoctorName; String get primaryDoctorPhone;
/// Create a copy of ElderlyMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ElderlyMemberCopyWith<ElderlyMember> get copyWith => _$ElderlyMemberCopyWithImpl<ElderlyMember>(this as ElderlyMember, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ElderlyMember&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.age, age) || other.age == age)&&(identical(other.careLevel, careLevel) || other.careLevel == careLevel)&&(identical(other.medicalNotes, medicalNotes) || other.medicalNotes == medicalNotes)&&(identical(other.bloodGroup, bloodGroup) || other.bloodGroup == bloodGroup)&&(identical(other.allergies, allergies) || other.allergies == allergies)&&(identical(other.chronicConditions, chronicConditions) || other.chronicConditions == chronicConditions)&&(identical(other.emergencyContactName, emergencyContactName) || other.emergencyContactName == emergencyContactName)&&(identical(other.emergencyContactPhone, emergencyContactPhone) || other.emergencyContactPhone == emergencyContactPhone)&&(identical(other.primaryDoctorName, primaryDoctorName) || other.primaryDoctorName == primaryDoctorName)&&(identical(other.primaryDoctorPhone, primaryDoctorPhone) || other.primaryDoctorPhone == primaryDoctorPhone));
}


@override
int get hashCode => Object.hash(runtimeType,id,firstName,lastName,email,phone,age,careLevel,medicalNotes,bloodGroup,allergies,chronicConditions,emergencyContactName,emergencyContactPhone,primaryDoctorName,primaryDoctorPhone);

@override
String toString() {
  return 'ElderlyMember(id: $id, firstName: $firstName, lastName: $lastName, email: $email, phone: $phone, age: $age, careLevel: $careLevel, medicalNotes: $medicalNotes, bloodGroup: $bloodGroup, allergies: $allergies, chronicConditions: $chronicConditions, emergencyContactName: $emergencyContactName, emergencyContactPhone: $emergencyContactPhone, primaryDoctorName: $primaryDoctorName, primaryDoctorPhone: $primaryDoctorPhone)';
}


}

/// @nodoc
abstract mixin class $ElderlyMemberCopyWith<$Res>  {
  factory $ElderlyMemberCopyWith(ElderlyMember value, $Res Function(ElderlyMember) _then) = _$ElderlyMemberCopyWithImpl;
@useResult
$Res call({
 int id, String firstName, String lastName, String? email, String? phone, int? age, String careLevel, String medicalNotes, String bloodGroup, String allergies, String chronicConditions, String emergencyContactName, String emergencyContactPhone, String primaryDoctorName, String primaryDoctorPhone
});




}
/// @nodoc
class _$ElderlyMemberCopyWithImpl<$Res>
    implements $ElderlyMemberCopyWith<$Res> {
  _$ElderlyMemberCopyWithImpl(this._self, this._then);

  final ElderlyMember _self;
  final $Res Function(ElderlyMember) _then;

/// Create a copy of ElderlyMember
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


/// Adds pattern-matching-related methods to [ElderlyMember].
extension ElderlyMemberPatterns on ElderlyMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ElderlyMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ElderlyMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ElderlyMember value)  $default,){
final _that = this;
switch (_that) {
case _ElderlyMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ElderlyMember value)?  $default,){
final _that = this;
switch (_that) {
case _ElderlyMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String firstName,  String lastName,  String? email,  String? phone,  int? age,  String careLevel,  String medicalNotes,  String bloodGroup,  String allergies,  String chronicConditions,  String emergencyContactName,  String emergencyContactPhone,  String primaryDoctorName,  String primaryDoctorPhone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ElderlyMember() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String firstName,  String lastName,  String? email,  String? phone,  int? age,  String careLevel,  String medicalNotes,  String bloodGroup,  String allergies,  String chronicConditions,  String emergencyContactName,  String emergencyContactPhone,  String primaryDoctorName,  String primaryDoctorPhone)  $default,) {final _that = this;
switch (_that) {
case _ElderlyMember():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String firstName,  String lastName,  String? email,  String? phone,  int? age,  String careLevel,  String medicalNotes,  String bloodGroup,  String allergies,  String chronicConditions,  String emergencyContactName,  String emergencyContactPhone,  String primaryDoctorName,  String primaryDoctorPhone)?  $default,) {final _that = this;
switch (_that) {
case _ElderlyMember() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.phone,_that.age,_that.careLevel,_that.medicalNotes,_that.bloodGroup,_that.allergies,_that.chronicConditions,_that.emergencyContactName,_that.emergencyContactPhone,_that.primaryDoctorName,_that.primaryDoctorPhone);case _:
  return null;

}
}

}

/// @nodoc


class _ElderlyMember extends ElderlyMember {
  const _ElderlyMember({required this.id, this.firstName = '', this.lastName = '', this.email, this.phone, this.age, this.careLevel = '', this.medicalNotes = '', this.bloodGroup = '', this.allergies = '', this.chronicConditions = '', this.emergencyContactName = '', this.emergencyContactPhone = '', this.primaryDoctorName = '', this.primaryDoctorPhone = ''}): super._();
  

@override final  int id;
@override@JsonKey() final  String firstName;
@override@JsonKey() final  String lastName;
@override final  String? email;
@override final  String? phone;
@override final  int? age;
@override@JsonKey() final  String careLevel;
@override@JsonKey() final  String medicalNotes;
@override@JsonKey() final  String bloodGroup;
@override@JsonKey() final  String allergies;
@override@JsonKey() final  String chronicConditions;
@override@JsonKey() final  String emergencyContactName;
@override@JsonKey() final  String emergencyContactPhone;
@override@JsonKey() final  String primaryDoctorName;
@override@JsonKey() final  String primaryDoctorPhone;

/// Create a copy of ElderlyMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ElderlyMemberCopyWith<_ElderlyMember> get copyWith => __$ElderlyMemberCopyWithImpl<_ElderlyMember>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ElderlyMember&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.age, age) || other.age == age)&&(identical(other.careLevel, careLevel) || other.careLevel == careLevel)&&(identical(other.medicalNotes, medicalNotes) || other.medicalNotes == medicalNotes)&&(identical(other.bloodGroup, bloodGroup) || other.bloodGroup == bloodGroup)&&(identical(other.allergies, allergies) || other.allergies == allergies)&&(identical(other.chronicConditions, chronicConditions) || other.chronicConditions == chronicConditions)&&(identical(other.emergencyContactName, emergencyContactName) || other.emergencyContactName == emergencyContactName)&&(identical(other.emergencyContactPhone, emergencyContactPhone) || other.emergencyContactPhone == emergencyContactPhone)&&(identical(other.primaryDoctorName, primaryDoctorName) || other.primaryDoctorName == primaryDoctorName)&&(identical(other.primaryDoctorPhone, primaryDoctorPhone) || other.primaryDoctorPhone == primaryDoctorPhone));
}


@override
int get hashCode => Object.hash(runtimeType,id,firstName,lastName,email,phone,age,careLevel,medicalNotes,bloodGroup,allergies,chronicConditions,emergencyContactName,emergencyContactPhone,primaryDoctorName,primaryDoctorPhone);

@override
String toString() {
  return 'ElderlyMember(id: $id, firstName: $firstName, lastName: $lastName, email: $email, phone: $phone, age: $age, careLevel: $careLevel, medicalNotes: $medicalNotes, bloodGroup: $bloodGroup, allergies: $allergies, chronicConditions: $chronicConditions, emergencyContactName: $emergencyContactName, emergencyContactPhone: $emergencyContactPhone, primaryDoctorName: $primaryDoctorName, primaryDoctorPhone: $primaryDoctorPhone)';
}


}

/// @nodoc
abstract mixin class _$ElderlyMemberCopyWith<$Res> implements $ElderlyMemberCopyWith<$Res> {
  factory _$ElderlyMemberCopyWith(_ElderlyMember value, $Res Function(_ElderlyMember) _then) = __$ElderlyMemberCopyWithImpl;
@override @useResult
$Res call({
 int id, String firstName, String lastName, String? email, String? phone, int? age, String careLevel, String medicalNotes, String bloodGroup, String allergies, String chronicConditions, String emergencyContactName, String emergencyContactPhone, String primaryDoctorName, String primaryDoctorPhone
});




}
/// @nodoc
class __$ElderlyMemberCopyWithImpl<$Res>
    implements _$ElderlyMemberCopyWith<$Res> {
  __$ElderlyMemberCopyWithImpl(this._self, this._then);

  final _ElderlyMember _self;
  final $Res Function(_ElderlyMember) _then;

/// Create a copy of ElderlyMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? email = freezed,Object? phone = freezed,Object? age = freezed,Object? careLevel = null,Object? medicalNotes = null,Object? bloodGroup = null,Object? allergies = null,Object? chronicConditions = null,Object? emergencyContactName = null,Object? emergencyContactPhone = null,Object? primaryDoctorName = null,Object? primaryDoctorPhone = null,}) {
  return _then(_ElderlyMember(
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
mixin _$CareSpace {

 int get id; String get name; String get familyCode;
/// Create a copy of CareSpace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CareSpaceCopyWith<CareSpace> get copyWith => _$CareSpaceCopyWithImpl<CareSpace>(this as CareSpace, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CareSpace&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.familyCode, familyCode) || other.familyCode == familyCode));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,familyCode);

@override
String toString() {
  return 'CareSpace(id: $id, name: $name, familyCode: $familyCode)';
}


}

/// @nodoc
abstract mixin class $CareSpaceCopyWith<$Res>  {
  factory $CareSpaceCopyWith(CareSpace value, $Res Function(CareSpace) _then) = _$CareSpaceCopyWithImpl;
@useResult
$Res call({
 int id, String name, String familyCode
});




}
/// @nodoc
class _$CareSpaceCopyWithImpl<$Res>
    implements $CareSpaceCopyWith<$Res> {
  _$CareSpaceCopyWithImpl(this._self, this._then);

  final CareSpace _self;
  final $Res Function(CareSpace) _then;

/// Create a copy of CareSpace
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


/// Adds pattern-matching-related methods to [CareSpace].
extension CareSpacePatterns on CareSpace {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CareSpace value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CareSpace() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CareSpace value)  $default,){
final _that = this;
switch (_that) {
case _CareSpace():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CareSpace value)?  $default,){
final _that = this;
switch (_that) {
case _CareSpace() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String familyCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CareSpace() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String familyCode)  $default,) {final _that = this;
switch (_that) {
case _CareSpace():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String familyCode)?  $default,) {final _that = this;
switch (_that) {
case _CareSpace() when $default != null:
return $default(_that.id,_that.name,_that.familyCode);case _:
  return null;

}
}

}

/// @nodoc


class _CareSpace implements CareSpace {
  const _CareSpace({required this.id, this.name = '', this.familyCode = ''});
  

@override final  int id;
@override@JsonKey() final  String name;
@override@JsonKey() final  String familyCode;

/// Create a copy of CareSpace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CareSpaceCopyWith<_CareSpace> get copyWith => __$CareSpaceCopyWithImpl<_CareSpace>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CareSpace&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.familyCode, familyCode) || other.familyCode == familyCode));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,familyCode);

@override
String toString() {
  return 'CareSpace(id: $id, name: $name, familyCode: $familyCode)';
}


}

/// @nodoc
abstract mixin class _$CareSpaceCopyWith<$Res> implements $CareSpaceCopyWith<$Res> {
  factory _$CareSpaceCopyWith(_CareSpace value, $Res Function(_CareSpace) _then) = __$CareSpaceCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String familyCode
});




}
/// @nodoc
class __$CareSpaceCopyWithImpl<$Res>
    implements _$CareSpaceCopyWith<$Res> {
  __$CareSpaceCopyWithImpl(this._self, this._then);

  final _CareSpace _self;
  final $Res Function(_CareSpace) _then;

/// Create a copy of CareSpace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? familyCode = null,}) {
  return _then(_CareSpace(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,familyCode: null == familyCode ? _self.familyCode : familyCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$CareMember {

 int get id; UserRole get role; String get firstName; String get lastName; String get email; String? get phone;
/// Create a copy of CareMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CareMemberCopyWith<CareMember> get copyWith => _$CareMemberCopyWithImpl<CareMember>(this as CareMember, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CareMember&&(identical(other.id, id) || other.id == id)&&(identical(other.role, role) || other.role == role)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone));
}


@override
int get hashCode => Object.hash(runtimeType,id,role,firstName,lastName,email,phone);

@override
String toString() {
  return 'CareMember(id: $id, role: $role, firstName: $firstName, lastName: $lastName, email: $email, phone: $phone)';
}


}

/// @nodoc
abstract mixin class $CareMemberCopyWith<$Res>  {
  factory $CareMemberCopyWith(CareMember value, $Res Function(CareMember) _then) = _$CareMemberCopyWithImpl;
@useResult
$Res call({
 int id, UserRole role, String firstName, String lastName, String email, String? phone
});




}
/// @nodoc
class _$CareMemberCopyWithImpl<$Res>
    implements $CareMemberCopyWith<$Res> {
  _$CareMemberCopyWithImpl(this._self, this._then);

  final CareMember _self;
  final $Res Function(CareMember) _then;

/// Create a copy of CareMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? role = null,Object? firstName = null,Object? lastName = null,Object? email = null,Object? phone = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UserRole,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CareMember].
extension CareMemberPatterns on CareMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CareMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CareMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CareMember value)  $default,){
final _that = this;
switch (_that) {
case _CareMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CareMember value)?  $default,){
final _that = this;
switch (_that) {
case _CareMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  UserRole role,  String firstName,  String lastName,  String email,  String? phone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CareMember() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  UserRole role,  String firstName,  String lastName,  String email,  String? phone)  $default,) {final _that = this;
switch (_that) {
case _CareMember():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  UserRole role,  String firstName,  String lastName,  String email,  String? phone)?  $default,) {final _that = this;
switch (_that) {
case _CareMember() when $default != null:
return $default(_that.id,_that.role,_that.firstName,_that.lastName,_that.email,_that.phone);case _:
  return null;

}
}

}

/// @nodoc


class _CareMember extends CareMember {
  const _CareMember({required this.id, required this.role, this.firstName = '', this.lastName = '', this.email = '', this.phone}): super._();
  

@override final  int id;
@override final  UserRole role;
@override@JsonKey() final  String firstName;
@override@JsonKey() final  String lastName;
@override@JsonKey() final  String email;
@override final  String? phone;

/// Create a copy of CareMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CareMemberCopyWith<_CareMember> get copyWith => __$CareMemberCopyWithImpl<_CareMember>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CareMember&&(identical(other.id, id) || other.id == id)&&(identical(other.role, role) || other.role == role)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone));
}


@override
int get hashCode => Object.hash(runtimeType,id,role,firstName,lastName,email,phone);

@override
String toString() {
  return 'CareMember(id: $id, role: $role, firstName: $firstName, lastName: $lastName, email: $email, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$CareMemberCopyWith<$Res> implements $CareMemberCopyWith<$Res> {
  factory _$CareMemberCopyWith(_CareMember value, $Res Function(_CareMember) _then) = __$CareMemberCopyWithImpl;
@override @useResult
$Res call({
 int id, UserRole role, String firstName, String lastName, String email, String? phone
});




}
/// @nodoc
class __$CareMemberCopyWithImpl<$Res>
    implements _$CareMemberCopyWith<$Res> {
  __$CareMemberCopyWithImpl(this._self, this._then);

  final _CareMember _self;
  final $Res Function(_CareMember) _then;

/// Create a copy of CareMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? role = null,Object? firstName = null,Object? lastName = null,Object? email = null,Object? phone = freezed,}) {
  return _then(_CareMember(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UserRole,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
