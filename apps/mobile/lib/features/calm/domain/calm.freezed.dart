// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'calm.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CalmContact {

 String get name; ContactKind get kind; String? get phone;
/// Create a copy of CalmContact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CalmContactCopyWith<CalmContact> get copyWith => _$CalmContactCopyWithImpl<CalmContact>(this as CalmContact, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CalmContact&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.phone, phone) || other.phone == phone));
}


@override
int get hashCode => Object.hash(runtimeType,name,kind,phone);

@override
String toString() {
  return 'CalmContact(name: $name, kind: $kind, phone: $phone)';
}


}

/// @nodoc
abstract mixin class $CalmContactCopyWith<$Res>  {
  factory $CalmContactCopyWith(CalmContact value, $Res Function(CalmContact) _then) = _$CalmContactCopyWithImpl;
@useResult
$Res call({
 String name, ContactKind kind, String? phone
});




}
/// @nodoc
class _$CalmContactCopyWithImpl<$Res>
    implements $CalmContactCopyWith<$Res> {
  _$CalmContactCopyWithImpl(this._self, this._then);

  final CalmContact _self;
  final $Res Function(CalmContact) _then;

/// Create a copy of CalmContact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? kind = null,Object? phone = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ContactKind,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CalmContact].
extension CalmContactPatterns on CalmContact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CalmContact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CalmContact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CalmContact value)  $default,){
final _that = this;
switch (_that) {
case _CalmContact():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CalmContact value)?  $default,){
final _that = this;
switch (_that) {
case _CalmContact() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  ContactKind kind,  String? phone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CalmContact() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  ContactKind kind,  String? phone)  $default,) {final _that = this;
switch (_that) {
case _CalmContact():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  ContactKind kind,  String? phone)?  $default,) {final _that = this;
switch (_that) {
case _CalmContact() when $default != null:
return $default(_that.name,_that.kind,_that.phone);case _:
  return null;

}
}

}

/// @nodoc


class _CalmContact implements CalmContact {
  const _CalmContact({required this.name, required this.kind, this.phone});
  

@override final  String name;
@override final  ContactKind kind;
@override final  String? phone;

/// Create a copy of CalmContact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CalmContactCopyWith<_CalmContact> get copyWith => __$CalmContactCopyWithImpl<_CalmContact>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CalmContact&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.phone, phone) || other.phone == phone));
}


@override
int get hashCode => Object.hash(runtimeType,name,kind,phone);

