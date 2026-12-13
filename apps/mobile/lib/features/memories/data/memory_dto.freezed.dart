// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'memory_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MemoryDto {

@JsonKey(fromJson: _intOrNull) int? get id;@JsonKey(fromJson: _text) String get rawText;@JsonKey(fromJson: _text) String get category;@JsonKey(fromJson: _text) String get imageData;@JsonKey(fromJson: _intOrNull) int? get elderlyId;@JsonKey(fromJson: _text) String get elderlyFirstName;@JsonKey(fromJson: _text) String get elderlyLastName;@JsonKey(fromJson: _text) String get creatorRole;
/// Create a copy of MemoryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemoryDtoCopyWith<MemoryDto> get copyWith => _$MemoryDtoCopyWithImpl<MemoryDto>(this as MemoryDto, _$identity);

  /// Serializes this MemoryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemoryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.rawText, rawText) || other.rawText == rawText)&&(identical(other.category, category) || other.category == category)&&(identical(other.imageData, imageData) || other.imageData == imageData)&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.elderlyFirstName, elderlyFirstName) || other.elderlyFirstName == elderlyFirstName)&&(identical(other.elderlyLastName, elderlyLastName) || other.elderlyLastName == elderlyLastName)&&(identical(other.creatorRole, creatorRole) || other.creatorRole == creatorRole));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,rawText,category,imageData,elderlyId,elderlyFirstName,elderlyLastName,creatorRole);

@override
String toString() {
  return 'MemoryDto(id: $id, rawText: $rawText, category: $category, imageData: $imageData, elderlyId: $elderlyId, elderlyFirstName: $elderlyFirstName, elderlyLastName: $elderlyLastName, creatorRole: $creatorRole)';
}


}

