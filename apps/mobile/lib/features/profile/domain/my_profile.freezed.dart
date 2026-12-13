// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'my_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ElderlyHealth {

 CareLevel get careLevel; String get medicalNotes; String get bloodGroup; String get allergies; String get chronicConditions; String get emergencyContactName; String get emergencyContactPhone; String get primaryDoctorName; String get primaryDoctorPhone;
/// Create a copy of ElderlyHealth
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ElderlyHealthCopyWith<ElderlyHealth> get copyWith => _$ElderlyHealthCopyWithImpl<ElderlyHealth>(this as ElderlyHealth, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ElderlyHealth&&(identical(other.careLevel, careLevel) || other.careLevel == careLevel)&&(identical(other.medicalNotes, medicalNotes) || other.medicalNotes == medicalNotes)&&(identical(other.bloodGroup, bloodGroup) || other.bloodGroup == bloodGroup)&&(identical(other.allergies, allergies) || other.allergies == allergies)&&(identical(other.chronicConditions, chronicConditions) || other.chronicConditions == chronicConditions)&&(identical(other.emergencyContactName, emergencyContactName) || other.emergencyContactName == emergencyContactName)&&(identical(other.emergencyContactPhone, emergencyContactPhone) || other.emergencyContactPhone == emergencyContactPhone)&&(identical(other.primaryDoctorName, primaryDoctorName) || other.primaryDoctorName == primaryDoctorName)&&(identical(other.primaryDoctorPhone, primaryDoctorPhone) || other.primaryDoctorPhone == primaryDoctorPhone));
}


@override
int get hashCode => Object.hash(runtimeType,careLevel,medicalNotes,bloodGroup,allergies,chronicConditions,emergencyContactName,emergencyContactPhone,primaryDoctorName,primaryDoctorPhone);

@override
String toString() {
  return 'ElderlyHealth(careLevel: $careLevel, medicalNotes: $medicalNotes, bloodGroup: $bloodGroup, allergies: $allergies, chronicConditions: $chronicConditions, emergencyContactName: $emergencyContactName, emergencyContactPhone: $emergencyContactPhone, primaryDoctorName: $primaryDoctorName, primaryDoctorPhone: $primaryDoctorPhone)';
}


}

