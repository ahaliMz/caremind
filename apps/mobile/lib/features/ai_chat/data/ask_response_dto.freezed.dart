// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ask_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AskResponseDto {

 String get answer; String? get intent; String? get actionTaken; String? get navigateTo; String? get matchedImageData; int? get matchedMemoryId; int? get questionId; List<ContactDto> get contacts; CreatedMedicineDto? get createdMedicine; CreatedReminderDto? get createdReminder; List<String> get suggestedReplies;/// 'calm' when the answer should offer the calm space (fear, "where am I").
 String? get suggestedAction;
/// Create a copy of AskResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AskResponseDtoCopyWith<AskResponseDto> get copyWith => _$AskResponseDtoCopyWithImpl<AskResponseDto>(this as AskResponseDto, _$identity);

  /// Serializes this AskResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AskResponseDto&&(identical(other.answer, answer) || other.answer == answer)&&(identical(other.intent, intent) || other.intent == intent)&&(identical(other.actionTaken, actionTaken) || other.actionTaken == actionTaken)&&(identical(other.navigateTo, navigateTo) || other.navigateTo == navigateTo)&&(identical(other.matchedImageData, matchedImageData) || other.matchedImageData == matchedImageData)&&(identical(other.matchedMemoryId, matchedMemoryId) || other.matchedMemoryId == matchedMemoryId)&&(identical(other.questionId, questionId) || other.questionId == questionId)&&const DeepCollectionEquality().equals(other.contacts, contacts)&&(identical(other.createdMedicine, createdMedicine) || other.createdMedicine == createdMedicine)&&(identical(other.createdReminder, createdReminder) || other.createdReminder == createdReminder)&&const DeepCollectionEquality().equals(other.suggestedReplies, suggestedReplies)&&(identical(other.suggestedAction, suggestedAction) || other.suggestedAction == suggestedAction));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,answer,intent,actionTaken,navigateTo,matchedImageData,matchedMemoryId,questionId,const DeepCollectionEquality().hash(contacts),createdMedicine,createdReminder,const DeepCollectionEquality().hash(suggestedReplies),suggestedAction);

@override
String toString() {
  return 'AskResponseDto(answer: $answer, intent: $intent, actionTaken: $actionTaken, navigateTo: $navigateTo, matchedImageData: $matchedImageData, matchedMemoryId: $matchedMemoryId, questionId: $questionId, contacts: $contacts, createdMedicine: $createdMedicine, createdReminder: $createdReminder, suggestedReplies: $suggestedReplies, suggestedAction: $suggestedAction)';
}


}

