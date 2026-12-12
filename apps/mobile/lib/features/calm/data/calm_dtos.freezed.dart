// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'calm_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CalmContactDto {

 String get name; String? get kind; String? get phone;
/// Create a copy of CalmContactDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CalmContactDtoCopyWith<CalmContactDto> get copyWith => _$CalmContactDtoCopyWithImpl<CalmContactDto>(this as CalmContactDto, _$identity);

  /// Serializes this CalmContactDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CalmContactDto&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,kind,phone);

@override
String toString() {
  return 'CalmContactDto(name: $name, kind: $kind, phone: $phone)';
}


}

/// @nodoc
abstract mixin class $CalmContactDtoCopyWith<$Res>  {
  factory $CalmContactDtoCopyWith(CalmContactDto value, $Res Function(CalmContactDto) _then) = _$CalmContactDtoCopyWithImpl;
@useResult
$Res call({
 String name, String? kind, String? phone
});




}
/// @nodoc
class _$CalmContactDtoCopyWithImpl<$Res>
    implements $CalmContactDtoCopyWith<$Res> {
  _$CalmContactDtoCopyWithImpl(this._self, this._then);

  final CalmContactDto _self;
  final $Res Function(CalmContactDto) _then;

/// Create a copy of CalmContactDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? kind = freezed,Object? phone = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CalmContactDto].
extension CalmContactDtoPatterns on CalmContactDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CalmContactDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CalmContactDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CalmContactDto value)  $default,){
final _that = this;
switch (_that) {
case _CalmContactDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CalmContactDto value)?  $default,){
final _that = this;
switch (_that) {
case _CalmContactDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String? kind,  String? phone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CalmContactDto() when $default != null:
return $default(_that.name,_that.kind,_that.phone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String? kind,  String? phone)  $default,) {final _that = this;
switch (_that) {
case _CalmContactDto():
return $default(_that.name,_that.kind,_that.phone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String? kind,  String? phone)?  $default,) {final _that = this;
switch (_that) {
case _CalmContactDto() when $default != null:
return $default(_that.name,_that.kind,_that.phone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CalmContactDto implements CalmContactDto {
  const _CalmContactDto({this.name = '', this.kind, this.phone});
  factory _CalmContactDto.fromJson(Map<String, dynamic> json) => _$CalmContactDtoFromJson(json);

@override@JsonKey() final  String name;
@override final  String? kind;
@override final  String? phone;

/// Create a copy of CalmContactDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CalmContactDtoCopyWith<_CalmContactDto> get copyWith => __$CalmContactDtoCopyWithImpl<_CalmContactDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CalmContactDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CalmContactDto&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,kind,phone);

@override
String toString() {
  return 'CalmContactDto(name: $name, kind: $kind, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$CalmContactDtoCopyWith<$Res> implements $CalmContactDtoCopyWith<$Res> {
  factory _$CalmContactDtoCopyWith(_CalmContactDto value, $Res Function(_CalmContactDto) _then) = __$CalmContactDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, String? kind, String? phone
});




}
/// @nodoc
class __$CalmContactDtoCopyWithImpl<$Res>
    implements _$CalmContactDtoCopyWith<$Res> {
  __$CalmContactDtoCopyWithImpl(this._self, this._then);

  final _CalmContactDto _self;
  final $Res Function(_CalmContactDto) _then;

/// Create a copy of CalmContactDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? kind = freezed,Object? phone = freezed,}) {
  return _then(_CalmContactDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$OrientationDto {

 String get name; List<CalmContactDto> get family;
/// Create a copy of OrientationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrientationDtoCopyWith<OrientationDto> get copyWith => _$OrientationDtoCopyWithImpl<OrientationDto>(this as OrientationDto, _$identity);

  /// Serializes this OrientationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrientationDto&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.family, family));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,const DeepCollectionEquality().hash(family));

@override
String toString() {
  return 'OrientationDto(name: $name, family: $family)';
}


}

/// @nodoc
abstract mixin class $OrientationDtoCopyWith<$Res>  {
  factory $OrientationDtoCopyWith(OrientationDto value, $Res Function(OrientationDto) _then) = _$OrientationDtoCopyWithImpl;
@useResult
$Res call({
 String name, List<CalmContactDto> family
});




}
/// @nodoc
class _$OrientationDtoCopyWithImpl<$Res>
    implements $OrientationDtoCopyWith<$Res> {
  _$OrientationDtoCopyWithImpl(this._self, this._then);

  final OrientationDto _self;
  final $Res Function(OrientationDto) _then;

/// Create a copy of OrientationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? family = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,family: null == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as List<CalmContactDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [OrientationDto].
extension OrientationDtoPatterns on OrientationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrientationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrientationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrientationDto value)  $default,){
final _that = this;
switch (_that) {
case _OrientationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrientationDto value)?  $default,){
final _that = this;
switch (_that) {
case _OrientationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  List<CalmContactDto> family)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrientationDto() when $default != null:
return $default(_that.name,_that.family);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  List<CalmContactDto> family)  $default,) {final _that = this;
switch (_that) {
case _OrientationDto():
return $default(_that.name,_that.family);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  List<CalmContactDto> family)?  $default,) {final _that = this;
switch (_that) {
case _OrientationDto() when $default != null:
return $default(_that.name,_that.family);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrientationDto extends OrientationDto {
  const _OrientationDto({this.name = '', final  List<CalmContactDto> family = const <CalmContactDto>[]}): _family = family,super._();
  factory _OrientationDto.fromJson(Map<String, dynamic> json) => _$OrientationDtoFromJson(json);

@override@JsonKey() final  String name;
 final  List<CalmContactDto> _family;
@override@JsonKey() List<CalmContactDto> get family {
  if (_family is EqualUnmodifiableListView) return _family;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_family);
}


/// Create a copy of OrientationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrientationDtoCopyWith<_OrientationDto> get copyWith => __$OrientationDtoCopyWithImpl<_OrientationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrientationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrientationDto&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other._family, _family));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,const DeepCollectionEquality().hash(_family));

@override
String toString() {
  return 'OrientationDto(name: $name, family: $family)';
}


}

/// @nodoc
abstract mixin class _$OrientationDtoCopyWith<$Res> implements $OrientationDtoCopyWith<$Res> {
  factory _$OrientationDtoCopyWith(_OrientationDto value, $Res Function(_OrientationDto) _then) = __$OrientationDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, List<CalmContactDto> family
});




}
/// @nodoc
class __$OrientationDtoCopyWithImpl<$Res>
    implements _$OrientationDtoCopyWith<$Res> {
  __$OrientationDtoCopyWithImpl(this._self, this._then);

  final _OrientationDto _self;
  final $Res Function(_OrientationDto) _then;

/// Create a copy of OrientationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? family = null,}) {
  return _then(_OrientationDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,family: null == family ? _self._family : family // ignore: cast_nullable_to_non_nullable
as List<CalmContactDto>,
  ));
}


}

// dart format on