/// @nodoc
abstract mixin class $ElderlyHealthCopyWith<$Res>  {
  factory $ElderlyHealthCopyWith(ElderlyHealth value, $Res Function(ElderlyHealth) _then) = _$ElderlyHealthCopyWithImpl;
@useResult
$Res call({
 CareLevel careLevel, String medicalNotes, String bloodGroup, String allergies, String chronicConditions, String emergencyContactName, String emergencyContactPhone, String primaryDoctorName, String primaryDoctorPhone
});




}
/// @nodoc
class _$ElderlyHealthCopyWithImpl<$Res>
    implements $ElderlyHealthCopyWith<$Res> {
  _$ElderlyHealthCopyWithImpl(this._self, this._then);

  final ElderlyHealth _self;
  final $Res Function(ElderlyHealth) _then;

/// Create a copy of ElderlyHealth
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? careLevel = null,Object? medicalNotes = null,Object? bloodGroup = null,Object? allergies = null,Object? chronicConditions = null,Object? emergencyContactName = null,Object? emergencyContactPhone = null,Object? primaryDoctorName = null,Object? primaryDoctorPhone = null,}) {
  return _then(_self.copyWith(
careLevel: null == careLevel ? _self.careLevel : careLevel // ignore: cast_nullable_to_non_nullable
as CareLevel,medicalNotes: null == medicalNotes ? _self.medicalNotes : medicalNotes // ignore: cast_nullable_to_non_nullable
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


/// Adds pattern-matching-related methods to [ElderlyHealth].
extension ElderlyHealthPatterns on ElderlyHealth {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ElderlyHealth value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ElderlyHealth() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ElderlyHealth value)  $default,){
final _that = this;
switch (_that) {
case _ElderlyHealth():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ElderlyHealth value)?  $default,){
final _that = this;
switch (_that) {
case _ElderlyHealth() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CareLevel careLevel,  String medicalNotes,  String bloodGroup,  String allergies,  String chronicConditions,  String emergencyContactName,  String emergencyContactPhone,  String primaryDoctorName,  String primaryDoctorPhone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ElderlyHealth() when $default != null:
return $default(_that.careLevel,_that.medicalNotes,_that.bloodGroup,_that.allergies,_that.chronicConditions,_that.emergencyContactName,_that.emergencyContactPhone,_that.primaryDoctorName,_that.primaryDoctorPhone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CareLevel careLevel,  String medicalNotes,  String bloodGroup,  String allergies,  String chronicConditions,  String emergencyContactName,  String emergencyContactPhone,  String primaryDoctorName,  String primaryDoctorPhone)  $default,) {final _that = this;
switch (_that) {
case _ElderlyHealth():
return $default(_that.careLevel,_that.medicalNotes,_that.bloodGroup,_that.allergies,_that.chronicConditions,_that.emergencyContactName,_that.emergencyContactPhone,_that.primaryDoctorName,_that.primaryDoctorPhone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CareLevel careLevel,  String medicalNotes,  String bloodGroup,  String allergies,  String chronicConditions,  String emergencyContactName,  String emergencyContactPhone,  String primaryDoctorName,  String primaryDoctorPhone)?  $default,) {final _that = this;
switch (_that) {
case _ElderlyHealth() when $default != null:
return $default(_that.careLevel,_that.medicalNotes,_that.bloodGroup,_that.allergies,_that.chronicConditions,_that.emergencyContactName,_that.emergencyContactPhone,_that.primaryDoctorName,_that.primaryDoctorPhone);case _:
  return null;

}
}

}

/// @nodoc


class _ElderlyHealth implements ElderlyHealth {
  const _ElderlyHealth({this.careLevel = CareLevel.reminders, this.medicalNotes = '', this.bloodGroup = '', this.allergies = '', this.chronicConditions = '', this.emergencyContactName = '', this.emergencyContactPhone = '', this.primaryDoctorName = '', this.primaryDoctorPhone = ''});
  

@override@JsonKey() final  CareLevel careLevel;
@override@JsonKey() final  String medicalNotes;
@override@JsonKey() final  String bloodGroup;
@override@JsonKey() final  String allergies;
@override@JsonKey() final  String chronicConditions;
@override@JsonKey() final  String emergencyContactName;
@override@JsonKey() final  String emergencyContactPhone;
@override@JsonKey() final  String primaryDoctorName;
@override@JsonKey() final  String primaryDoctorPhone;

/// Create a copy of ElderlyHealth
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ElderlyHealthCopyWith<_ElderlyHealth> get copyWith => __$ElderlyHealthCopyWithImpl<_ElderlyHealth>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ElderlyHealth&&(identical(other.careLevel, careLevel) || other.careLevel == careLevel)&&(identical(other.medicalNotes, medicalNotes) || other.medicalNotes == medicalNotes)&&(identical(other.bloodGroup, bloodGroup) || other.bloodGroup == bloodGroup)&&(identical(other.allergies, allergies) || other.allergies == allergies)&&(identical(other.chronicConditions, chronicConditions) || other.chronicConditions == chronicConditions)&&(identical(other.emergencyContactName, emergencyContactName) || other.emergencyContactName == emergencyContactName)&&(identical(other.emergencyContactPhone, emergencyContactPhone) || other.emergencyContactPhone == emergencyContactPhone)&&(identical(other.primaryDoctorName, primaryDoctorName) || other.primaryDoctorName == primaryDoctorName)&&(identical(other.primaryDoctorPhone, primaryDoctorPhone) || other.primaryDoctorPhone == primaryDoctorPhone));
}


@override
int get hashCode => Object.hash(runtimeType,careLevel,medicalNotes,bloodGroup,allergies,chronicConditions,emergencyContactName,emergencyContactPhone,primaryDoctorName,primaryDoctorPhone);

@override
String toString() {
  return 'ElderlyHealth(careLevel: $careLevel, medicalNotes: $medicalNotes, bloodGroup: $bloodGroup, allergies: $allergies, chronicConditions: $chronicConditions, emergencyContactName: $emergencyContactName, emergencyContactPhone: $emergencyContactPhone, primaryDoctorName: $primaryDoctorName, primaryDoctorPhone: $primaryDoctorPhone)';
}


}

/// @nodoc
abstract mixin class _$ElderlyHealthCopyWith<$Res> implements $ElderlyHealthCopyWith<$Res> {
  factory _$ElderlyHealthCopyWith(_ElderlyHealth value, $Res Function(_ElderlyHealth) _then) = __$ElderlyHealthCopyWithImpl;
@override @useResult
$Res call({
 CareLevel careLevel, String medicalNotes, String bloodGroup, String allergies, String chronicConditions, String emergencyContactName, String emergencyContactPhone, String primaryDoctorName, String primaryDoctorPhone
});




}
/// @nodoc
class __$ElderlyHealthCopyWithImpl<$Res>
    implements _$ElderlyHealthCopyWith<$Res> {
  __$ElderlyHealthCopyWithImpl(this._self, this._then);

  final _ElderlyHealth _self;
  final $Res Function(_ElderlyHealth) _then;

/// Create a copy of ElderlyHealth
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? careLevel = null,Object? medicalNotes = null,Object? bloodGroup = null,Object? allergies = null,Object? chronicConditions = null,Object? emergencyContactName = null,Object? emergencyContactPhone = null,Object? primaryDoctorName = null,Object? primaryDoctorPhone = null,}) {
  return _then(_ElderlyHealth(
careLevel: null == careLevel ? _self.careLevel : careLevel // ignore: cast_nullable_to_non_nullable
as CareLevel,medicalNotes: null == medicalNotes ? _self.medicalNotes : medicalNotes // ignore: cast_nullable_to_non_nullable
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
mixin _$MyProfile {

 String get email; UserRole get role; String get firstName; String get lastName; String get phone; String get careSpaceName; String get familyCode;/// Only for elderly people.
 ElderlyHealth? get health;
/// Create a copy of MyProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyProfileCopyWith<MyProfile> get copyWith => _$MyProfileCopyWithImpl<MyProfile>(this as MyProfile, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyProfile&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.careSpaceName, careSpaceName) || other.careSpaceName == careSpaceName)&&(identical(other.familyCode, familyCode) || other.familyCode == familyCode)&&(identical(other.health, health) || other.health == health));
}


@override
int get hashCode => Object.hash(runtimeType,email,role,firstName,lastName,phone,careSpaceName,familyCode,health);

@override
String toString() {
  return 'MyProfile(email: $email, role: $role, firstName: $firstName, lastName: $lastName, phone: $phone, careSpaceName: $careSpaceName, familyCode: $familyCode, health: $health)';
}


}

/// @nodoc
abstract mixin class $MyProfileCopyWith<$Res>  {
  factory $MyProfileCopyWith(MyProfile value, $Res Function(MyProfile) _then) = _$MyProfileCopyWithImpl;
@useResult
$Res call({
 String email, UserRole role, String firstName, String lastName, String phone, String careSpaceName, String familyCode, ElderlyHealth? health
});


$ElderlyHealthCopyWith<$Res>? get health;

}
/// @nodoc
class _$MyProfileCopyWithImpl<$Res>
    implements $MyProfileCopyWith<$Res> {
  _$MyProfileCopyWithImpl(this._self, this._then);

  final MyProfile _self;
  final $Res Function(MyProfile) _then;

/// Create a copy of MyProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? email = null,Object? role = null,Object? firstName = null,Object? lastName = null,Object? phone = null,Object? careSpaceName = null,Object? familyCode = null,Object? health = freezed,}) {
  return _then(_self.copyWith(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UserRole,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,careSpaceName: null == careSpaceName ? _self.careSpaceName : careSpaceName // ignore: cast_nullable_to_non_nullable
as String,familyCode: null == familyCode ? _self.familyCode : familyCode // ignore: cast_nullable_to_non_nullable
as String,health: freezed == health ? _self.health : health // ignore: cast_nullable_to_non_nullable
as ElderlyHealth?,
  ));
}
/// Create a copy of MyProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ElderlyHealthCopyWith<$Res>? get health {
    if (_self.health == null) {
    return null;
  }

  return $ElderlyHealthCopyWith<$Res>(_self.health!, (value) {
    return _then(_self.copyWith(health: value));
  });
}
}