/// @nodoc
abstract mixin class $AskResponseDtoCopyWith<$Res>  {
  factory $AskResponseDtoCopyWith(AskResponseDto value, $Res Function(AskResponseDto) _then) = _$AskResponseDtoCopyWithImpl;
@useResult
$Res call({
 String answer, String? intent, String? actionTaken, String? navigateTo, String? matchedImageData, int? matchedMemoryId, int? questionId, List<ContactDto> contacts, CreatedMedicineDto? createdMedicine, CreatedReminderDto? createdReminder, List<String> suggestedReplies, String? suggestedAction
});


$CreatedMedicineDtoCopyWith<$Res>? get createdMedicine;$CreatedReminderDtoCopyWith<$Res>? get createdReminder;

}
/// @nodoc
class _$AskResponseDtoCopyWithImpl<$Res>
    implements $AskResponseDtoCopyWith<$Res> {
  _$AskResponseDtoCopyWithImpl(this._self, this._then);

  final AskResponseDto _self;
  final $Res Function(AskResponseDto) _then;

/// Create a copy of AskResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? answer = null,Object? intent = freezed,Object? actionTaken = freezed,Object? navigateTo = freezed,Object? matchedImageData = freezed,Object? matchedMemoryId = freezed,Object? questionId = freezed,Object? contacts = null,Object? createdMedicine = freezed,Object? createdReminder = freezed,Object? suggestedReplies = null,Object? suggestedAction = freezed,}) {
  return _then(_self.copyWith(
answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String,intent: freezed == intent ? _self.intent : intent // ignore: cast_nullable_to_non_nullable
as String?,actionTaken: freezed == actionTaken ? _self.actionTaken : actionTaken // ignore: cast_nullable_to_non_nullable
as String?,navigateTo: freezed == navigateTo ? _self.navigateTo : navigateTo // ignore: cast_nullable_to_non_nullable
as String?,matchedImageData: freezed == matchedImageData ? _self.matchedImageData : matchedImageData // ignore: cast_nullable_to_non_nullable
as String?,matchedMemoryId: freezed == matchedMemoryId ? _self.matchedMemoryId : matchedMemoryId // ignore: cast_nullable_to_non_nullable
as int?,questionId: freezed == questionId ? _self.questionId : questionId // ignore: cast_nullable_to_non_nullable
as int?,contacts: null == contacts ? _self.contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<ContactDto>,createdMedicine: freezed == createdMedicine ? _self.createdMedicine : createdMedicine // ignore: cast_nullable_to_non_nullable
as CreatedMedicineDto?,createdReminder: freezed == createdReminder ? _self.createdReminder : createdReminder // ignore: cast_nullable_to_non_nullable
as CreatedReminderDto?,suggestedReplies: null == suggestedReplies ? _self.suggestedReplies : suggestedReplies // ignore: cast_nullable_to_non_nullable
as List<String>,suggestedAction: freezed == suggestedAction ? _self.suggestedAction : suggestedAction // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of AskResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CreatedMedicineDtoCopyWith<$Res>? get createdMedicine {
    if (_self.createdMedicine == null) {
    return null;
  }

  return $CreatedMedicineDtoCopyWith<$Res>(_self.createdMedicine!, (value) {
    return _then(_self.copyWith(createdMedicine: value));
  });
}/// Create a copy of AskResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CreatedReminderDtoCopyWith<$Res>? get createdReminder {
    if (_self.createdReminder == null) {
    return null;
  }

  return $CreatedReminderDtoCopyWith<$Res>(_self.createdReminder!, (value) {
    return _then(_self.copyWith(createdReminder: value));
  });
}
}


