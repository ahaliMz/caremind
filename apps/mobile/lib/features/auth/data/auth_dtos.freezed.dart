// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserDto {

@JsonKey(fromJson: _readId) int get id; String get email; String get role; String? get firstName; String? get lastName; String? get phone;
/// Create a copy of UserDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserDtoCopyWith<UserDto> get copyWith => _$UserDtoCopyWithImpl<UserDto>(this as UserDto, _$identity);

  /// Serializes this UserDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserDto&&(identical(other.id, id) || other.id == id)&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,email,role,firstName,lastName,phone);

@override
String toString() {
  return 'UserDto(id: $id, email: $email, role: $role, firstName: $firstName, lastName: $lastName, phone: $phone)';
}


}

/// @nodoc
abstract mixin class $UserDtoCopyWith<$Res>  {
  factory $UserDtoCopyWith(UserDto value, $Res Function(UserDto) _then) = _$UserDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _readId) int id, String email, String role, String? firstName, String? lastName, String? phone
});




}
/// @nodoc
class _$UserDtoCopyWithImpl<$Res>
    implements $UserDtoCopyWith<$Res> {
  _$UserDtoCopyWithImpl(this._self, this._then);

  final UserDto _self;
  final $Res Function(UserDto) _then;

/// Create a copy of UserDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? email = null,Object? role = null,Object? firstName = freezed,Object? lastName = freezed,Object? phone = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserDto].
extension UserDtoPatterns on UserDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserDto value)  $default,){
final _that = this;
switch (_that) {
case _UserDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserDto value)?  $default,){
final _that = this;
switch (_that) {
case _UserDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _readId)  int id,  String email,  String role,  String? firstName,  String? lastName,  String? phone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserDto() when $default != null:
return $default(_that.id,_that.email,_that.role,_that.firstName,_that.lastName,_that.phone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _readId)  int id,  String email,  String role,  String? firstName,  String? lastName,  String? phone)  $default,) {final _that = this;
switch (_that) {
case _UserDto():
return $default(_that.id,_that.email,_that.role,_that.firstName,_that.lastName,_that.phone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _readId)  int id,  String email,  String role,  String? firstName,  String? lastName,  String? phone)?  $default,) {final _that = this;
switch (_that) {
case _UserDto() when $default != null:
return $default(_that.id,_that.email,_that.role,_that.firstName,_that.lastName,_that.phone);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _UserDto extends UserDto {
  const _UserDto({@JsonKey(fromJson: _readId) required this.id, this.email = '', this.role = '', this.firstName, this.lastName, this.phone}): super._();
  factory _UserDto.fromJson(Map<String, dynamic> json) => _$UserDtoFromJson(json);

@override@JsonKey(fromJson: _readId) final  int id;
@override@JsonKey() final  String email;
@override@JsonKey() final  String role;
@override final  String? firstName;
@override final  String? lastName;
@override final  String? phone;

/// Create a copy of UserDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserDtoCopyWith<_UserDto> get copyWith => __$UserDtoCopyWithImpl<_UserDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserDto&&(identical(other.id, id) || other.id == id)&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,email,role,firstName,lastName,phone);

@override
String toString() {
  return 'UserDto(id: $id, email: $email, role: $role, firstName: $firstName, lastName: $lastName, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$UserDtoCopyWith<$Res> implements $UserDtoCopyWith<$Res> {
  factory _$UserDtoCopyWith(_UserDto value, $Res Function(_UserDto) _then) = __$UserDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _readId) int id, String email, String role, String? firstName, String? lastName, String? phone
});




}
/// @nodoc
class __$UserDtoCopyWithImpl<$Res>
    implements _$UserDtoCopyWith<$Res> {
  __$UserDtoCopyWithImpl(this._self, this._then);

  final _UserDto _self;
  final $Res Function(_UserDto) _then;

/// Create a copy of UserDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? email = null,Object? role = null,Object? firstName = freezed,Object? lastName = freezed,Object? phone = freezed,}) {
  return _then(_UserDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SessionResponseDto {

 String? get accessToken; String? get refreshToken; Map<String, dynamic>? get user;
/// Create a copy of SessionResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionResponseDtoCopyWith<SessionResponseDto> get copyWith => _$SessionResponseDtoCopyWithImpl<SessionResponseDto>(this as SessionResponseDto, _$identity);

  /// Serializes this SessionResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionResponseDto&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&const DeepCollectionEquality().equals(other.user, user));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,accessToken,refreshToken,const DeepCollectionEquality().hash(user));

@override
String toString() {
  return 'SessionResponseDto(accessToken: $accessToken, refreshToken: $refreshToken, user: $user)';
}


}

/// @nodoc
abstract mixin class $SessionResponseDtoCopyWith<$Res>  {
  factory $SessionResponseDtoCopyWith(SessionResponseDto value, $Res Function(SessionResponseDto) _then) = _$SessionResponseDtoCopyWithImpl;
@useResult
$Res call({
 String? accessToken, String? refreshToken, Map<String, dynamic>? user
});




}
/// @nodoc
class _$SessionResponseDtoCopyWithImpl<$Res>
    implements $SessionResponseDtoCopyWith<$Res> {
  _$SessionResponseDtoCopyWithImpl(this._self, this._then);

  final SessionResponseDto _self;
  final $Res Function(SessionResponseDto) _then;

/// Create a copy of SessionResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accessToken = freezed,Object? refreshToken = freezed,Object? user = freezed,}) {
  return _then(_self.copyWith(
accessToken: freezed == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String?,refreshToken: freezed == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [SessionResponseDto].
extension SessionResponseDtoPatterns on SessionResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SessionResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SessionResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SessionResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _SessionResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SessionResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _SessionResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? accessToken,  String? refreshToken,  Map<String, dynamic>? user)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SessionResponseDto() when $default != null:
return $default(_that.accessToken,_that.refreshToken,_that.user);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? accessToken,  String? refreshToken,  Map<String, dynamic>? user)  $default,) {final _that = this;
switch (_that) {
case _SessionResponseDto():
return $default(_that.accessToken,_that.refreshToken,_that.user);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? accessToken,  String? refreshToken,  Map<String, dynamic>? user)?  $default,) {final _that = this;
switch (_that) {
case _SessionResponseDto() when $default != null:
return $default(_that.accessToken,_that.refreshToken,_that.user);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SessionResponseDto implements SessionResponseDto {
  const _SessionResponseDto({this.accessToken, this.refreshToken, final  Map<String, dynamic>? user}): _user = user;
  factory _SessionResponseDto.fromJson(Map<String, dynamic> json) => _$SessionResponseDtoFromJson(json);

@override final  String? accessToken;
@override final  String? refreshToken;
 final  Map<String, dynamic>? _user;
@override Map<String, dynamic>? get user {
  final value = _user;
  if (value == null) return null;
  if (_user is EqualUnmodifiableMapView) return _user;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of SessionResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionResponseDtoCopyWith<_SessionResponseDto> get copyWith => __$SessionResponseDtoCopyWithImpl<_SessionResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SessionResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionResponseDto&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&const DeepCollectionEquality().equals(other._user, _user));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,accessToken,refreshToken,const DeepCollectionEquality().hash(_user));

@override
String toString() {
  return 'SessionResponseDto(accessToken: $accessToken, refreshToken: $refreshToken, user: $user)';
}


}

/// @nodoc
abstract mixin class _$SessionResponseDtoCopyWith<$Res> implements $SessionResponseDtoCopyWith<$Res> {
  factory _$SessionResponseDtoCopyWith(_SessionResponseDto value, $Res Function(_SessionResponseDto) _then) = __$SessionResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String? accessToken, String? refreshToken, Map<String, dynamic>? user
});




}
/// @nodoc
class __$SessionResponseDtoCopyWithImpl<$Res>
    implements _$SessionResponseDtoCopyWith<$Res> {
  __$SessionResponseDtoCopyWithImpl(this._self, this._then);

  final _SessionResponseDto _self;
  final $Res Function(_SessionResponseDto) _then;

/// Create a copy of SessionResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accessToken = freezed,Object? refreshToken = freezed,Object? user = freezed,}) {
  return _then(_SessionResponseDto(
accessToken: freezed == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String?,refreshToken: freezed == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String?,user: freezed == user ? _self._user : user // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}


/// @nodoc
mixin _$ResetRequestDto {

 bool get emailSent; bool get caregiverNotified;
/// Create a copy of ResetRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResetRequestDtoCopyWith<ResetRequestDto> get copyWith => _$ResetRequestDtoCopyWithImpl<ResetRequestDto>(this as ResetRequestDto, _$identity);

  /// Serializes this ResetRequestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResetRequestDto&&(identical(other.emailSent, emailSent) || other.emailSent == emailSent)&&(identical(other.caregiverNotified, caregiverNotified) || other.caregiverNotified == caregiverNotified));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,emailSent,caregiverNotified);

@override
String toString() {
  return 'ResetRequestDto(emailSent: $emailSent, caregiverNotified: $caregiverNotified)';
}


}

/// @nodoc
abstract mixin class $ResetRequestDtoCopyWith<$Res>  {
  factory $ResetRequestDtoCopyWith(ResetRequestDto value, $Res Function(ResetRequestDto) _then) = _$ResetRequestDtoCopyWithImpl;
@useResult
$Res call({
 bool emailSent, bool caregiverNotified
});




}
/// @nodoc
class _$ResetRequestDtoCopyWithImpl<$Res>
    implements $ResetRequestDtoCopyWith<$Res> {
  _$ResetRequestDtoCopyWithImpl(this._self, this._then);

  final ResetRequestDto _self;
  final $Res Function(ResetRequestDto) _then;

/// Create a copy of ResetRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? emailSent = null,Object? caregiverNotified = null,}) {
  return _then(_self.copyWith(
emailSent: null == emailSent ? _self.emailSent : emailSent // ignore: cast_nullable_to_non_nullable
as bool,caregiverNotified: null == caregiverNotified ? _self.caregiverNotified : caregiverNotified // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ResetRequestDto].
extension ResetRequestDtoPatterns on ResetRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ResetRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ResetRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ResetRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _ResetRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ResetRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _ResetRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool emailSent,  bool caregiverNotified)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ResetRequestDto() when $default != null:
return $default(_that.emailSent,_that.caregiverNotified);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool emailSent,  bool caregiverNotified)  $default,) {final _that = this;
switch (_that) {
case _ResetRequestDto():
return $default(_that.emailSent,_that.caregiverNotified);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool emailSent,  bool caregiverNotified)?  $default,) {final _that = this;
switch (_that) {
case _ResetRequestDto() when $default != null:
return $default(_that.emailSent,_that.caregiverNotified);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ResetRequestDto extends ResetRequestDto {
  const _ResetRequestDto({this.emailSent = false, this.caregiverNotified = false}): super._();
  factory _ResetRequestDto.fromJson(Map<String, dynamic> json) => _$ResetRequestDtoFromJson(json);

@override@JsonKey() final  bool emailSent;
@override@JsonKey() final  bool caregiverNotified;

/// Create a copy of ResetRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResetRequestDtoCopyWith<_ResetRequestDto> get copyWith => __$ResetRequestDtoCopyWithImpl<_ResetRequestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ResetRequestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResetRequestDto&&(identical(other.emailSent, emailSent) || other.emailSent == emailSent)&&(identical(other.caregiverNotified, caregiverNotified) || other.caregiverNotified == caregiverNotified));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,emailSent,caregiverNotified);

@override
String toString() {
  return 'ResetRequestDto(emailSent: $emailSent, caregiverNotified: $caregiverNotified)';
}


}

/// @nodoc
abstract mixin class _$ResetRequestDtoCopyWith<$Res> implements $ResetRequestDtoCopyWith<$Res> {
  factory _$ResetRequestDtoCopyWith(_ResetRequestDto value, $Res Function(_ResetRequestDto) _then) = __$ResetRequestDtoCopyWithImpl;
@override @useResult
$Res call({
 bool emailSent, bool caregiverNotified
});




}
/// @nodoc
class __$ResetRequestDtoCopyWithImpl<$Res>
    implements _$ResetRequestDtoCopyWith<$Res> {
  __$ResetRequestDtoCopyWithImpl(this._self, this._then);

  final _ResetRequestDto _self;
  final $Res Function(_ResetRequestDto) _then;

/// Create a copy of ResetRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? emailSent = null,Object? caregiverNotified = null,}) {
  return _then(_ResetRequestDto(
emailSent: null == emailSent ? _self.emailSent : emailSent // ignore: cast_nullable_to_non_nullable
as bool,caregiverNotified: null == caregiverNotified ? _self.caregiverNotified : caregiverNotified // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