@override
String toString() {
  return 'CalmContact(name: $name, kind: $kind, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$CalmContactCopyWith<$Res> implements $CalmContactCopyWith<$Res> {
  factory _$CalmContactCopyWith(_CalmContact value, $Res Function(_CalmContact) _then) = __$CalmContactCopyWithImpl;
@override @useResult
$Res call({
 String name, ContactKind kind, String? phone
});




}
/// @nodoc
class __$CalmContactCopyWithImpl<$Res>
    implements _$CalmContactCopyWith<$Res> {
  __$CalmContactCopyWithImpl(this._self, this._then);

  final _CalmContact _self;
  final $Res Function(_CalmContact) _then;

/// Create a copy of CalmContact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? kind = null,Object? phone = freezed,}) {
  return _then(_CalmContact(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ContactKind,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$CalmOrientation {

 String get name; List<CalmContact> get contacts;/// Built from what the phone saved earlier, because the server was unreachable.
 bool get fromCache;
/// Create a copy of CalmOrientation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CalmOrientationCopyWith<CalmOrientation> get copyWith => _$CalmOrientationCopyWithImpl<CalmOrientation>(this as CalmOrientation, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CalmOrientation&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.contacts, contacts)&&(identical(other.fromCache, fromCache) || other.fromCache == fromCache));
}


@override
int get hashCode => Object.hash(runtimeType,name,const DeepCollectionEquality().hash(contacts),fromCache);

@override
String toString() {
  return 'CalmOrientation(name: $name, contacts: $contacts, fromCache: $fromCache)';
}


}

/// @nodoc
abstract mixin class $CalmOrientationCopyWith<$Res>  {
  factory $CalmOrientationCopyWith(CalmOrientation value, $Res Function(CalmOrientation) _then) = _$CalmOrientationCopyWithImpl;
@useResult
$Res call({
 String name, List<CalmContact> contacts, bool fromCache
});




}
/// @nodoc
class _$CalmOrientationCopyWithImpl<$Res>
    implements $CalmOrientationCopyWith<$Res> {
  _$CalmOrientationCopyWithImpl(this._self, this._then);

  final CalmOrientation _self;
  final $Res Function(CalmOrientation) _then;

/// Create a copy of CalmOrientation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? contacts = null,Object? fromCache = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,contacts: null == contacts ? _self.contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<CalmContact>,fromCache: null == fromCache ? _self.fromCache : fromCache // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CalmOrientation].
extension CalmOrientationPatterns on CalmOrientation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CalmOrientation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CalmOrientation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CalmOrientation value)  $default,){
final _that = this;
switch (_that) {
case _CalmOrientation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CalmOrientation value)?  $default,){
final _that = this;
switch (_that) {
case _CalmOrientation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  List<CalmContact> contacts,  bool fromCache)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CalmOrientation() when $default != null:
return $default(_that.name,_that.contacts,_that.fromCache);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  List<CalmContact> contacts,  bool fromCache)  $default,) {final _that = this;
switch (_that) {
case _CalmOrientation():
return $default(_that.name,_that.contacts,_that.fromCache);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  List<CalmContact> contacts,  bool fromCache)?  $default,) {final _that = this;
switch (_that) {
case _CalmOrientation() when $default != null:
return $default(_that.name,_that.contacts,_that.fromCache);case _:
  return null;

}
}

}

/// @nodoc


class _CalmOrientation implements CalmOrientation {
  const _CalmOrientation({this.name = '', final  List<CalmContact> contacts = const <CalmContact>[], this.fromCache = false}): _contacts = contacts;
  

@override@JsonKey() final  String name;
 final  List<CalmContact> _contacts;
@override@JsonKey() List<CalmContact> get contacts {
  if (_contacts is EqualUnmodifiableListView) return _contacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contacts);
}

/// Built from what the phone saved earlier, because the server was unreachable.
@override@JsonKey() final  bool fromCache;

/// Create a copy of CalmOrientation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CalmOrientationCopyWith<_CalmOrientation> get copyWith => __$CalmOrientationCopyWithImpl<_CalmOrientation>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CalmOrientation&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other._contacts, _contacts)&&(identical(other.fromCache, fromCache) || other.fromCache == fromCache));
}


@override
int get hashCode => Object.hash(runtimeType,name,const DeepCollectionEquality().hash(_contacts),fromCache);

@override
String toString() {
  return 'CalmOrientation(name: $name, contacts: $contacts, fromCache: $fromCache)';
}


}

/// @nodoc
abstract mixin class _$CalmOrientationCopyWith<$Res> implements $CalmOrientationCopyWith<$Res> {
  factory _$CalmOrientationCopyWith(_CalmOrientation value, $Res Function(_CalmOrientation) _then) = __$CalmOrientationCopyWithImpl;
@override @useResult
$Res call({
 String name, List<CalmContact> contacts, bool fromCache
});




}
/// @nodoc
class __$CalmOrientationCopyWithImpl<$Res>
    implements _$CalmOrientationCopyWith<$Res> {
  __$CalmOrientationCopyWithImpl(this._self, this._then);

  final _CalmOrientation _self;
  final $Res Function(_CalmOrientation) _then;

/// Create a copy of CalmOrientation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? contacts = null,Object? fromCache = null,}) {
  return _then(_CalmOrientation(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,contacts: null == contacts ? _self._contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<CalmContact>,fromCache: null == fromCache ? _self.fromCache : fromCache // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
