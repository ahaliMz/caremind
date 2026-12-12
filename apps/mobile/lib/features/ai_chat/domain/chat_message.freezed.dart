// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CareContact {

 String get name; String get phone;
/// Create a copy of CareContact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CareContactCopyWith<CareContact> get copyWith => _$CareContactCopyWithImpl<CareContact>(this as CareContact, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CareContact&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone));
}


@override
int get hashCode => Object.hash(runtimeType,name,phone);

@override
String toString() {
  return 'CareContact(name: $name, phone: $phone)';
}


}

/// @nodoc
abstract mixin class $CareContactCopyWith<$Res>  {
  factory $CareContactCopyWith(CareContact value, $Res Function(CareContact) _then) = _$CareContactCopyWithImpl;
@useResult
$Res call({
 String name, String phone
});




}
/// @nodoc
class _$CareContactCopyWithImpl<$Res>
    implements $CareContactCopyWith<$Res> {
  _$CareContactCopyWithImpl(this._self, this._then);

  final CareContact _self;
  final $Res Function(CareContact) _then;

/// Create a copy of CareContact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? phone = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CareContact].
extension CareContactPatterns on CareContact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CareContact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CareContact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CareContact value)  $default,){
final _that = this;
switch (_that) {
case _CareContact():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CareContact value)?  $default,){
final _that = this;
switch (_that) {
case _CareContact() when $default != null:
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
case _CareContact() when $default != null:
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
case _CareContact():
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
case _CareContact() when $default != null:
return $default(_that.name,_that.phone);case _:
  return null;

}
}

}

/// @nodoc


class _CareContact implements CareContact {
  const _CareContact({required this.name, required this.phone});
  

@override final  String name;
@override final  String phone;

/// Create a copy of CareContact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CareContactCopyWith<_CareContact> get copyWith => __$CareContactCopyWithImpl<_CareContact>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CareContact&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone));
}


@override
int get hashCode => Object.hash(runtimeType,name,phone);

@override
String toString() {
  return 'CareContact(name: $name, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$CareContactCopyWith<$Res> implements $CareContactCopyWith<$Res> {
  factory _$CareContactCopyWith(_CareContact value, $Res Function(_CareContact) _then) = __$CareContactCopyWithImpl;
@override @useResult
$Res call({
 String name, String phone
});




}
/// @nodoc
class __$CareContactCopyWithImpl<$Res>
    implements _$CareContactCopyWith<$Res> {
  __$CareContactCopyWithImpl(this._self, this._then);

  final _CareContact _self;
  final $Res Function(_CareContact) _then;

/// Create a copy of CareContact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phone = null,}) {
  return _then(_CareContact(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$SavedMedicine {

 String get name; String get dosage;
/// Create a copy of SavedMedicine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedMedicineCopyWith<SavedMedicine> get copyWith => _$SavedMedicineCopyWithImpl<SavedMedicine>(this as SavedMedicine, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedMedicine&&(identical(other.name, name) || other.name == name)&&(identical(other.dosage, dosage) || other.dosage == dosage));
}


@override
int get hashCode => Object.hash(runtimeType,name,dosage);

@override
String toString() {
  return 'SavedMedicine(name: $name, dosage: $dosage)';
}


}

/// @nodoc
abstract mixin class $SavedMedicineCopyWith<$Res>  {
  factory $SavedMedicineCopyWith(SavedMedicine value, $Res Function(SavedMedicine) _then) = _$SavedMedicineCopyWithImpl;
@useResult
$Res call({
 String name, String dosage
});




}
/// @nodoc
class _$SavedMedicineCopyWithImpl<$Res>
    implements $SavedMedicineCopyWith<$Res> {
  _$SavedMedicineCopyWithImpl(this._self, this._then);

  final SavedMedicine _self;
  final $Res Function(SavedMedicine) _then;

/// Create a copy of SavedMedicine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? dosage = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SavedMedicine].
extension SavedMedicinePatterns on SavedMedicine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedMedicine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedMedicine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedMedicine value)  $default,){
final _that = this;
switch (_that) {
case _SavedMedicine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedMedicine value)?  $default,){
final _that = this;
switch (_that) {
case _SavedMedicine() when $default != null:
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
case _SavedMedicine() when $default != null:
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
case _SavedMedicine():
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
case _SavedMedicine() when $default != null:
return $default(_that.name,_that.dosage);case _:
  return null;

}
}

}