/// Adds pattern-matching-related methods to [MyProfile].
extension MyProfilePatterns on MyProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyProfile value)  $default,){
final _that = this;
switch (_that) {
case _MyProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyProfile value)?  $default,){
final _that = this;
switch (_that) {
case _MyProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String email,  UserRole role,  String firstName,  String lastName,  String phone,  String careSpaceName,  String familyCode,  ElderlyHealth? health)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyProfile() when $default != null:
return $default(_that.email,_that.role,_that.firstName,_that.lastName,_that.phone,_that.careSpaceName,_that.familyCode,_that.health);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String email,  UserRole role,  String firstName,  String lastName,  String phone,  String careSpaceName,  String familyCode,  ElderlyHealth? health)  $default,) {final _that = this;
switch (_that) {
case _MyProfile():
return $default(_that.email,_that.role,_that.firstName,_that.lastName,_that.phone,_that.careSpaceName,_that.familyCode,_that.health);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String email,  UserRole role,  String firstName,  String lastName,  String phone,  String careSpaceName,  String familyCode,  ElderlyHealth? health)?  $default,) {final _that = this;
switch (_that) {
case _MyProfile() when $default != null:
return $default(_that.email,_that.role,_that.firstName,_that.lastName,_that.phone,_that.careSpaceName,_that.familyCode,_that.health);case _:
  return null;

}
}

}

