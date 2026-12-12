// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mood_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TodayMoodDto {

 bool get checkedIn; String? get mood;
/// Create a copy of TodayMoodDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodayMoodDtoCopyWith<TodayMoodDto> get copyWith => _$TodayMoodDtoCopyWithImpl<TodayMoodDto>(this as TodayMoodDto, _$identity);

  /// Serializes this TodayMoodDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodayMoodDto&&(identical(other.checkedIn, checkedIn) || other.checkedIn == checkedIn)&&(identical(other.mood, mood) || other.mood == mood));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,checkedIn,mood);

@override
String toString() {
  return 'TodayMoodDto(checkedIn: $checkedIn, mood: $mood)';
}


}

/// @nodoc
abstract mixin class $TodayMoodDtoCopyWith<$Res>  {
  factory $TodayMoodDtoCopyWith(TodayMoodDto value, $Res Function(TodayMoodDto) _then) = _$TodayMoodDtoCopyWithImpl;
@useResult
$Res call({
 bool checkedIn, String? mood
});




}
/// @nodoc
class _$TodayMoodDtoCopyWithImpl<$Res>
    implements $TodayMoodDtoCopyWith<$Res> {
  _$TodayMoodDtoCopyWithImpl(this._self, this._then);

  final TodayMoodDto _self;
  final $Res Function(TodayMoodDto) _then;

/// Create a copy of TodayMoodDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? checkedIn = null,Object? mood = freezed,}) {
  return _then(_self.copyWith(
checkedIn: null == checkedIn ? _self.checkedIn : checkedIn // ignore: cast_nullable_to_non_nullable
as bool,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TodayMoodDto].
extension TodayMoodDtoPatterns on TodayMoodDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TodayMoodDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TodayMoodDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TodayMoodDto value)  $default,){
final _that = this;
switch (_that) {
case _TodayMoodDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TodayMoodDto value)?  $default,){
final _that = this;
switch (_that) {
case _TodayMoodDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool checkedIn,  String? mood)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TodayMoodDto() when $default != null:
return $default(_that.checkedIn,_that.mood);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool checkedIn,  String? mood)  $default,) {final _that = this;
switch (_that) {
case _TodayMoodDto():
return $default(_that.checkedIn,_that.mood);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool checkedIn,  String? mood)?  $default,) {final _that = this;
switch (_that) {
case _TodayMoodDto() when $default != null:
return $default(_that.checkedIn,_that.mood);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _TodayMoodDto extends TodayMoodDto {
  const _TodayMoodDto({this.checkedIn = false, this.mood}): super._();
  factory _TodayMoodDto.fromJson(Map<String, dynamic> json) => _$TodayMoodDtoFromJson(json);

@override@JsonKey() final  bool checkedIn;
@override final  String? mood;

/// Create a copy of TodayMoodDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TodayMoodDtoCopyWith<_TodayMoodDto> get copyWith => __$TodayMoodDtoCopyWithImpl<_TodayMoodDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TodayMoodDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TodayMoodDto&&(identical(other.checkedIn, checkedIn) || other.checkedIn == checkedIn)&&(identical(other.mood, mood) || other.mood == mood));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,checkedIn,mood);

@override
String toString() {
  return 'TodayMoodDto(checkedIn: $checkedIn, mood: $mood)';
}


}

/// @nodoc
abstract mixin class _$TodayMoodDtoCopyWith<$Res> implements $TodayMoodDtoCopyWith<$Res> {
  factory _$TodayMoodDtoCopyWith(_TodayMoodDto value, $Res Function(_TodayMoodDto) _then) = __$TodayMoodDtoCopyWithImpl;
@override @useResult
$Res call({
 bool checkedIn, String? mood
});




}
/// @nodoc
class __$TodayMoodDtoCopyWithImpl<$Res>
    implements _$TodayMoodDtoCopyWith<$Res> {
  __$TodayMoodDtoCopyWithImpl(this._self, this._then);

  final _TodayMoodDto _self;
  final $Res Function(_TodayMoodDto) _then;

/// Create a copy of TodayMoodDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? checkedIn = null,Object? mood = freezed,}) {
  return _then(_TodayMoodDto(
checkedIn: null == checkedIn ? _self.checkedIn : checkedIn // ignore: cast_nullable_to_non_nullable
as bool,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MoodContactDto {

 String get name; String get phone;
/// Create a copy of MoodContactDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoodContactDtoCopyWith<MoodContactDto> get copyWith => _$MoodContactDtoCopyWithImpl<MoodContactDto>(this as MoodContactDto, _$identity);

  /// Serializes this MoodContactDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoodContactDto&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,phone);

@override
String toString() {
  return 'MoodContactDto(name: $name, phone: $phone)';
}


}

/// @nodoc
abstract mixin class $MoodContactDtoCopyWith<$Res>  {
  factory $MoodContactDtoCopyWith(MoodContactDto value, $Res Function(MoodContactDto) _then) = _$MoodContactDtoCopyWithImpl;
@useResult
$Res call({
 String name, String phone
});




}
/// @nodoc
class _$MoodContactDtoCopyWithImpl<$Res>
    implements $MoodContactDtoCopyWith<$Res> {
  _$MoodContactDtoCopyWithImpl(this._self, this._then);

  final MoodContactDto _self;
  final $Res Function(MoodContactDto) _then;

/// Create a copy of MoodContactDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? phone = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MoodContactDto].
extension MoodContactDtoPatterns on MoodContactDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoodContactDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoodContactDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoodContactDto value)  $default,){
final _that = this;
switch (_that) {
case _MoodContactDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoodContactDto value)?  $default,){
final _that = this;
switch (_that) {
case _MoodContactDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String phone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoodContactDto() when $default != null:
return $default(_that.name,_that.phone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String phone)  $default,) {final _that = this;
switch (_that) {
case _MoodContactDto():
return $default(_that.name,_that.phone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String phone)?  $default,) {final _that = this;
switch (_that) {
case _MoodContactDto() when $default != null:
return $default(_that.name,_that.phone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MoodContactDto implements MoodContactDto {
  const _MoodContactDto({this.name = '', this.phone = ''});
  factory _MoodContactDto.fromJson(Map<String, dynamic> json) => _$MoodContactDtoFromJson(json);

@override@JsonKey() final  String name;
@override@JsonKey() final  String phone;

/// Create a copy of MoodContactDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoodContactDtoCopyWith<_MoodContactDto> get copyWith => __$MoodContactDtoCopyWithImpl<_MoodContactDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MoodContactDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoodContactDto&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,phone);

@override
String toString() {
  return 'MoodContactDto(name: $name, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$MoodContactDtoCopyWith<$Res> implements $MoodContactDtoCopyWith<$Res> {
  factory _$MoodContactDtoCopyWith(_MoodContactDto value, $Res Function(_MoodContactDto) _then) = __$MoodContactDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, String phone
});




}
/// @nodoc
class __$MoodContactDtoCopyWithImpl<$Res>
    implements _$MoodContactDtoCopyWith<$Res> {
  __$MoodContactDtoCopyWithImpl(this._self, this._then);

  final _MoodContactDto _self;
  final $Res Function(_MoodContactDto) _then;

/// Create a copy of MoodContactDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phone = null,}) {
  return _then(_MoodContactDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CheckInResponseDto {

 String get mood; String get reply; List<MoodContactDto> get contacts;
/// Create a copy of CheckInResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckInResponseDtoCopyWith<CheckInResponseDto> get copyWith => _$CheckInResponseDtoCopyWithImpl<CheckInResponseDto>(this as CheckInResponseDto, _$identity);

  /// Serializes this CheckInResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckInResponseDto&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.reply, reply) || other.reply == reply)&&const DeepCollectionEquality().equals(other.contacts, contacts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mood,reply,const DeepCollectionEquality().hash(contacts));

@override
String toString() {
  return 'CheckInResponseDto(mood: $mood, reply: $reply, contacts: $contacts)';
}


}

/// @nodoc
abstract mixin class $CheckInResponseDtoCopyWith<$Res>  {
  factory $CheckInResponseDtoCopyWith(CheckInResponseDto value, $Res Function(CheckInResponseDto) _then) = _$CheckInResponseDtoCopyWithImpl;
@useResult
$Res call({
 String mood, String reply, List<MoodContactDto> contacts
});




}
/// @nodoc
class _$CheckInResponseDtoCopyWithImpl<$Res>
    implements $CheckInResponseDtoCopyWith<$Res> {
  _$CheckInResponseDtoCopyWithImpl(this._self, this._then);

  final CheckInResponseDto _self;
  final $Res Function(CheckInResponseDto) _then;

/// Create a copy of CheckInResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mood = null,Object? reply = null,Object? contacts = null,}) {
  return _then(_self.copyWith(
mood: null == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as String,reply: null == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as String,contacts: null == contacts ? _self.contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<MoodContactDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckInResponseDto].
extension CheckInResponseDtoPatterns on CheckInResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckInResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckInResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckInResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _CheckInResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckInResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _CheckInResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mood,  String reply,  List<MoodContactDto> contacts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckInResponseDto() when $default != null:
return $default(_that.mood,_that.reply,_that.contacts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mood,  String reply,  List<MoodContactDto> contacts)  $default,) {final _that = this;
switch (_that) {
case _CheckInResponseDto():
return $default(_that.mood,_that.reply,_that.contacts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mood,  String reply,  List<MoodContactDto> contacts)?  $default,) {final _that = this;
switch (_that) {
case _CheckInResponseDto() when $default != null:
return $default(_that.mood,_that.reply,_that.contacts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CheckInResponseDto extends CheckInResponseDto {
  const _CheckInResponseDto({required this.mood, this.reply = '', final  List<MoodContactDto> contacts = const <MoodContactDto>[]}): _contacts = contacts,super._();
  factory _CheckInResponseDto.fromJson(Map<String, dynamic> json) => _$CheckInResponseDtoFromJson(json);

@override final  String mood;
@override@JsonKey() final  String reply;
 final  List<MoodContactDto> _contacts;
@override@JsonKey() List<MoodContactDto> get contacts {
  if (_contacts is EqualUnmodifiableListView) return _contacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contacts);
}


/// Create a copy of CheckInResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckInResponseDtoCopyWith<_CheckInResponseDto> get copyWith => __$CheckInResponseDtoCopyWithImpl<_CheckInResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CheckInResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckInResponseDto&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.reply, reply) || other.reply == reply)&&const DeepCollectionEquality().equals(other._contacts, _contacts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mood,reply,const DeepCollectionEquality().hash(_contacts));

@override
String toString() {
  return 'CheckInResponseDto(mood: $mood, reply: $reply, contacts: $contacts)';
}


}

/// @nodoc
abstract mixin class _$CheckInResponseDtoCopyWith<$Res> implements $CheckInResponseDtoCopyWith<$Res> {
  factory _$CheckInResponseDtoCopyWith(_CheckInResponseDto value, $Res Function(_CheckInResponseDto) _then) = __$CheckInResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String mood, String reply, List<MoodContactDto> contacts
});




}
/// @nodoc
class __$CheckInResponseDtoCopyWithImpl<$Res>
    implements _$CheckInResponseDtoCopyWith<$Res> {
  __$CheckInResponseDtoCopyWithImpl(this._self, this._then);

  final _CheckInResponseDto _self;
  final $Res Function(_CheckInResponseDto) _then;

/// Create a copy of CheckInResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mood = null,Object? reply = null,Object? contacts = null,}) {
  return _then(_CheckInResponseDto(
mood: null == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as String,reply: null == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as String,contacts: null == contacts ? _self._contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<MoodContactDto>,
  ));
}


}


/// @nodoc
mixin _$MoodDayDto {

 String get date; String? get mood;
/// Create a copy of MoodDayDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoodDayDtoCopyWith<MoodDayDto> get copyWith => _$MoodDayDtoCopyWithImpl<MoodDayDto>(this as MoodDayDto, _$identity);

  /// Serializes this MoodDayDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoodDayDto&&(identical(other.date, date) || other.date == date)&&(identical(other.mood, mood) || other.mood == mood));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,date,mood);

@override
String toString() {
  return 'MoodDayDto(date: $date, mood: $mood)';
}


}

/// @nodoc
abstract mixin class $MoodDayDtoCopyWith<$Res>  {
  factory $MoodDayDtoCopyWith(MoodDayDto value, $Res Function(MoodDayDto) _then) = _$MoodDayDtoCopyWithImpl;
@useResult
$Res call({
 String date, String? mood
});




}
/// @nodoc
class _$MoodDayDtoCopyWithImpl<$Res>
    implements $MoodDayDtoCopyWith<$Res> {
  _$MoodDayDtoCopyWithImpl(this._self, this._then);

  final MoodDayDto _self;
  final $Res Function(MoodDayDto) _then;

/// Create a copy of MoodDayDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? mood = freezed,}) {
  return _then(_self.copyWith(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MoodDayDto].
extension MoodDayDtoPatterns on MoodDayDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoodDayDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoodDayDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoodDayDto value)  $default,){
final _that = this;
switch (_that) {
case _MoodDayDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoodDayDto value)?  $default,){
final _that = this;
switch (_that) {
case _MoodDayDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  String? mood)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoodDayDto() when $default != null:
return $default(_that.date,_that.mood);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  String? mood)  $default,) {final _that = this;
switch (_that) {
case _MoodDayDto():
return $default(_that.date,_that.mood);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  String? mood)?  $default,) {final _that = this;
switch (_that) {
case _MoodDayDto() when $default != null:
return $default(_that.date,_that.mood);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MoodDayDto implements MoodDayDto {
  const _MoodDayDto({required this.date, this.mood});
  factory _MoodDayDto.fromJson(Map<String, dynamic> json) => _$MoodDayDtoFromJson(json);

@override final  String date;
@override final  String? mood;

/// Create a copy of MoodDayDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoodDayDtoCopyWith<_MoodDayDto> get copyWith => __$MoodDayDtoCopyWithImpl<_MoodDayDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MoodDayDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoodDayDto&&(identical(other.date, date) || other.date == date)&&(identical(other.mood, mood) || other.mood == mood));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,date,mood);

@override
String toString() {
  return 'MoodDayDto(date: $date, mood: $mood)';
}


}

/// @nodoc
abstract mixin class _$MoodDayDtoCopyWith<$Res> implements $MoodDayDtoCopyWith<$Res> {
  factory _$MoodDayDtoCopyWith(_MoodDayDto value, $Res Function(_MoodDayDto) _then) = __$MoodDayDtoCopyWithImpl;
@override @useResult
$Res call({
 String date, String? mood
});




}
/// @nodoc
class __$MoodDayDtoCopyWithImpl<$Res>
    implements _$MoodDayDtoCopyWith<$Res> {
  __$MoodDayDtoCopyWithImpl(this._self, this._then);

  final _MoodDayDto _self;
  final $Res Function(_MoodDayDto) _then;

/// Create a copy of MoodDayDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? mood = freezed,}) {
  return _then(_MoodDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MoodTotalsDto {

 int get good; int get okay; int get low;
/// Create a copy of MoodTotalsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoodTotalsDtoCopyWith<MoodTotalsDto> get copyWith => _$MoodTotalsDtoCopyWithImpl<MoodTotalsDto>(this as MoodTotalsDto, _$identity);

  /// Serializes this MoodTotalsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoodTotalsDto&&(identical(other.good, good) || other.good == good)&&(identical(other.okay, okay) || other.okay == okay)&&(identical(other.low, low) || other.low == low));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,good,okay,low);

@override
String toString() {
  return 'MoodTotalsDto(good: $good, okay: $okay, low: $low)';
}


}

/// @nodoc
abstract mixin class $MoodTotalsDtoCopyWith<$Res>  {
  factory $MoodTotalsDtoCopyWith(MoodTotalsDto value, $Res Function(MoodTotalsDto) _then) = _$MoodTotalsDtoCopyWithImpl;
@useResult
$Res call({
 int good, int okay, int low
});




}
/// @nodoc
class _$MoodTotalsDtoCopyWithImpl<$Res>
    implements $MoodTotalsDtoCopyWith<$Res> {
  _$MoodTotalsDtoCopyWithImpl(this._self, this._then);

  final MoodTotalsDto _self;
  final $Res Function(MoodTotalsDto) _then;

/// Create a copy of MoodTotalsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? good = null,Object? okay = null,Object? low = null,}) {
  return _then(_self.copyWith(
good: null == good ? _self.good : good // ignore: cast_nullable_to_non_nullable
as int,okay: null == okay ? _self.okay : okay // ignore: cast_nullable_to_non_nullable
as int,low: null == low ? _self.low : low // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MoodTotalsDto].
extension MoodTotalsDtoPatterns on MoodTotalsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoodTotalsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoodTotalsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoodTotalsDto value)  $default,){
final _that = this;
switch (_that) {
case _MoodTotalsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoodTotalsDto value)?  $default,){
final _that = this;
switch (_that) {
case _MoodTotalsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int good,  int okay,  int low)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoodTotalsDto() when $default != null:
return $default(_that.good,_that.okay,_that.low);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int good,  int okay,  int low)  $default,) {final _that = this;
switch (_that) {
case _MoodTotalsDto():
return $default(_that.good,_that.okay,_that.low);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int good,  int okay,  int low)?  $default,) {final _that = this;
switch (_that) {
case _MoodTotalsDto() when $default != null:
return $default(_that.good,_that.okay,_that.low);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MoodTotalsDto implements MoodTotalsDto {
  const _MoodTotalsDto({this.good = 0, this.okay = 0, this.low = 0});
  factory _MoodTotalsDto.fromJson(Map<String, dynamic> json) => _$MoodTotalsDtoFromJson(json);

@override@JsonKey() final  int good;
@override@JsonKey() final  int okay;
@override@JsonKey() final  int low;

/// Create a copy of MoodTotalsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoodTotalsDtoCopyWith<_MoodTotalsDto> get copyWith => __$MoodTotalsDtoCopyWithImpl<_MoodTotalsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MoodTotalsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoodTotalsDto&&(identical(other.good, good) || other.good == good)&&(identical(other.okay, okay) || other.okay == okay)&&(identical(other.low, low) || other.low == low));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,good,okay,low);

@override
String toString() {
  return 'MoodTotalsDto(good: $good, okay: $okay, low: $low)';
}


}

/// @nodoc
abstract mixin class _$MoodTotalsDtoCopyWith<$Res> implements $MoodTotalsDtoCopyWith<$Res> {
  factory _$MoodTotalsDtoCopyWith(_MoodTotalsDto value, $Res Function(_MoodTotalsDto) _then) = __$MoodTotalsDtoCopyWithImpl;
@override @useResult
$Res call({
 int good, int okay, int low
});




}
/// @nodoc
class __$MoodTotalsDtoCopyWithImpl<$Res>
    implements _$MoodTotalsDtoCopyWith<$Res> {
  __$MoodTotalsDtoCopyWithImpl(this._self, this._then);

  final _MoodTotalsDto _self;
  final $Res Function(_MoodTotalsDto) _then;

/// Create a copy of MoodTotalsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? good = null,Object? okay = null,Object? low = null,}) {
  return _then(_MoodTotalsDto(
good: null == good ? _self.good : good // ignore: cast_nullable_to_non_nullable
as int,okay: null == okay ? _self.okay : okay // ignore: cast_nullable_to_non_nullable
as int,low: null == low ? _self.low : low // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$MoodElderlyDto {

 int get id; String get name;
/// Create a copy of MoodElderlyDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoodElderlyDtoCopyWith<MoodElderlyDto> get copyWith => _$MoodElderlyDtoCopyWithImpl<MoodElderlyDto>(this as MoodElderlyDto, _$identity);

  /// Serializes this MoodElderlyDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoodElderlyDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name);

@override
String toString() {
  return 'MoodElderlyDto(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class $MoodElderlyDtoCopyWith<$Res>  {
  factory $MoodElderlyDtoCopyWith(MoodElderlyDto value, $Res Function(MoodElderlyDto) _then) = _$MoodElderlyDtoCopyWithImpl;
@useResult
$Res call({
 int id, String name
});




}
/// @nodoc
class _$MoodElderlyDtoCopyWithImpl<$Res>
    implements $MoodElderlyDtoCopyWith<$Res> {
  _$MoodElderlyDtoCopyWithImpl(this._self, this._then);

  final MoodElderlyDto _self;
  final $Res Function(MoodElderlyDto) _then;

/// Create a copy of MoodElderlyDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MoodElderlyDto].
extension MoodElderlyDtoPatterns on MoodElderlyDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoodElderlyDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoodElderlyDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoodElderlyDto value)  $default,){
final _that = this;
switch (_that) {
case _MoodElderlyDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoodElderlyDto value)?  $default,){
final _that = this;
switch (_that) {
case _MoodElderlyDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoodElderlyDto() when $default != null:
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name)  $default,) {final _that = this;
switch (_that) {
case _MoodElderlyDto():
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name)?  $default,) {final _that = this;
switch (_that) {
case _MoodElderlyDto() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MoodElderlyDto implements MoodElderlyDto {
  const _MoodElderlyDto({required this.id, this.name = ''});
  factory _MoodElderlyDto.fromJson(Map<String, dynamic> json) => _$MoodElderlyDtoFromJson(json);

@override final  int id;
@override@JsonKey() final  String name;

/// Create a copy of MoodElderlyDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoodElderlyDtoCopyWith<_MoodElderlyDto> get copyWith => __$MoodElderlyDtoCopyWithImpl<_MoodElderlyDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MoodElderlyDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoodElderlyDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name);

@override
String toString() {
  return 'MoodElderlyDto(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$MoodElderlyDtoCopyWith<$Res> implements $MoodElderlyDtoCopyWith<$Res> {
  factory _$MoodElderlyDtoCopyWith(_MoodElderlyDto value, $Res Function(_MoodElderlyDto) _then) = __$MoodElderlyDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name
});




}
/// @nodoc
class __$MoodElderlyDtoCopyWithImpl<$Res>
    implements _$MoodElderlyDtoCopyWith<$Res> {
  __$MoodElderlyDtoCopyWithImpl(this._self, this._then);

  final _MoodElderlyDto _self;
  final $Res Function(_MoodElderlyDto) _then;

/// Create a copy of MoodElderlyDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_MoodElderlyDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MoodLatestDto {

 String get mood; String? get note; String get source;
/// Create a copy of MoodLatestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoodLatestDtoCopyWith<MoodLatestDto> get copyWith => _$MoodLatestDtoCopyWithImpl<MoodLatestDto>(this as MoodLatestDto, _$identity);

  /// Serializes this MoodLatestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoodLatestDto&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.note, note) || other.note == note)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mood,note,source);

@override
String toString() {
  return 'MoodLatestDto(mood: $mood, note: $note, source: $source)';
}


}

/// @nodoc
abstract mixin class $MoodLatestDtoCopyWith<$Res>  {
  factory $MoodLatestDtoCopyWith(MoodLatestDto value, $Res Function(MoodLatestDto) _then) = _$MoodLatestDtoCopyWithImpl;
@useResult
$Res call({
 String mood, String? note, String source
});




}
/// @nodoc
class _$MoodLatestDtoCopyWithImpl<$Res>
    implements $MoodLatestDtoCopyWith<$Res> {
  _$MoodLatestDtoCopyWithImpl(this._self, this._then);

  final MoodLatestDto _self;
  final $Res Function(MoodLatestDto) _then;

/// Create a copy of MoodLatestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mood = null,Object? note = freezed,Object? source = null,}) {
  return _then(_self.copyWith(
mood: null == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MoodLatestDto].
extension MoodLatestDtoPatterns on MoodLatestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoodLatestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoodLatestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoodLatestDto value)  $default,){
final _that = this;
switch (_that) {
case _MoodLatestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoodLatestDto value)?  $default,){
final _that = this;
switch (_that) {
case _MoodLatestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mood,  String? note,  String source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoodLatestDto() when $default != null:
return $default(_that.mood,_that.note,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mood,  String? note,  String source)  $default,) {final _that = this;
switch (_that) {
case _MoodLatestDto():
return $default(_that.mood,_that.note,_that.source);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mood,  String? note,  String source)?  $default,) {final _that = this;
switch (_that) {
case _MoodLatestDto() when $default != null:
return $default(_that.mood,_that.note,_that.source);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MoodLatestDto implements MoodLatestDto {
  const _MoodLatestDto({required this.mood, this.note, this.source = 'checkin'});
  factory _MoodLatestDto.fromJson(Map<String, dynamic> json) => _$MoodLatestDtoFromJson(json);

@override final  String mood;
@override final  String? note;
@override@JsonKey() final  String source;

/// Create a copy of MoodLatestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoodLatestDtoCopyWith<_MoodLatestDto> get copyWith => __$MoodLatestDtoCopyWithImpl<_MoodLatestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MoodLatestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoodLatestDto&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.note, note) || other.note == note)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mood,note,source);

@override
String toString() {
  return 'MoodLatestDto(mood: $mood, note: $note, source: $source)';
}


}

/// @nodoc
abstract mixin class _$MoodLatestDtoCopyWith<$Res> implements $MoodLatestDtoCopyWith<$Res> {
  factory _$MoodLatestDtoCopyWith(_MoodLatestDto value, $Res Function(_MoodLatestDto) _then) = __$MoodLatestDtoCopyWithImpl;
@override @useResult
$Res call({
 String mood, String? note, String source
});




}
/// @nodoc
class __$MoodLatestDtoCopyWithImpl<$Res>
    implements _$MoodLatestDtoCopyWith<$Res> {
  __$MoodLatestDtoCopyWithImpl(this._self, this._then);

  final _MoodLatestDto _self;
  final $Res Function(_MoodLatestDto) _then;

/// Create a copy of MoodLatestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mood = null,Object? note = freezed,Object? source = null,}) {
  return _then(_MoodLatestDto(
mood: null == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MoodHistoryDto {

 MoodElderlyDto get elderly; List<MoodDayDto> get days; MoodTotalsDto get totals; int get lowStreak; MoodLatestDto? get latest;
/// Create a copy of MoodHistoryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoodHistoryDtoCopyWith<MoodHistoryDto> get copyWith => _$MoodHistoryDtoCopyWithImpl<MoodHistoryDto>(this as MoodHistoryDto, _$identity);

  /// Serializes this MoodHistoryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoodHistoryDto&&(identical(other.elderly, elderly) || other.elderly == elderly)&&const DeepCollectionEquality().equals(other.days, days)&&(identical(other.totals, totals) || other.totals == totals)&&(identical(other.lowStreak, lowStreak) || other.lowStreak == lowStreak)&&(identical(other.latest, latest) || other.latest == latest));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,elderly,const DeepCollectionEquality().hash(days),totals,lowStreak,latest);

@override
String toString() {
  return 'MoodHistoryDto(elderly: $elderly, days: $days, totals: $totals, lowStreak: $lowStreak, latest: $latest)';
}


}

/// @nodoc
abstract mixin class $MoodHistoryDtoCopyWith<$Res>  {
  factory $MoodHistoryDtoCopyWith(MoodHistoryDto value, $Res Function(MoodHistoryDto) _then) = _$MoodHistoryDtoCopyWithImpl;
@useResult
$Res call({
 MoodElderlyDto elderly, List<MoodDayDto> days, MoodTotalsDto totals, int lowStreak, MoodLatestDto? latest
});


$MoodElderlyDtoCopyWith<$Res> get elderly;$MoodTotalsDtoCopyWith<$Res> get totals;$MoodLatestDtoCopyWith<$Res>? get latest;

}
/// @nodoc
class _$MoodHistoryDtoCopyWithImpl<$Res>
    implements $MoodHistoryDtoCopyWith<$Res> {
  _$MoodHistoryDtoCopyWithImpl(this._self, this._then);

  final MoodHistoryDto _self;
  final $Res Function(MoodHistoryDto) _then;

/// Create a copy of MoodHistoryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? elderly = null,Object? days = null,Object? totals = null,Object? lowStreak = null,Object? latest = freezed,}) {
  return _then(_self.copyWith(
elderly: null == elderly ? _self.elderly : elderly // ignore: cast_nullable_to_non_nullable
as MoodElderlyDto,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<MoodDayDto>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as MoodTotalsDto,lowStreak: null == lowStreak ? _self.lowStreak : lowStreak // ignore: cast_nullable_to_non_nullable
as int,latest: freezed == latest ? _self.latest : latest // ignore: cast_nullable_to_non_nullable
as MoodLatestDto?,
  ));
}
/// Create a copy of MoodHistoryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoodElderlyDtoCopyWith<$Res> get elderly {
  
  return $MoodElderlyDtoCopyWith<$Res>(_self.elderly, (value) {
    return _then(_self.copyWith(elderly: value));
  });
}/// Create a copy of MoodHistoryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoodTotalsDtoCopyWith<$Res> get totals {
  
  return $MoodTotalsDtoCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}/// Create a copy of MoodHistoryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoodLatestDtoCopyWith<$Res>? get latest {
    if (_self.latest == null) {
    return null;
  }

  return $MoodLatestDtoCopyWith<$Res>(_self.latest!, (value) {
    return _then(_self.copyWith(latest: value));
  });
}
}


/// Adds pattern-matching-related methods to [MoodHistoryDto].
extension MoodHistoryDtoPatterns on MoodHistoryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoodHistoryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoodHistoryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoodHistoryDto value)  $default,){
final _that = this;
switch (_that) {
case _MoodHistoryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoodHistoryDto value)?  $default,){
final _that = this;
switch (_that) {
case _MoodHistoryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MoodElderlyDto elderly,  List<MoodDayDto> days,  MoodTotalsDto totals,  int lowStreak,  MoodLatestDto? latest)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoodHistoryDto() when $default != null:
return $default(_that.elderly,_that.days,_that.totals,_that.lowStreak,_that.latest);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MoodElderlyDto elderly,  List<MoodDayDto> days,  MoodTotalsDto totals,  int lowStreak,  MoodLatestDto? latest)  $default,) {final _that = this;
switch (_that) {
case _MoodHistoryDto():
return $default(_that.elderly,_that.days,_that.totals,_that.lowStreak,_that.latest);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MoodElderlyDto elderly,  List<MoodDayDto> days,  MoodTotalsDto totals,  int lowStreak,  MoodLatestDto? latest)?  $default,) {final _that = this;
switch (_that) {
case _MoodHistoryDto() when $default != null:
return $default(_that.elderly,_that.days,_that.totals,_that.lowStreak,_that.latest);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _MoodHistoryDto extends MoodHistoryDto {
  const _MoodHistoryDto({required this.elderly, final  List<MoodDayDto> days = const <MoodDayDto>[], this.totals = const MoodTotalsDto(), this.lowStreak = 0, this.latest}): _days = days,super._();
  factory _MoodHistoryDto.fromJson(Map<String, dynamic> json) => _$MoodHistoryDtoFromJson(json);

@override final  MoodElderlyDto elderly;
 final  List<MoodDayDto> _days;
@override@JsonKey() List<MoodDayDto> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

@override@JsonKey() final  MoodTotalsDto totals;
@override@JsonKey() final  int lowStreak;
@override final  MoodLatestDto? latest;

/// Create a copy of MoodHistoryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoodHistoryDtoCopyWith<_MoodHistoryDto> get copyWith => __$MoodHistoryDtoCopyWithImpl<_MoodHistoryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MoodHistoryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoodHistoryDto&&(identical(other.elderly, elderly) || other.elderly == elderly)&&const DeepCollectionEquality().equals(other._days, _days)&&(identical(other.totals, totals) || other.totals == totals)&&(identical(other.lowStreak, lowStreak) || other.lowStreak == lowStreak)&&(identical(other.latest, latest) || other.latest == latest));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,elderly,const DeepCollectionEquality().hash(_days),totals,lowStreak,latest);

@override
String toString() {
  return 'MoodHistoryDto(elderly: $elderly, days: $days, totals: $totals, lowStreak: $lowStreak, latest: $latest)';
}


}

/// @nodoc
abstract mixin class _$MoodHistoryDtoCopyWith<$Res> implements $MoodHistoryDtoCopyWith<$Res> {
  factory _$MoodHistoryDtoCopyWith(_MoodHistoryDto value, $Res Function(_MoodHistoryDto) _then) = __$MoodHistoryDtoCopyWithImpl;
@override @useResult
$Res call({
 MoodElderlyDto elderly, List<MoodDayDto> days, MoodTotalsDto totals, int lowStreak, MoodLatestDto? latest
});


@override $MoodElderlyDtoCopyWith<$Res> get elderly;@override $MoodTotalsDtoCopyWith<$Res> get totals;@override $MoodLatestDtoCopyWith<$Res>? get latest;

}
/// @nodoc
class __$MoodHistoryDtoCopyWithImpl<$Res>
    implements _$MoodHistoryDtoCopyWith<$Res> {
  __$MoodHistoryDtoCopyWithImpl(this._self, this._then);

  final _MoodHistoryDto _self;
  final $Res Function(_MoodHistoryDto) _then;

/// Create a copy of MoodHistoryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? elderly = null,Object? days = null,Object? totals = null,Object? lowStreak = null,Object? latest = freezed,}) {
  return _then(_MoodHistoryDto(
elderly: null == elderly ? _self.elderly : elderly // ignore: cast_nullable_to_non_nullable
as MoodElderlyDto,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<MoodDayDto>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as MoodTotalsDto,lowStreak: null == lowStreak ? _self.lowStreak : lowStreak // ignore: cast_nullable_to_non_nullable
as int,latest: freezed == latest ? _self.latest : latest // ignore: cast_nullable_to_non_nullable
as MoodLatestDto?,
  ));
}

/// Create a copy of MoodHistoryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoodElderlyDtoCopyWith<$Res> get elderly {
  
  return $MoodElderlyDtoCopyWith<$Res>(_self.elderly, (value) {
    return _then(_self.copyWith(elderly: value));
  });
}/// Create a copy of MoodHistoryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoodTotalsDtoCopyWith<$Res> get totals {
  
  return $MoodTotalsDtoCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}/// Create a copy of MoodHistoryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoodLatestDtoCopyWith<$Res>? get latest {
    if (_self.latest == null) {
    return null;
  }

  return $MoodLatestDtoCopyWith<$Res>(_self.latest!, (value) {
    return _then(_self.copyWith(latest: value));
  });
}
}

// dart format on