/// @nodoc


class _SavedMedicine implements SavedMedicine {
  const _SavedMedicine({required this.name, required this.dosage});
  

@override final  String name;
@override final  String dosage;

/// Create a copy of SavedMedicine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedMedicineCopyWith<_SavedMedicine> get copyWith => __$SavedMedicineCopyWithImpl<_SavedMedicine>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedMedicine&&(identical(other.name, name) || other.name == name)&&(identical(other.dosage, dosage) || other.dosage == dosage));
}


@override
int get hashCode => Object.hash(runtimeType,name,dosage);

@override
String toString() {
  return 'SavedMedicine(name: $name, dosage: $dosage)';
}


}

/// @nodoc
abstract mixin class _$SavedMedicineCopyWith<$Res> implements $SavedMedicineCopyWith<$Res> {
  factory _$SavedMedicineCopyWith(_SavedMedicine value, $Res Function(_SavedMedicine) _then) = __$SavedMedicineCopyWithImpl;
@override @useResult
$Res call({
 String name, String dosage
});




}
/// @nodoc
class __$SavedMedicineCopyWithImpl<$Res>
    implements _$SavedMedicineCopyWith<$Res> {
  __$SavedMedicineCopyWithImpl(this._self, this._then);

  final _SavedMedicine _self;
  final $Res Function(_SavedMedicine) _then;

/// Create a copy of SavedMedicine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? dosage = null,}) {
  return _then(_SavedMedicine(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$SavedReminder {

 String get title; String get timeOfDay;
/// Create a copy of SavedReminder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedReminderCopyWith<SavedReminder> get copyWith => _$SavedReminderCopyWithImpl<SavedReminder>(this as SavedReminder, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedReminder&&(identical(other.title, title) || other.title == title)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay));
}


@override
int get hashCode => Object.hash(runtimeType,title,timeOfDay);

@override
String toString() {
  return 'SavedReminder(title: $title, timeOfDay: $timeOfDay)';
}


}

/// @nodoc
abstract mixin class $SavedReminderCopyWith<$Res>  {
  factory $SavedReminderCopyWith(SavedReminder value, $Res Function(SavedReminder) _then) = _$SavedReminderCopyWithImpl;
@useResult
$Res call({
 String title, String timeOfDay
});




}
/// @nodoc
class _$SavedReminderCopyWithImpl<$Res>
    implements $SavedReminderCopyWith<$Res> {
  _$SavedReminderCopyWithImpl(this._self, this._then);

  final SavedReminder _self;
  final $Res Function(SavedReminder) _then;

/// Create a copy of SavedReminder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? timeOfDay = null,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,timeOfDay: null == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SavedReminder].
extension SavedReminderPatterns on SavedReminder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedReminder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedReminder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedReminder value)  $default,){
final _that = this;
switch (_that) {
case _SavedReminder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedReminder value)?  $default,){
final _that = this;
switch (_that) {
case _SavedReminder() when $default != null:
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
case _SavedReminder() when $default != null:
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
case _SavedReminder():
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
case _SavedReminder() when $default != null:
return $default(_that.title,_that.timeOfDay);case _:
  return null;

}
}

}

/// @nodoc


class _SavedReminder implements SavedReminder {
  const _SavedReminder({required this.title, required this.timeOfDay});
  

@override final  String title;
@override final  String timeOfDay;

/// Create a copy of SavedReminder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedReminderCopyWith<_SavedReminder> get copyWith => __$SavedReminderCopyWithImpl<_SavedReminder>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedReminder&&(identical(other.title, title) || other.title == title)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay));
}


@override
int get hashCode => Object.hash(runtimeType,title,timeOfDay);

@override
String toString() {
  return 'SavedReminder(title: $title, timeOfDay: $timeOfDay)';
}


}