/// @nodoc


class _MyProfile implements MyProfile {
  const _MyProfile({required this.email, required this.role, this.firstName = '', this.lastName = '', this.phone = '', this.careSpaceName = '', this.familyCode = '', this.health});
  

@override final  String email;
@override final  UserRole role;
@override@JsonKey() final  String firstName;
@override@JsonKey() final  String lastName;
@override@JsonKey() final  String phone;
@override@JsonKey() final  String careSpaceName;
@override@JsonKey() final  String familyCode;
/// Only for elderly people.
@override final  ElderlyHealth? health;

/// Create a copy of MyProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyProfileCopyWith<_MyProfile> get copyWith => __$MyProfileCopyWithImpl<_MyProfile>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyProfile&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.careSpaceName, careSpaceName) || other.careSpaceName == careSpaceName)&&(identical(other.familyCode, familyCode) || other.familyCode == familyCode)&&(identical(other.health, health) || other.health == health));
}


@override
int get hashCode => Object.hash(runtimeType,email,role,firstName,lastName,phone,careSpaceName,familyCode,health);

@override
String toString() {
  return 'MyProfile(email: $email, role: $role, firstName: $firstName, lastName: $lastName, phone: $phone, careSpaceName: $careSpaceName, familyCode: $familyCode, health: $health)';
}


}

/// @nodoc
abstract mixin class _$MyProfileCopyWith<$Res> implements $MyProfileCopyWith<$Res> {
  factory _$MyProfileCopyWith(_MyProfile value, $Res Function(_MyProfile) _then) = __$MyProfileCopyWithImpl;
@override @useResult
$Res call({
 String email, UserRole role, String firstName, String lastName, String phone, String careSpaceName, String familyCode, ElderlyHealth? health
});


@override $ElderlyHealthCopyWith<$Res>? get health;

}
/// @nodoc
class __$MyProfileCopyWithImpl<$Res>
    implements _$MyProfileCopyWith<$Res> {
  __$MyProfileCopyWithImpl(this._self, this._then);

  final _MyProfile _self;
  final $Res Function(_MyProfile) _then;

/// Create a copy of MyProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? email = null,Object? role = null,Object? firstName = null,Object? lastName = null,Object? phone = null,Object? careSpaceName = null,Object? familyCode = null,Object? health = freezed,}) {
  return _then(_MyProfile(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UserRole,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,careSpaceName: null == careSpaceName ? _self.careSpaceName : careSpaceName // ignore: cast_nullable_to_non_nullable
as String,familyCode: null == familyCode ? _self.familyCode : familyCode // ignore: cast_nullable_to_non_nullable
as String,health: freezed == health ? _self.health : health // ignore: cast_nullable_to_non_nullable
as ElderlyHealth?,
  ));
}

/// Create a copy of MyProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ElderlyHealthCopyWith<$Res>? get health {
    if (_self.health == null) {
    return null;
  }

  return $ElderlyHealthCopyWith<$Res>(_self.health!, (value) {
    return _then(_self.copyWith(health: value));
  });
}
}

// dart format on