/// Adds pattern-matching-related methods to [AskResponseDto].
extension AskResponseDtoPatterns on AskResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AskResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AskResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AskResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _AskResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AskResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _AskResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String answer,  String? intent,  String? actionTaken,  String? navigateTo,  String? matchedImageData,  int? matchedMemoryId,  int? questionId,  List<ContactDto> contacts,  CreatedMedicineDto? createdMedicine,  CreatedReminderDto? createdReminder,  List<String> suggestedReplies,  String? suggestedAction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AskResponseDto() when $default != null:
return $default(_that.answer,_that.intent,_that.actionTaken,_that.navigateTo,_that.matchedImageData,_that.matchedMemoryId,_that.questionId,_that.contacts,_that.createdMedicine,_that.createdReminder,_that.suggestedReplies,_that.suggestedAction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String answer,  String? intent,  String? actionTaken,  String? navigateTo,  String? matchedImageData,  int? matchedMemoryId,  int? questionId,  List<ContactDto> contacts,  CreatedMedicineDto? createdMedicine,  CreatedReminderDto? createdReminder,  List<String> suggestedReplies,  String? suggestedAction)  $default,) {final _that = this;
switch (_that) {
case _AskResponseDto():
return $default(_that.answer,_that.intent,_that.actionTaken,_that.navigateTo,_that.matchedImageData,_that.matchedMemoryId,_that.questionId,_that.contacts,_that.createdMedicine,_that.createdReminder,_that.suggestedReplies,_that.suggestedAction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String answer,  String? intent,  String? actionTaken,  String? navigateTo,  String? matchedImageData,  int? matchedMemoryId,  int? questionId,  List<ContactDto> contacts,  CreatedMedicineDto? createdMedicine,  CreatedReminderDto? createdReminder,  List<String> suggestedReplies,  String? suggestedAction)?  $default,) {final _that = this;
switch (_that) {
case _AskResponseDto() when $default != null:
return $default(_that.answer,_that.intent,_that.actionTaken,_that.navigateTo,_that.matchedImageData,_that.matchedMemoryId,_that.questionId,_that.contacts,_that.createdMedicine,_that.createdReminder,_that.suggestedReplies,_that.suggestedAction);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _AskResponseDto extends AskResponseDto {
  const _AskResponseDto({this.answer = '', this.intent, this.actionTaken, this.navigateTo, this.matchedImageData, this.matchedMemoryId, this.questionId, final  List<ContactDto> contacts = const <ContactDto>[], this.createdMedicine, this.createdReminder, final  List<String> suggestedReplies = const <String>[], this.suggestedAction}): _contacts = contacts,_suggestedReplies = suggestedReplies,super._();
  factory _AskResponseDto.fromJson(Map<String, dynamic> json) => _$AskResponseDtoFromJson(json);

@override@JsonKey() final  String answer;
@override final  String? intent;
@override final  String? actionTaken;
@override final  String? navigateTo;
@override final  String? matchedImageData;
@override final  int? matchedMemoryId;
@override final  int? questionId;
 final  List<ContactDto> _contacts;
@override@JsonKey() List<ContactDto> get contacts {
  if (_contacts is EqualUnmodifiableListView) return _contacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contacts);
}

@override final  CreatedMedicineDto? createdMedicine;
@override final  CreatedReminderDto? createdReminder;
 final  List<String> _suggestedReplies;
@override@JsonKey() List<String> get suggestedReplies {
  if (_suggestedReplies is EqualUnmodifiableListView) return _suggestedReplies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestedReplies);
}

/// 'calm' when the answer should offer the calm space (fear, "where am I").
@override final  String? suggestedAction;

/// Create a copy of AskResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AskResponseDtoCopyWith<_AskResponseDto> get copyWith => __$AskResponseDtoCopyWithImpl<_AskResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AskResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AskResponseDto&&(identical(other.answer, answer) || other.answer == answer)&&(identical(other.intent, intent) || other.intent == intent)&&(identical(other.actionTaken, actionTaken) || other.actionTaken == actionTaken)&&(identical(other.navigateTo, navigateTo) || other.navigateTo == navigateTo)&&(identical(other.matchedImageData, matchedImageData) || other.matchedImageData == matchedImageData)&&(identical(other.matchedMemoryId, matchedMemoryId) || other.matchedMemoryId == matchedMemoryId)&&(identical(other.questionId, questionId) || other.questionId == questionId)&&const DeepCollectionEquality().equals(other._contacts, _contacts)&&(identical(other.createdMedicine, createdMedicine) || other.createdMedicine == createdMedicine)&&(identical(other.createdReminder, createdReminder) || other.createdReminder == createdReminder)&&const DeepCollectionEquality().equals(other._suggestedReplies, _suggestedReplies)&&(identical(other.suggestedAction, suggestedAction) || other.suggestedAction == suggestedAction));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,answer,intent,actionTaken,navigateTo,matchedImageData,matchedMemoryId,questionId,const DeepCollectionEquality().hash(_contacts),createdMedicine,createdReminder,const DeepCollectionEquality().hash(_suggestedReplies),suggestedAction);

@override
String toString() {
  return 'AskResponseDto(answer: $answer, intent: $intent, actionTaken: $actionTaken, navigateTo: $navigateTo, matchedImageData: $matchedImageData, matchedMemoryId: $matchedMemoryId, questionId: $questionId, contacts: $contacts, createdMedicine: $createdMedicine, createdReminder: $createdReminder, suggestedReplies: $suggestedReplies, suggestedAction: $suggestedAction)';
}


}

/// @nodoc
abstract mixin class _$AskResponseDtoCopyWith<$Res> implements $AskResponseDtoCopyWith<$Res> {
  factory _$AskResponseDtoCopyWith(_AskResponseDto value, $Res Function(_AskResponseDto) _then) = __$AskResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String answer, String? intent, String? actionTaken, String? navigateTo, String? matchedImageData, int? matchedMemoryId, int? questionId, List<ContactDto> contacts, CreatedMedicineDto? createdMedicine, CreatedReminderDto? createdReminder, List<String> suggestedReplies, String? suggestedAction
});