/// @nodoc
abstract mixin class _$SavedReminderCopyWith<$Res> implements $SavedReminderCopyWith<$Res> {
  factory _$SavedReminderCopyWith(_SavedReminder value, $Res Function(_SavedReminder) _then) = __$SavedReminderCopyWithImpl;
@override @useResult
$Res call({
 String title, String timeOfDay
});




}
/// @nodoc
class __$SavedReminderCopyWithImpl<$Res>
    implements _$SavedReminderCopyWith<$Res> {
  __$SavedReminderCopyWithImpl(this._self, this._then);

  final _SavedReminder _self;
  final $Res Function(_SavedReminder) _then;

/// Create a copy of SavedReminder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? timeOfDay = null,}) {
  return _then(_SavedReminder(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,timeOfDay: null == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ChatMessage {

/// Stable id: `h<serverId>u` / `h<serverId>a` for history, `l<n>` for this session.
 String get id; ChatAuthor get author; String get text; MessageStatus get status;/// The id of the server's question/answer row (history paging uses it).
 int? get serverId;/// Answered on the phone because the server could not be reached.
 bool get answeredOffline; String? get actionTaken; AssistantDestination? get destination; int? get photoMemoryId;/// Photo from a matched memory, kept only for this session.
 String? get photoBase64; List<CareContact> get contacts; SavedMedicine? get savedMedicine; SavedReminder? get savedReminder; List<String> get suggestedReplies;/// The answer offers the calm space (breathing, orientation).
 bool get offerCalm;
/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<ChatMessage> get copyWith => _$ChatMessageCopyWithImpl<ChatMessage>(this as ChatMessage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.author, author) || other.author == author)&&(identical(other.text, text) || other.text == text)&&(identical(other.status, status) || other.status == status)&&(identical(other.serverId, serverId) || other.serverId == serverId)&&(identical(other.answeredOffline, answeredOffline) || other.answeredOffline == answeredOffline)&&(identical(other.actionTaken, actionTaken) || other.actionTaken == actionTaken)&&(identical(other.destination, destination) || other.destination == destination)&&(identical(other.photoMemoryId, photoMemoryId) || other.photoMemoryId == photoMemoryId)&&(identical(other.photoBase64, photoBase64) || other.photoBase64 == photoBase64)&&const DeepCollectionEquality().equals(other.contacts, contacts)&&(identical(other.savedMedicine, savedMedicine) || other.savedMedicine == savedMedicine)&&(identical(other.savedReminder, savedReminder) || other.savedReminder == savedReminder)&&const DeepCollectionEquality().equals(other.suggestedReplies, suggestedReplies)&&(identical(other.offerCalm, offerCalm) || other.offerCalm == offerCalm));
}


@override
int get hashCode => Object.hash(runtimeType,id,author,text,status,serverId,answeredOffline,actionTaken,destination,photoMemoryId,photoBase64,const DeepCollectionEquality().hash(contacts),savedMedicine,savedReminder,const DeepCollectionEquality().hash(suggestedReplies),offerCalm);

@override
String toString() {
  return 'ChatMessage(id: $id, author: $author, text: $text, status: $status, serverId: $serverId, answeredOffline: $answeredOffline, actionTaken: $actionTaken, destination: $destination, photoMemoryId: $photoMemoryId, photoBase64: $photoBase64, contacts: $contacts, savedMedicine: $savedMedicine, savedReminder: $savedReminder, suggestedReplies: $suggestedReplies, offerCalm: $offerCalm)';
}


}

