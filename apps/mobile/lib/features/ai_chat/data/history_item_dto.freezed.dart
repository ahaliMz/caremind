// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'history_item_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HistoryItemDto {

 int get id; String get questionText; String get answerText;
/// Create a copy of HistoryItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryItemDtoCopyWith<HistoryItemDto> get copyWith => _$HistoryItemDtoCopyWithImpl<HistoryItemDto>(this as HistoryItemDto, _$identity);

  /// Serializes this HistoryItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.questionText, questionText) || other.questionText == questionText)&&(identical(other.answerText, answerText) || other.answerText == answerText));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,questionText,answerText);

@override
String toString() {
  return 'HistoryItemDto(id: $id, questionText: $questionText, answerText: $answerText)';
}


}

/// @nodoc
abstract mixin class $HistoryItemDtoCopyWith<$Res>  {
  factory $HistoryItemDtoCopyWith(HistoryItemDto value, $Res Function(HistoryItemDto) _then) = _$HistoryItemDtoCopyWithImpl;
@useResult
$Res call({
 int id, String questionText, String answerText
});




}
/// @nodoc
class _$HistoryItemDtoCopyWithImpl<$Res>
    implements $HistoryItemDtoCopyWith<$Res> {
  _$HistoryItemDtoCopyWithImpl(this._self, this._then);

  final HistoryItemDto _self;
  final $Res Function(HistoryItemDto) _then;

/// Create a copy of HistoryItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? questionText = null,Object? answerText = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,questionText: null == questionText ? _self.questionText : questionText // ignore: cast_nullable_to_non_nullable
as String,answerText: null == answerText ? _self.answerText : answerText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HistoryItemDto].
extension HistoryItemDtoPatterns on HistoryItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryItemDto value)  $default,){
final _that = this;
switch (_that) {
case _HistoryItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String questionText,  String answerText)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryItemDto() when $default != null:
return $default(_that.id,_that.questionText,_that.answerText);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String questionText,  String answerText)  $default,) {final _that = this;
switch (_that) {
case _HistoryItemDto():
return $default(_that.id,_that.questionText,_that.answerText);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String questionText,  String answerText)?  $default,) {final _that = this;
switch (_that) {
case _HistoryItemDto() when $default != null:
return $default(_that.id,_that.questionText,_that.answerText);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _HistoryItemDto extends HistoryItemDto {
  const _HistoryItemDto({required this.id, this.questionText = '', this.answerText = ''}): super._();
  factory _HistoryItemDto.fromJson(Map<String, dynamic> json) => _$HistoryItemDtoFromJson(json);

@override final  int id;
@override@JsonKey() final  String questionText;
@override@JsonKey() final  String answerText;

/// Create a copy of HistoryItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryItemDtoCopyWith<_HistoryItemDto> get copyWith => __$HistoryItemDtoCopyWithImpl<_HistoryItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HistoryItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.questionText, questionText) || other.questionText == questionText)&&(identical(other.answerText, answerText) || other.answerText == answerText));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,questionText,answerText);

@override
String toString() {
  return 'HistoryItemDto(id: $id, questionText: $questionText, answerText: $answerText)';
}


}

/// @nodoc
abstract mixin class _$HistoryItemDtoCopyWith<$Res> implements $HistoryItemDtoCopyWith<$Res> {
  factory _$HistoryItemDtoCopyWith(_HistoryItemDto value, $Res Function(_HistoryItemDto) _then) = __$HistoryItemDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String questionText, String answerText
});




}
/// @nodoc
class __$HistoryItemDtoCopyWithImpl<$Res>
    implements _$HistoryItemDtoCopyWith<$Res> {
  __$HistoryItemDtoCopyWithImpl(this._self, this._then);

  final _HistoryItemDto _self;
  final $Res Function(_HistoryItemDto) _then;

/// Create a copy of HistoryItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? questionText = null,Object? answerText = null,}) {
  return _then(_HistoryItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,questionText: null == questionText ? _self.questionText : questionText // ignore: cast_nullable_to_non_nullable
as String,answerText: null == answerText ? _self.answerText : answerText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