@override $CreatedMedicineDtoCopyWith<$Res>? get createdMedicine;@override $CreatedReminderDtoCopyWith<$Res>? get createdReminder;

}
/// @nodoc
class __$AskResponseDtoCopyWithImpl<$Res>
    implements _$AskResponseDtoCopyWith<$Res> {
  __$AskResponseDtoCopyWithImpl(this._self, this._then);

  final _AskResponseDto _self;
  final $Res Function(_AskResponseDto) _then;

/// Create a copy of AskResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? answer = null,Object? intent = freezed,Object? actionTaken = freezed,Object? navigateTo = freezed,Object? matchedImageData = freezed,Object? matchedMemoryId = freezed,Object? questionId = freezed,Object? contacts = null,Object? createdMedicine = freezed,Object? createdReminder = freezed,Object? suggestedReplies = null,Object? suggestedAction = freezed,}) {
  return _then(_AskResponseDto(
answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String,intent: freezed == intent ? _self.intent : intent // ignore: cast_nullable_to_non_nullable
as String?,actionTaken: freezed == actionTaken ? _self.actionTaken : actionTaken // ignore: cast_nullable_to_non_nullable
as String?,navigateTo: freezed == navigateTo ? _self.navigateTo : navigateTo // ignore: cast_nullable_to_non_nullable
as String?,matchedImageData: freezed == matchedImageData ? _self.matchedImageData : matchedImageData // ignore: cast_nullable_to_non_nullable
as String?,matchedMemoryId: freezed == matchedMemoryId ? _self.matchedMemoryId : matchedMemoryId // ignore: cast_nullable_to_non_nullable
as int?,questionId: freezed == questionId ? _self.questionId : questionId // ignore: cast_nullable_to_non_nullable
as int?,contacts: null == contacts ? _self._contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<ContactDto>,createdMedicine: freezed == createdMedicine ? _self.createdMedicine : createdMedicine // ignore: cast_nullable_to_non_nullable
as CreatedMedicineDto?,createdReminder: freezed == createdReminder ? _self.createdReminder : createdReminder // ignore: cast_nullable_to_non_nullable
as CreatedReminderDto?,suggestedReplies: null == suggestedReplies ? _self._suggestedReplies : suggestedReplies // ignore: cast_nullable_to_non_nullable
as List<String>,suggestedAction: freezed == suggestedAction ? _self.suggestedAction : suggestedAction // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of AskResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CreatedMedicineDtoCopyWith<$Res>? get createdMedicine {
    if (_self.createdMedicine == null) {
    return null;
  }

  return $CreatedMedicineDtoCopyWith<$Res>(_self.createdMedicine!, (value) {
    return _then(_self.copyWith(createdMedicine: value));
  });
}/// Create a copy of AskResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CreatedReminderDtoCopyWith<$Res>? get createdReminder {
    if (_self.createdReminder == null) {
    return null;
  }

  return $CreatedReminderDtoCopyWith<$Res>(_self.createdReminder!, (value) {
    return _then(_self.copyWith(createdReminder: value));
  });
}
}


/// @nodoc
mixin _$ContactDto {

 String get name; String get phone;
/// Create a copy of ContactDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactDtoCopyWith<ContactDto> get copyWith => _$ContactDtoCopyWithImpl<ContactDto>(this as ContactDto, _$identity);

  /// Serializes this ContactDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactDto&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,phone);

@override
String toString() {
  return 'ContactDto(name: $name, phone: $phone)';
}


}