/// @nodoc
abstract mixin class $ChatMessageCopyWith<$Res>  {
  factory $ChatMessageCopyWith(ChatMessage value, $Res Function(ChatMessage) _then) = _$ChatMessageCopyWithImpl;
@useResult
$Res call({
 String id, ChatAuthor author, String text, MessageStatus status, int? serverId, bool answeredOffline, String? actionTaken, AssistantDestination? destination, int? photoMemoryId, String? photoBase64, List<CareContact> contacts, SavedMedicine? savedMedicine, SavedReminder? savedReminder, List<String> suggestedReplies, bool offerCalm
});


$SavedMedicineCopyWith<$Res>? get savedMedicine;$SavedReminderCopyWith<$Res>? get savedReminder;

}
/// @nodoc
class _$ChatMessageCopyWithImpl<$Res>
    implements $ChatMessageCopyWith<$Res> {
  _$ChatMessageCopyWithImpl(this._self, this._then);

  final ChatMessage _self;
  final $Res Function(ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? author = null,Object? text = null,Object? status = null,Object? serverId = freezed,Object? answeredOffline = null,Object? actionTaken = freezed,Object? destination = freezed,Object? photoMemoryId = freezed,Object? photoBase64 = freezed,Object? contacts = null,Object? savedMedicine = freezed,Object? savedReminder = freezed,Object? suggestedReplies = null,Object? offerCalm = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as ChatAuthor,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MessageStatus,serverId: freezed == serverId ? _self.serverId : serverId // ignore: cast_nullable_to_non_nullable
as int?,answeredOffline: null == answeredOffline ? _self.answeredOffline : answeredOffline // ignore: cast_nullable_to_non_nullable
as bool,actionTaken: freezed == actionTaken ? _self.actionTaken : actionTaken // ignore: cast_nullable_to_non_nullable
as String?,destination: freezed == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as AssistantDestination?,photoMemoryId: freezed == photoMemoryId ? _self.photoMemoryId : photoMemoryId // ignore: cast_nullable_to_non_nullable
as int?,photoBase64: freezed == photoBase64 ? _self.photoBase64 : photoBase64 // ignore: cast_nullable_to_non_nullable
as String?,contacts: null == contacts ? _self.contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<CareContact>,savedMedicine: freezed == savedMedicine ? _self.savedMedicine : savedMedicine // ignore: cast_nullable_to_non_nullable
as SavedMedicine?,savedReminder: freezed == savedReminder ? _self.savedReminder : savedReminder // ignore: cast_nullable_to_non_nullable
as SavedReminder?,suggestedReplies: null == suggestedReplies ? _self.suggestedReplies : suggestedReplies // ignore: cast_nullable_to_non_nullable
as List<String>,offerCalm: null == offerCalm ? _self.offerCalm : offerCalm // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedMedicineCopyWith<$Res>? get savedMedicine {
    if (_self.savedMedicine == null) {
    return null;
  }

  return $SavedMedicineCopyWith<$Res>(_self.savedMedicine!, (value) {
    return _then(_self.copyWith(savedMedicine: value));
  });
}/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedReminderCopyWith<$Res>? get savedReminder {
    if (_self.savedReminder == null) {
    return null;
  }

  return $SavedReminderCopyWith<$Res>(_self.savedReminder!, (value) {
    return _then(_self.copyWith(savedReminder: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChatMessage].
extension ChatMessagePatterns on ChatMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessage value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessage value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ChatAuthor author,  String text,  MessageStatus status,  int? serverId,  bool answeredOffline,  String? actionTaken,  AssistantDestination? destination,  int? photoMemoryId,  String? photoBase64,  List<CareContact> contacts,  SavedMedicine? savedMedicine,  SavedReminder? savedReminder,  List<String> suggestedReplies,  bool offerCalm)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.id,_that.author,_that.text,_that.status,_that.serverId,_that.answeredOffline,_that.actionTaken,_that.destination,_that.photoMemoryId,_that.photoBase64,_that.contacts,_that.savedMedicine,_that.savedReminder,_that.suggestedReplies,_that.offerCalm);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ChatAuthor author,  String text,  MessageStatus status,  int? serverId,  bool answeredOffline,  String? actionTaken,  AssistantDestination? destination,  int? photoMemoryId,  String? photoBase64,  List<CareContact> contacts,  SavedMedicine? savedMedicine,  SavedReminder? savedReminder,  List<String> suggestedReplies,  bool offerCalm)  $default,) {final _that = this;
switch (_that) {
case _ChatMessage():
return $default(_that.id,_that.author,_that.text,_that.status,_that.serverId,_that.answeredOffline,_that.actionTaken,_that.destination,_that.photoMemoryId,_that.photoBase64,_that.contacts,_that.savedMedicine,_that.savedReminder,_that.suggestedReplies,_that.offerCalm);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ChatAuthor author,  String text,  MessageStatus status,  int? serverId,  bool answeredOffline,  String? actionTaken,  AssistantDestination? destination,  int? photoMemoryId,  String? photoBase64,  List<CareContact> contacts,  SavedMedicine? savedMedicine,  SavedReminder? savedReminder,  List<String> suggestedReplies,  bool offerCalm)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.id,_that.author,_that.text,_that.status,_that.serverId,_that.answeredOffline,_that.actionTaken,_that.destination,_that.photoMemoryId,_that.photoBase64,_that.contacts,_that.savedMedicine,_that.savedReminder,_that.suggestedReplies,_that.offerCalm);case _:
  return null;

}
}

}