/// @nodoc
abstract mixin class $MemoryDtoCopyWith<$Res>  {
  factory $MemoryDtoCopyWith(MemoryDto value, $Res Function(MemoryDto) _then) = _$MemoryDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _intOrNull) int? id,@JsonKey(fromJson: _text) String rawText,@JsonKey(fromJson: _text) String category,@JsonKey(fromJson: _text) String imageData,@JsonKey(fromJson: _intOrNull) int? elderlyId,@JsonKey(fromJson: _text) String elderlyFirstName,@JsonKey(fromJson: _text) String elderlyLastName,@JsonKey(fromJson: _text) String creatorRole
});




}
/// @nodoc
class _$MemoryDtoCopyWithImpl<$Res>
    implements $MemoryDtoCopyWith<$Res> {
  _$MemoryDtoCopyWithImpl(this._self, this._then);

  final MemoryDto _self;
  final $Res Function(MemoryDto) _then;

/// Create a copy of MemoryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? rawText = null,Object? category = null,Object? imageData = null,Object? elderlyId = freezed,Object? elderlyFirstName = null,Object? elderlyLastName = null,Object? creatorRole = null,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,rawText: null == rawText ? _self.rawText : rawText // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,imageData: null == imageData ? _self.imageData : imageData // ignore: cast_nullable_to_non_nullable
as String,elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,elderlyFirstName: null == elderlyFirstName ? _self.elderlyFirstName : elderlyFirstName // ignore: cast_nullable_to_non_nullable
as String,elderlyLastName: null == elderlyLastName ? _self.elderlyLastName : elderlyLastName // ignore: cast_nullable_to_non_nullable
as String,creatorRole: null == creatorRole ? _self.creatorRole : creatorRole // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MemoryDto].
extension MemoryDtoPatterns on MemoryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemoryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemoryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemoryDto value)  $default,){
final _that = this;
switch (_that) {
case _MemoryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemoryDto value)?  $default,){
final _that = this;
switch (_that) {
case _MemoryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _intOrNull)  int? id, @JsonKey(fromJson: _text)  String rawText, @JsonKey(fromJson: _text)  String category, @JsonKey(fromJson: _text)  String imageData, @JsonKey(fromJson: _intOrNull)  int? elderlyId, @JsonKey(fromJson: _text)  String elderlyFirstName, @JsonKey(fromJson: _text)  String elderlyLastName, @JsonKey(fromJson: _text)  String creatorRole)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemoryDto() when $default != null:
return $default(_that.id,_that.rawText,_that.category,_that.imageData,_that.elderlyId,_that.elderlyFirstName,_that.elderlyLastName,_that.creatorRole);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _intOrNull)  int? id, @JsonKey(fromJson: _text)  String rawText, @JsonKey(fromJson: _text)  String category, @JsonKey(fromJson: _text)  String imageData, @JsonKey(fromJson: _intOrNull)  int? elderlyId, @JsonKey(fromJson: _text)  String elderlyFirstName, @JsonKey(fromJson: _text)  String elderlyLastName, @JsonKey(fromJson: _text)  String creatorRole)  $default,) {final _that = this;
switch (_that) {
case _MemoryDto():
return $default(_that.id,_that.rawText,_that.category,_that.imageData,_that.elderlyId,_that.elderlyFirstName,_that.elderlyLastName,_that.creatorRole);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _intOrNull)  int? id, @JsonKey(fromJson: _text)  String rawText, @JsonKey(fromJson: _text)  String category, @JsonKey(fromJson: _text)  String imageData, @JsonKey(fromJson: _intOrNull)  int? elderlyId, @JsonKey(fromJson: _text)  String elderlyFirstName, @JsonKey(fromJson: _text)  String elderlyLastName, @JsonKey(fromJson: _text)  String creatorRole)?  $default,) {final _that = this;
switch (_that) {
case _MemoryDto() when $default != null:
return $default(_that.id,_that.rawText,_that.category,_that.imageData,_that.elderlyId,_that.elderlyFirstName,_that.elderlyLastName,_that.creatorRole);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _MemoryDto extends MemoryDto {
  const _MemoryDto({@JsonKey(fromJson: _intOrNull) this.id, @JsonKey(fromJson: _text) this.rawText = '', @JsonKey(fromJson: _text) this.category = '', @JsonKey(fromJson: _text) this.imageData = '', @JsonKey(fromJson: _intOrNull) this.elderlyId, @JsonKey(fromJson: _text) this.elderlyFirstName = '', @JsonKey(fromJson: _text) this.elderlyLastName = '', @JsonKey(fromJson: _text) this.creatorRole = ''}): super._();
  factory _MemoryDto.fromJson(Map<String, dynamic> json) => _$MemoryDtoFromJson(json);

@override@JsonKey(fromJson: _intOrNull) final  int? id;
@override@JsonKey(fromJson: _text) final  String rawText;
@override@JsonKey(fromJson: _text) final  String category;
@override@JsonKey(fromJson: _text) final  String imageData;
@override@JsonKey(fromJson: _intOrNull) final  int? elderlyId;
@override@JsonKey(fromJson: _text) final  String elderlyFirstName;
@override@JsonKey(fromJson: _text) final  String elderlyLastName;
@override@JsonKey(fromJson: _text) final  String creatorRole;

/// Create a copy of MemoryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemoryDtoCopyWith<_MemoryDto> get copyWith => __$MemoryDtoCopyWithImpl<_MemoryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MemoryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemoryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.rawText, rawText) || other.rawText == rawText)&&(identical(other.category, category) || other.category == category)&&(identical(other.imageData, imageData) || other.imageData == imageData)&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.elderlyFirstName, elderlyFirstName) || other.elderlyFirstName == elderlyFirstName)&&(identical(other.elderlyLastName, elderlyLastName) || other.elderlyLastName == elderlyLastName)&&(identical(other.creatorRole, creatorRole) || other.creatorRole == creatorRole));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,rawText,category,imageData,elderlyId,elderlyFirstName,elderlyLastName,creatorRole);

@override
String toString() {
  return 'MemoryDto(id: $id, rawText: $rawText, category: $category, imageData: $imageData, elderlyId: $elderlyId, elderlyFirstName: $elderlyFirstName, elderlyLastName: $elderlyLastName, creatorRole: $creatorRole)';
}


}

/// @nodoc
abstract mixin class _$MemoryDtoCopyWith<$Res> implements $MemoryDtoCopyWith<$Res> {
  factory _$MemoryDtoCopyWith(_MemoryDto value, $Res Function(_MemoryDto) _then) = __$MemoryDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _intOrNull) int? id,@JsonKey(fromJson: _text) String rawText,@JsonKey(fromJson: _text) String category,@JsonKey(fromJson: _text) String imageData,@JsonKey(fromJson: _intOrNull) int? elderlyId,@JsonKey(fromJson: _text) String elderlyFirstName,@JsonKey(fromJson: _text) String elderlyLastName,@JsonKey(fromJson: _text) String creatorRole
});




}
/// @nodoc
class __$MemoryDtoCopyWithImpl<$Res>
    implements _$MemoryDtoCopyWith<$Res> {
  __$MemoryDtoCopyWithImpl(this._self, this._then);

  final _MemoryDto _self;
  final $Res Function(_MemoryDto) _then;

/// Create a copy of MemoryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? rawText = null,Object? category = null,Object? imageData = null,Object? elderlyId = freezed,Object? elderlyFirstName = null,Object? elderlyLastName = null,Object? creatorRole = null,}) {
  return _then(_MemoryDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,rawText: null == rawText ? _self.rawText : rawText // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,imageData: null == imageData ? _self.imageData : imageData // ignore: cast_nullable_to_non_nullable
as String,elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,elderlyFirstName: null == elderlyFirstName ? _self.elderlyFirstName : elderlyFirstName // ignore: cast_nullable_to_non_nullable
as String,elderlyLastName: null == elderlyLastName ? _self.elderlyLastName : elderlyLastName // ignore: cast_nullable_to_non_nullable
as String,creatorRole: null == creatorRole ? _self.creatorRole : creatorRole // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