/// @nodoc
abstract mixin class $ContactDtoCopyWith<$Res>  {
  factory $ContactDtoCopyWith(ContactDto value, $Res Function(ContactDto) _then) = _$ContactDtoCopyWithImpl;
@useResult
$Res call({
 String name, String phone
});




}
/// @nodoc
class _$ContactDtoCopyWithImpl<$Res>
    implements $ContactDtoCopyWith<$Res> {
  _$ContactDtoCopyWithImpl(this._self, this._then);

  final ContactDto _self;
  final $Res Function(ContactDto) _then;

/// Create a copy of ContactDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? phone = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactDto].
extension ContactDtoPatterns on ContactDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactDto value)  $default,){
final _that = this;
switch (_that) {
case _ContactDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactDto value)?  $default,){
final _that = this;
switch (_that) {
case _ContactDto() when $default != null:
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
case _ContactDto() when $default != null:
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
case _ContactDto():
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
case _ContactDto() when $default != null:
return $default(_that.name,_that.phone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContactDto implements ContactDto {
  const _ContactDto({this.name = '', this.phone = ''});
  factory _ContactDto.fromJson(Map<String, dynamic> json) => _$ContactDtoFromJson(json);

@override@JsonKey() final  String name;
@override@JsonKey() final  String phone;

/// Create a copy of ContactDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactDtoCopyWith<_ContactDto> get copyWith => __$ContactDtoCopyWithImpl<_ContactDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContactDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactDto&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,phone);

@override
String toString() {
  return 'ContactDto(name: $name, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$ContactDtoCopyWith<$Res> implements $ContactDtoCopyWith<$Res> {
  factory _$ContactDtoCopyWith(_ContactDto value, $Res Function(_ContactDto) _then) = __$ContactDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, String phone
});




}
/// @nodoc
class __$ContactDtoCopyWithImpl<$Res>
    implements _$ContactDtoCopyWith<$Res> {
  __$ContactDtoCopyWithImpl(this._self, this._then);

  final _ContactDto _self;
  final $Res Function(_ContactDto) _then;

/// Create a copy of ContactDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phone = null,}) {
  return _then(_ContactDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CreatedMedicineDto {

 String get name; String get dosage;
/// Create a copy of CreatedMedicineDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreatedMedicineDtoCopyWith<CreatedMedicineDto> get copyWith => _$CreatedMedicineDtoCopyWithImpl<CreatedMedicineDto>(this as CreatedMedicineDto, _$identity);

  /// Serializes this CreatedMedicineDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreatedMedicineDto&&(identical(other.name, name) || other.name == name)&&(identical(other.dosage, dosage) || other.dosage == dosage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,dosage);

@override
String toString() {
  return 'CreatedMedicineDto(name: $name, dosage: $dosage)';
}


}

/// @nodoc
abstract mixin class $CreatedMedicineDtoCopyWith<$Res>  {
  factory $CreatedMedicineDtoCopyWith(CreatedMedicineDto value, $Res Function(CreatedMedicineDto) _then) = _$CreatedMedicineDtoCopyWithImpl;
@useResult
$Res call({
 String name, String dosage
});




}
/// @nodoc
class _$CreatedMedicineDtoCopyWithImpl<$Res>
    implements $CreatedMedicineDtoCopyWith<$Res> {
  _$CreatedMedicineDtoCopyWithImpl(this._self, this._then);

  final CreatedMedicineDto _self;
  final $Res Function(CreatedMedicineDto) _then;

/// Create a copy of CreatedMedicineDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? dosage = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CreatedMedicineDto].
extension CreatedMedicineDtoPatterns on CreatedMedicineDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreatedMedicineDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreatedMedicineDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreatedMedicineDto value)  $default,){
final _that = this;
switch (_that) {
case _CreatedMedicineDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreatedMedicineDto value)?  $default,){
final _that = this;
switch (_that) {
case _CreatedMedicineDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String dosage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreatedMedicineDto() when $default != null:
return $default(_that.name,_that.dosage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String dosage)  $default,) {final _that = this;
switch (_that) {
case _CreatedMedicineDto():
return $default(_that.name,_that.dosage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String dosage)?  $default,) {final _that = this;
switch (_that) {
case _CreatedMedicineDto() when $default != null:
return $default(_that.name,_that.dosage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreatedMedicineDto implements CreatedMedicineDto {
  const _CreatedMedicineDto({this.name = '', this.dosage = ''});
  factory _CreatedMedicineDto.fromJson(Map<String, dynamic> json) => _$CreatedMedicineDtoFromJson(json);

@override@JsonKey() final  String name;
@override@JsonKey() final  String dosage;

/// Create a copy of CreatedMedicineDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreatedMedicineDtoCopyWith<_CreatedMedicineDto> get copyWith => __$CreatedMedicineDtoCopyWithImpl<_CreatedMedicineDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreatedMedicineDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreatedMedicineDto&&(identical(other.name, name) || other.name == name)&&(identical(other.dosage, dosage) || other.dosage == dosage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,dosage);

@override
String toString() {
  return 'CreatedMedicineDto(name: $name, dosage: $dosage)';
}


}

/// @nodoc
abstract mixin class _$CreatedMedicineDtoCopyWith<$Res> implements $CreatedMedicineDtoCopyWith<$Res> {
  factory _$CreatedMedicineDtoCopyWith(_CreatedMedicineDto value, $Res Function(_CreatedMedicineDto) _then) = __$CreatedMedicineDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, String dosage
});




}
/// @nodoc
class __$CreatedMedicineDtoCopyWithImpl<$Res>
    implements _$CreatedMedicineDtoCopyWith<$Res> {
  __$CreatedMedicineDtoCopyWithImpl(this._self, this._then);

  final _CreatedMedicineDto _self;
  final $Res Function(_CreatedMedicineDto) _then;

/// Create a copy of CreatedMedicineDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? dosage = null,}) {
  return _then(_CreatedMedicineDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CreatedReminderDto {

 String get title; String get timeOfDay;
/// Create a copy of CreatedReminderDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreatedReminderDtoCopyWith<CreatedReminderDto> get copyWith => _$CreatedReminderDtoCopyWithImpl<CreatedReminderDto>(this as CreatedReminderDto, _$identity);

  /// Serializes this CreatedReminderDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreatedReminderDto&&(identical(other.title, title) || other.title == title)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,timeOfDay);

@override
String toString() {
  return 'CreatedReminderDto(title: $title, timeOfDay: $timeOfDay)';
}


}

/// @nodoc
abstract mixin class $CreatedReminderDtoCopyWith<$Res>  {
  factory $CreatedReminderDtoCopyWith(CreatedReminderDto value, $Res Function(CreatedReminderDto) _then) = _$CreatedReminderDtoCopyWithImpl;
@useResult
$Res call({
 String title, String timeOfDay
});




}
/// @nodoc
class _$CreatedReminderDtoCopyWithImpl<$Res>
    implements $CreatedReminderDtoCopyWith<$Res> {
  _$CreatedReminderDtoCopyWithImpl(this._self, this._then);

  final CreatedReminderDto _self;
  final $Res Function(CreatedReminderDto) _then;

/// Create a copy of CreatedReminderDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? timeOfDay = null,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,timeOfDay: null == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CreatedReminderDto].
extension CreatedReminderDtoPatterns on CreatedReminderDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreatedReminderDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreatedReminderDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreatedReminderDto value)  $default,){
final _that = this;
switch (_that) {
case _CreatedReminderDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreatedReminderDto value)?  $default,){
final _that = this;
switch (_that) {
case _CreatedReminderDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String timeOfDay)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreatedReminderDto() when $default != null:
return $default(_that.title,_that.timeOfDay);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String timeOfDay)  $default,) {final _that = this;
switch (_that) {
case _CreatedReminderDto():
return $default(_that.title,_that.timeOfDay);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String timeOfDay)?  $default,) {final _that = this;
switch (_that) {
case _CreatedReminderDto() when $default != null:
return $default(_that.title,_that.timeOfDay);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CreatedReminderDto implements CreatedReminderDto {
  const _CreatedReminderDto({this.title = '', this.timeOfDay = ''});
  factory _CreatedReminderDto.fromJson(Map<String, dynamic> json) => _$CreatedReminderDtoFromJson(json);

@override@JsonKey() final  String title;
@override@JsonKey() final  String timeOfDay;

/// Create a copy of CreatedReminderDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreatedReminderDtoCopyWith<_CreatedReminderDto> get copyWith => __$CreatedReminderDtoCopyWithImpl<_CreatedReminderDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreatedReminderDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreatedReminderDto&&(identical(other.title, title) || other.title == title)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,timeOfDay);

@override
String toString() {
  return 'CreatedReminderDto(title: $title, timeOfDay: $timeOfDay)';
}


}

/// @nodoc
abstract mixin class _$CreatedReminderDtoCopyWith<$Res> implements $CreatedReminderDtoCopyWith<$Res> {
  factory _$CreatedReminderDtoCopyWith(_CreatedReminderDto value, $Res Function(_CreatedReminderDto) _then) = __$CreatedReminderDtoCopyWithImpl;
@override @useResult
$Res call({
 String title, String timeOfDay
});




}
/// @nodoc
class __$CreatedReminderDtoCopyWithImpl<$Res>
    implements _$CreatedReminderDtoCopyWith<$Res> {
  __$CreatedReminderDtoCopyWithImpl(this._self, this._then);

  final _CreatedReminderDto _self;
  final $Res Function(_CreatedReminderDto) _then;

/// Create a copy of CreatedReminderDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? timeOfDay = null,}) {
  return _then(_CreatedReminderDto(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,timeOfDay: null == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