/// @nodoc


class _ChatMessage extends ChatMessage {
  const _ChatMessage({required this.id, required this.author, required this.text, this.status = MessageStatus.sent, this.serverId, this.answeredOffline = false, this.actionTaken, this.destination, this.photoMemoryId, this.photoBase64, final  List<CareContact> contacts = const <CareContact>[], this.savedMedicine, this.savedReminder, final  List<String> suggestedReplies = const <String>[], this.offerCalm = false}): _contacts = contacts,_suggestedReplies = suggestedReplies,super._();
  

/// Stable id: `h<serverId>u` / `h<serverId>a` for history, `l<n>` for this session.
@override final  String id;
@override final  ChatAuthor author;
@override final  String text;
@override@JsonKey() final  MessageStatus status;
/// The id of the server's question/answer row (history paging uses it).
@override final  int? serverId;
/// Answered on the phone because the server could not be reached.
@override@JsonKey() final  bool answeredOffline;
@override final  String? actionTaken;
@override final  AssistantDestination? destination;
@override final  int? photoMemoryId;
/// Photo from a matched memory, kept only for this session.
@override final  String? photoBase64;
 final  List<CareContact> _contacts;
@override@JsonKey() List<CareContact> get contacts {
  if (_contacts is EqualUnmodifiableListView) return _contacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contacts);
}

@override final  SavedMedicine? savedMedicine;
@override final  SavedReminder? savedReminder;
 final  List<String> _suggestedReplies;
@override@JsonKey() List<String> get suggestedReplies {
  if (_suggestedReplies is EqualUnmodifiableListView) return _suggestedReplies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestedReplies);
}

/// The answer offers the calm space (breathing, orientation).
@override@JsonKey() final  bool offerCalm;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageCopyWith<_ChatMessage> get copyWith => __$ChatMessageCopyWithImpl<_ChatMessage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.author, author) || other.author == author)&&(identical(other.text, text) || other.text == text)&&(identical(other.status, status) || other.status == status)&&(identical(other.serverId, serverId) || other.serverId == serverId)&&(identical(other.answeredOffline, answeredOffline) || other.answeredOffline == answeredOffline)&&(identical(other.actionTaken, actionTaken) || other.actionTaken == actionTaken)&&(identical(other.destination, destination) || other.destination == destination)&&(identical(other.photoMemoryId, photoMemoryId) || other.photoMemoryId == photoMemoryId)&&(identical(other.photoBase64, photoBase64) || other.photoBase64 == photoBase64)&&const DeepCollectionEquality().equals(other._contacts, _contacts)&&(identical(other.savedMedicine, savedMedicine) || other.savedMedicine == savedMedicine)&&(identical(other.savedReminder, savedReminder) || other.savedReminder == savedReminder)&&const DeepCollectionEquality().equals(other._suggestedReplies, _suggestedReplies)&&(identical(other.offerCalm, offerCalm) || other.offerCalm == offerCalm));
}


@override
int get hashCode => Object.hash(runtimeType,id,author,text,status,serverId,answeredOffline,actionTaken,destination,photoMemoryId,photoBase64,const DeepCollectionEquality().hash(_contacts),savedMedicine,savedReminder,const DeepCollectionEquality().hash(_suggestedReplies),offerCalm);

@override
String toString() {
  return 'ChatMessage(id: $id, author: $author, text: $text, status: $status, serverId: $serverId, answeredOffline: $answeredOffline, actionTaken: $actionTaken, destination: $destination, photoMemoryId: $photoMemoryId, photoBase64: $photoBase64, contacts: $contacts, savedMedicine: $savedMedicine, savedReminder: $savedReminder, suggestedReplies: $suggestedReplies, offerCalm: $offerCalm)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageCopyWith<$Res> implements $ChatMessageCopyWith<$Res> {
  factory _$ChatMessageCopyWith(_ChatMessage value, $Res Function(_ChatMessage) _then) = __$ChatMessageCopyWithImpl;
@override @useResult
$Res call({
 String id, ChatAuthor author, String text, MessageStatus status, int? serverId, bool answeredOffline, String? actionTaken, AssistantDestination? destination, int? photoMemoryId, String? photoBase64, List<CareContact> contacts, SavedMedicine? savedMedicine, SavedReminder? savedReminder, List<String> suggestedReplies, bool offerCalm
});


@override $SavedMedicineCopyWith<$Res>? get savedMedicine;@override $SavedReminderCopyWith<$Res>? get savedReminder;

}
/// @nodoc
class __$ChatMessageCopyWithImpl<$Res>
    implements _$ChatMessageCopyWith<$Res> {
  __$ChatMessageCopyWithImpl(this._self, this._then);

  final _ChatMessage _self;
  final $Res Function(_ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? author = null,Object? text = null,Object? status = null,Object? serverId = freezed,Object? answeredOffline = null,Object? actionTaken = freezed,Object? destination = freezed,Object? photoMemoryId = freezed,Object? photoBase64 = freezed,Object? contacts = null,Object? savedMedicine = freezed,Object? savedReminder = freezed,Object? suggestedReplies = null,Object? offerCalm = null,}) {
  return _then(_ChatMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as ChatAuthor,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MessageStatus,serverId: freezed == serverId ? _self.serverId : serverId // ignore: cast_nullable_to_non_nullable
as int?,answeredOffline: null == answeredOffline ? _self.answeredOffline : answeredOffline // ignore: cast_nullable_to_non_nullable
as bool,actionTaken: freezed == actionTaken ? _self.actionTaken : actionTaken // ignore: cast_nullable_to_non_nullable
as String?,destination: freezed == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as AssistantDestination?,photoMemoryId: freezed == photoMemoryId ? _self.photoMemoryId : photoMemoryId // ignore: cast_nullable_to_non_nullable
as int?,photoBase64: freezed == photoBase64 ? _self.photoBase64 : photoBase64 // ignore: cast_nullable_to_non_nullable
as String?,contacts: null == contacts ? _self._contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<CareContact>,savedMedicine: freezed == savedMedicine ? _self.savedMedicine : savedMedicine // ignore: cast_nullable_to_non_nullable
as SavedMedicine?,savedReminder: freezed == savedReminder ? _self.savedReminder : savedReminder // ignore: cast_nullable_to_non_nullable
as SavedReminder?,suggestedReplies: null == suggestedReplies ? _self._suggestedReplies : suggestedReplies // ignore: cast_nullable_to_non_nullable
as List<String>,offerCalm: null == offerCalm ? _self.offerCalm : offerCalm // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedMedicineCopyWith<$Res>? get savedMedicine {
    if (_self.savedMedicine == null) {
    return null;
  }

  return $SavedMedicineCopyWith<$Res>(_self.savedMedicine!, (value) {
    return _then(_self.copyWith(savedMedicine: value));
  });
}/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedReminderCopyWith<$Res>? get savedReminder {
    if (_self.savedReminder == null) {
    return null;
  }

  return $SavedReminderCopyWith<$Res>(_self.savedReminder!, (value) {
    return _then(_self.copyWith(savedReminder: value));
  });
}
}

// dart format on
