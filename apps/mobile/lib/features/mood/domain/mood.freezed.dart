// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mood.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TodayMood {

 bool get checkedIn; Mood? get mood;
/// Create a copy of TodayMood
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodayMoodCopyWith<TodayMood> get copyWith => _$TodayMoodCopyWithImpl<TodayMood>(this as TodayMood, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodayMood&&(identical(other.checkedIn, checkedIn) || other.checkedIn == checkedIn)&&(identical(other.mood, mood) || other.mood == mood));
}


@override
int get hashCode => Object.hash(runtimeType,checkedIn,mood);

@override
String toString() {
  return 'TodayMood(checkedIn: $checkedIn, mood: $mood)';
}


}

/// @nodoc
abstract mixin class $TodayMoodCopyWith<$Res>  {
  factory $TodayMoodCopyWith(TodayMood value, $Res Function(TodayMood) _then) = _$TodayMoodCopyWithImpl;
@useResult
$Res call({
 bool checkedIn, Mood? mood
});




}
/// @nodoc
class _$TodayMoodCopyWithImpl<$Res>
    implements $TodayMoodCopyWith<$Res> {
  _$TodayMoodCopyWithImpl(this._self, this._then);

  final TodayMood _self;
  final $Res Function(TodayMood) _then;

/// Create a copy of TodayMood
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? checkedIn = null,Object? mood = freezed,}) {
  return _then(_self.copyWith(
checkedIn: null == checkedIn ? _self.checkedIn : checkedIn // ignore: cast_nullable_to_non_nullable
as bool,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as Mood?,
  ));
}

}


/// Adds pattern-matching-related methods to [TodayMood].
extension TodayMoodPatterns on TodayMood {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TodayMood value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TodayMood() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TodayMood value)  $default,){
final _that = this;
switch (_that) {
case _TodayMood():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TodayMood value)?  $default,){
final _that = this;
switch (_that) {
case _TodayMood() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool checkedIn,  Mood? mood)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TodayMood() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool checkedIn,  Mood? mood)  $default,) {final _that = this;
switch (_that) {
case _TodayMood():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool checkedIn,  Mood? mood)?  $default,) {final _that = this;
switch (_that) {
case _TodayMood() when $default != null:
return $default(_that.checkedIn,_that.mood);case _:
  return null;

}
}

}

/// @nodoc


class _TodayMood implements TodayMood {
  const _TodayMood({required this.checkedIn, this.mood});
  

@override final  bool checkedIn;
@override final  Mood? mood;

/// Create a copy of TodayMood
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TodayMoodCopyWith<_TodayMood> get copyWith => __$TodayMoodCopyWithImpl<_TodayMood>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TodayMood&&(identical(other.checkedIn, checkedIn) || other.checkedIn == checkedIn)&&(identical(other.mood, mood) || other.mood == mood));
}


@override
int get hashCode => Object.hash(runtimeType,checkedIn,mood);

@override
String toString() {
  return 'TodayMood(checkedIn: $checkedIn, mood: $mood)';
}


}

/// @nodoc
abstract mixin class _$TodayMoodCopyWith<$Res> implements $TodayMoodCopyWith<$Res> {
  factory _$TodayMoodCopyWith(_TodayMood value, $Res Function(_TodayMood) _then) = __$TodayMoodCopyWithImpl;
@override @useResult
$Res call({
 bool checkedIn, Mood? mood
});




}
/// @nodoc
class __$TodayMoodCopyWithImpl<$Res>
    implements _$TodayMoodCopyWith<$Res> {
  __$TodayMoodCopyWithImpl(this._self, this._then);

  final _TodayMood _self;
  final $Res Function(_TodayMood) _then;

/// Create a copy of TodayMood
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? checkedIn = null,Object? mood = freezed,}) {
  return _then(_TodayMood(
checkedIn: null == checkedIn ? _self.checkedIn : checkedIn // ignore: cast_nullable_to_non_nullable
as bool,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as Mood?,
  ));
}


}

/// @nodoc
mixin _$MoodContact {

 String get name; String get phone;
/// Create a copy of MoodContact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoodContactCopyWith<MoodContact> get copyWith => _$MoodContactCopyWithImpl<MoodContact>(this as MoodContact, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoodContact&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone));
}


@override
int get hashCode => Object.hash(runtimeType,name,phone);

@override
String toString() {
  return 'MoodContact(name: $name, phone: $phone)';
}


}

/// @nodoc
abstract mixin class $MoodContactCopyWith<$Res>  {
  factory $MoodContactCopyWith(MoodContact value, $Res Function(MoodContact) _then) = _$MoodContactCopyWithImpl;
@useResult
$Res call({
 String name, String phone
});




}
/// @nodoc
class _$MoodContactCopyWithImpl<$Res>
    implements $MoodContactCopyWith<$Res> {
  _$MoodContactCopyWithImpl(this._self, this._then);

  final MoodContact _self;
  final $Res Function(MoodContact) _then;

/// Create a copy of MoodContact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? phone = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MoodContact].
extension MoodContactPatterns on MoodContact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoodContact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoodContact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoodContact value)  $default,){
final _that = this;
switch (_that) {
case _MoodContact():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoodContact value)?  $default,){
final _that = this;
switch (_that) {
case _MoodContact() when $default != null:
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
case _MoodContact() when $default != null:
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
case _MoodContact():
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
case _MoodContact() when $default != null:
return $default(_that.name,_that.phone);case _:
  return null;

}
}

}

/// @nodoc


class _MoodContact implements MoodContact {
  const _MoodContact({required this.name, required this.phone});
  

@override final  String name;
@override final  String phone;

/// Create a copy of MoodContact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoodContactCopyWith<_MoodContact> get copyWith => __$MoodContactCopyWithImpl<_MoodContact>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoodContact&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone));
}


@override
int get hashCode => Object.hash(runtimeType,name,phone);

@override
String toString() {
  return 'MoodContact(name: $name, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$MoodContactCopyWith<$Res> implements $MoodContactCopyWith<$Res> {
  factory _$MoodContactCopyWith(_MoodContact value, $Res Function(_MoodContact) _then) = __$MoodContactCopyWithImpl;
@override @useResult
$Res call({
 String name, String phone
});




}
/// @nodoc
class __$MoodContactCopyWithImpl<$Res>
    implements _$MoodContactCopyWith<$Res> {
  __$MoodContactCopyWithImpl(this._self, this._then);

  final _MoodContact _self;
  final $Res Function(_MoodContact) _then;

/// Create a copy of MoodContact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phone = null,}) {
  return _then(_MoodContact(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$MoodCheckInResult {

 Mood get mood; String get reply; List<MoodContact> get contacts;
/// Create a copy of MoodCheckInResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoodCheckInResultCopyWith<MoodCheckInResult> get copyWith => _$MoodCheckInResultCopyWithImpl<MoodCheckInResult>(this as MoodCheckInResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoodCheckInResult&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.reply, reply) || other.reply == reply)&&const DeepCollectionEquality().equals(other.contacts, contacts));
}


@override
int get hashCode => Object.hash(runtimeType,mood,reply,const DeepCollectionEquality().hash(contacts));

@override
String toString() {
  return 'MoodCheckInResult(mood: $mood, reply: $reply, contacts: $contacts)';
}


}

/// @nodoc
abstract mixin class $MoodCheckInResultCopyWith<$Res>  {
  factory $MoodCheckInResultCopyWith(MoodCheckInResult value, $Res Function(MoodCheckInResult) _then) = _$MoodCheckInResultCopyWithImpl;
@useResult
$Res call({
 Mood mood, String reply, List<MoodContact> contacts
});




}
/// @nodoc
class _$MoodCheckInResultCopyWithImpl<$Res>
    implements $MoodCheckInResultCopyWith<$Res> {
  _$MoodCheckInResultCopyWithImpl(this._self, this._then);

  final MoodCheckInResult _self;
  final $Res Function(MoodCheckInResult) _then;

/// Create a copy of MoodCheckInResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mood = null,Object? reply = null,Object? contacts = null,}) {
  return _then(_self.copyWith(
mood: null == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as Mood,reply: null == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as String,contacts: null == contacts ? _self.contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<MoodContact>,
  ));
}

}


/// Adds pattern-matching-related methods to [MoodCheckInResult].
extension MoodCheckInResultPatterns on MoodCheckInResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoodCheckInResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoodCheckInResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoodCheckInResult value)  $default,){
final _that = this;
switch (_that) {
case _MoodCheckInResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoodCheckInResult value)?  $default,){
final _that = this;
switch (_that) {
case _MoodCheckInResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Mood mood,  String reply,  List<MoodContact> contacts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoodCheckInResult() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Mood mood,  String reply,  List<MoodContact> contacts)  $default,) {final _that = this;
switch (_that) {
case _MoodCheckInResult():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Mood mood,  String reply,  List<MoodContact> contacts)?  $default,) {final _that = this;
switch (_that) {
case _MoodCheckInResult() when $default != null:
return $default(_that.mood,_that.reply,_that.contacts);case _:
  return null;

}
}

}

/// @nodoc


class _MoodCheckInResult implements MoodCheckInResult {
  const _MoodCheckInResult({required this.mood, required this.reply, final  List<MoodContact> contacts = const <MoodContact>[]}): _contacts = contacts;
  

@override final  Mood mood;
@override final  String reply;
 final  List<MoodContact> _contacts;
@override@JsonKey() List<MoodContact> get contacts {
  if (_contacts is EqualUnmodifiableListView) return _contacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contacts);
}


/// Create a copy of MoodCheckInResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoodCheckInResultCopyWith<_MoodCheckInResult> get copyWith => __$MoodCheckInResultCopyWithImpl<_MoodCheckInResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoodCheckInResult&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.reply, reply) || other.reply == reply)&&const DeepCollectionEquality().equals(other._contacts, _contacts));
}


@override
int get hashCode => Object.hash(runtimeType,mood,reply,const DeepCollectionEquality().hash(_contacts));

@override
String toString() {
  return 'MoodCheckInResult(mood: $mood, reply: $reply, contacts: $contacts)';
}


}

/// @nodoc
abstract mixin class _$MoodCheckInResultCopyWith<$Res> implements $MoodCheckInResultCopyWith<$Res> {
  factory _$MoodCheckInResultCopyWith(_MoodCheckInResult value, $Res Function(_MoodCheckInResult) _then) = __$MoodCheckInResultCopyWithImpl;
@override @useResult
$Res call({
 Mood mood, String reply, List<MoodContact> contacts
});




}
/// @nodoc
class __$MoodCheckInResultCopyWithImpl<$Res>
    implements _$MoodCheckInResultCopyWith<$Res> {
  __$MoodCheckInResultCopyWithImpl(this._self, this._then);

  final _MoodCheckInResult _self;
  final $Res Function(_MoodCheckInResult) _then;

/// Create a copy of MoodCheckInResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mood = null,Object? reply = null,Object? contacts = null,}) {
  return _then(_MoodCheckInResult(
mood: null == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as Mood,reply: null == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as String,contacts: null == contacts ? _self._contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<MoodContact>,
  ));
}


}

/// @nodoc
mixin _$MoodDay {

 DateTime get date; Mood? get mood;
/// Create a copy of MoodDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoodDayCopyWith<MoodDay> get copyWith => _$MoodDayCopyWithImpl<MoodDay>(this as MoodDay, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoodDay&&(identical(other.date, date) || other.date == date)&&(identical(other.mood, mood) || other.mood == mood));
}


@override
int get hashCode => Object.hash(runtimeType,date,mood);

@override
String toString() {
  return 'MoodDay(date: $date, mood: $mood)';
}


}

/// @nodoc
abstract mixin class $MoodDayCopyWith<$Res>  {
  factory $MoodDayCopyWith(MoodDay value, $Res Function(MoodDay) _then) = _$MoodDayCopyWithImpl;
@useResult
$Res call({
 DateTime date, Mood? mood
});




}
/// @nodoc
class _$MoodDayCopyWithImpl<$Res>
    implements $MoodDayCopyWith<$Res> {
  _$MoodDayCopyWithImpl(this._self, this._then);

  final MoodDay _self;
  final $Res Function(MoodDay) _then;

/// Create a copy of MoodDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? mood = freezed,}) {
  return _then(_self.copyWith(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as Mood?,
  ));
}

}


/// Adds pattern-matching-related methods to [MoodDay].
extension MoodDayPatterns on MoodDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoodDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoodDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoodDay value)  $default,){
final _that = this;
switch (_that) {
case _MoodDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoodDay value)?  $default,){
final _that = this;
switch (_that) {
case _MoodDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  Mood? mood)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoodDay() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  Mood? mood)  $default,) {final _that = this;
switch (_that) {
case _MoodDay():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  Mood? mood)?  $default,) {final _that = this;
switch (_that) {
case _MoodDay() when $default != null:
return $default(_that.date,_that.mood);case _:
  return null;

}
}

}

/// @nodoc


class _MoodDay implements MoodDay {
  const _MoodDay({required this.date, this.mood});
  

@override final  DateTime date;
@override final  Mood? mood;

/// Create a copy of MoodDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoodDayCopyWith<_MoodDay> get copyWith => __$MoodDayCopyWithImpl<_MoodDay>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoodDay&&(identical(other.date, date) || other.date == date)&&(identical(other.mood, mood) || other.mood == mood));
}


@override
int get hashCode => Object.hash(runtimeType,date,mood);

@override
String toString() {
  return 'MoodDay(date: $date, mood: $mood)';
}


}

/// @nodoc
abstract mixin class _$MoodDayCopyWith<$Res> implements $MoodDayCopyWith<$Res> {
  factory _$MoodDayCopyWith(_MoodDay value, $Res Function(_MoodDay) _then) = __$MoodDayCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, Mood? mood
});




}
/// @nodoc
class __$MoodDayCopyWithImpl<$Res>
    implements _$MoodDayCopyWith<$Res> {
  __$MoodDayCopyWithImpl(this._self, this._then);

  final _MoodDay _self;
  final $Res Function(_MoodDay) _then;

/// Create a copy of MoodDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? mood = freezed,}) {
  return _then(_MoodDay(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as Mood?,
  ));
}


}

/// @nodoc
mixin _$MoodEntry {

 Mood get mood; bool get fromChat; String? get note;
/// Create a copy of MoodEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoodEntryCopyWith<MoodEntry> get copyWith => _$MoodEntryCopyWithImpl<MoodEntry>(this as MoodEntry, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoodEntry&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.fromChat, fromChat) || other.fromChat == fromChat)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,mood,fromChat,note);

@override
String toString() {
  return 'MoodEntry(mood: $mood, fromChat: $fromChat, note: $note)';
}


}

/// @nodoc
abstract mixin class $MoodEntryCopyWith<$Res>  {
  factory $MoodEntryCopyWith(MoodEntry value, $Res Function(MoodEntry) _then) = _$MoodEntryCopyWithImpl;
@useResult
$Res call({
 Mood mood, bool fromChat, String? note
});




}
/// @nodoc
class _$MoodEntryCopyWithImpl<$Res>
    implements $MoodEntryCopyWith<$Res> {
  _$MoodEntryCopyWithImpl(this._self, this._then);

  final MoodEntry _self;
  final $Res Function(MoodEntry) _then;

/// Create a copy of MoodEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mood = null,Object? fromChat = null,Object? note = freezed,}) {
  return _then(_self.copyWith(
mood: null == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as Mood,fromChat: null == fromChat ? _self.fromChat : fromChat // ignore: cast_nullable_to_non_nullable
as bool,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MoodEntry].
extension MoodEntryPatterns on MoodEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoodEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoodEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoodEntry value)  $default,){
final _that = this;
switch (_that) {
case _MoodEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoodEntry value)?  $default,){
final _that = this;
switch (_that) {
case _MoodEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Mood mood,  bool fromChat,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoodEntry() when $default != null:
return $default(_that.mood,_that.fromChat,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Mood mood,  bool fromChat,  String? note)  $default,) {final _that = this;
switch (_that) {
case _MoodEntry():
return $default(_that.mood,_that.fromChat,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Mood mood,  bool fromChat,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _MoodEntry() when $default != null:
return $default(_that.mood,_that.fromChat,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _MoodEntry implements MoodEntry {
  const _MoodEntry({required this.mood, required this.fromChat, this.note});
  

@override final  Mood mood;
@override final  bool fromChat;
@override final  String? note;

/// Create a copy of MoodEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoodEntryCopyWith<_MoodEntry> get copyWith => __$MoodEntryCopyWithImpl<_MoodEntry>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoodEntry&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.fromChat, fromChat) || other.fromChat == fromChat)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,mood,fromChat,note);

@override
String toString() {
  return 'MoodEntry(mood: $mood, fromChat: $fromChat, note: $note)';
}


}

/// @nodoc
abstract mixin class _$MoodEntryCopyWith<$Res> implements $MoodEntryCopyWith<$Res> {
  factory _$MoodEntryCopyWith(_MoodEntry value, $Res Function(_MoodEntry) _then) = __$MoodEntryCopyWithImpl;
@override @useResult
$Res call({
 Mood mood, bool fromChat, String? note
});




}
/// @nodoc
class __$MoodEntryCopyWithImpl<$Res>
    implements _$MoodEntryCopyWith<$Res> {
  __$MoodEntryCopyWithImpl(this._self, this._then);

  final _MoodEntry _self;
  final $Res Function(_MoodEntry) _then;

/// Create a copy of MoodEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mood = null,Object? fromChat = null,Object? note = freezed,}) {
  return _then(_MoodEntry(
mood: null == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as Mood,fromChat: null == fromChat ? _self.fromChat : fromChat // ignore: cast_nullable_to_non_nullable
as bool,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$MoodHistory {

 int get elderlyId; String get elderlyName; List<MoodDay> get days; int get goodDays; int get okayDays; int get lowDays; int get lowStreak; MoodEntry? get latest;
/// Create a copy of MoodHistory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoodHistoryCopyWith<MoodHistory> get copyWith => _$MoodHistoryCopyWithImpl<MoodHistory>(this as MoodHistory, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoodHistory&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.elderlyName, elderlyName) || other.elderlyName == elderlyName)&&const DeepCollectionEquality().equals(other.days, days)&&(identical(other.goodDays, goodDays) || other.goodDays == goodDays)&&(identical(other.okayDays, okayDays) || other.okayDays == okayDays)&&(identical(other.lowDays, lowDays) || other.lowDays == lowDays)&&(identical(other.lowStreak, lowStreak) || other.lowStreak == lowStreak)&&(identical(other.latest, latest) || other.latest == latest));
}


@override
int get hashCode => Object.hash(runtimeType,elderlyId,elderlyName,const DeepCollectionEquality().hash(days),goodDays,okayDays,lowDays,lowStreak,latest);

@override
String toString() {
  return 'MoodHistory(elderlyId: $elderlyId, elderlyName: $elderlyName, days: $days, goodDays: $goodDays, okayDays: $okayDays, lowDays: $lowDays, lowStreak: $lowStreak, latest: $latest)';
}


}

/// @nodoc
abstract mixin class $MoodHistoryCopyWith<$Res>  {
  factory $MoodHistoryCopyWith(MoodHistory value, $Res Function(MoodHistory) _then) = _$MoodHistoryCopyWithImpl;
@useResult
$Res call({
 int elderlyId, String elderlyName, List<MoodDay> days, int goodDays, int okayDays, int lowDays, int lowStreak, MoodEntry? latest
});


$MoodEntryCopyWith<$Res>? get latest;

}
/// @nodoc
class _$MoodHistoryCopyWithImpl<$Res>
    implements $MoodHistoryCopyWith<$Res> {
  _$MoodHistoryCopyWithImpl(this._self, this._then);

  final MoodHistory _self;
  final $Res Function(MoodHistory) _then;

/// Create a copy of MoodHistory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? elderlyId = null,Object? elderlyName = null,Object? days = null,Object? goodDays = null,Object? okayDays = null,Object? lowDays = null,Object? lowStreak = null,Object? latest = freezed,}) {
  return _then(_self.copyWith(
elderlyId: null == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int,elderlyName: null == elderlyName ? _self.elderlyName : elderlyName // ignore: cast_nullable_to_non_nullable
as String,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<MoodDay>,goodDays: null == goodDays ? _self.goodDays : goodDays // ignore: cast_nullable_to_non_nullable
as int,okayDays: null == okayDays ? _self.okayDays : okayDays // ignore: cast_nullable_to_non_nullable
as int,lowDays: null == lowDays ? _self.lowDays : lowDays // ignore: cast_nullable_to_non_nullable
as int,lowStreak: null == lowStreak ? _self.lowStreak : lowStreak // ignore: cast_nullable_to_non_nullable
as int,latest: freezed == latest ? _self.latest : latest // ignore: cast_nullable_to_non_nullable
as MoodEntry?,
  ));
}
/// Create a copy of MoodHistory
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoodEntryCopyWith<$Res>? get latest {
    if (_self.latest == null) {
    return null;
  }

  return $MoodEntryCopyWith<$Res>(_self.latest!, (value) {
    return _then(_self.copyWith(latest: value));
  });
}
}


/// Adds pattern-matching-related methods to [MoodHistory].
extension MoodHistoryPatterns on MoodHistory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoodHistory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoodHistory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoodHistory value)  $default,){
final _that = this;
switch (_that) {
case _MoodHistory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoodHistory value)?  $default,){
final _that = this;
switch (_that) {
case _MoodHistory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int elderlyId,  String elderlyName,  List<MoodDay> days,  int goodDays,  int okayDays,  int lowDays,  int lowStreak,  MoodEntry? latest)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoodHistory() when $default != null:
return $default(_that.elderlyId,_that.elderlyName,_that.days,_that.goodDays,_that.okayDays,_that.lowDays,_that.lowStreak,_that.latest);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int elderlyId,  String elderlyName,  List<MoodDay> days,  int goodDays,  int okayDays,  int lowDays,  int lowStreak,  MoodEntry? latest)  $default,) {final _that = this;
switch (_that) {
case _MoodHistory():
return $default(_that.elderlyId,_that.elderlyName,_that.days,_that.goodDays,_that.okayDays,_that.lowDays,_that.lowStreak,_that.latest);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int elderlyId,  String elderlyName,  List<MoodDay> days,  int goodDays,  int okayDays,  int lowDays,  int lowStreak,  MoodEntry? latest)?  $default,) {final _that = this;
switch (_that) {
case _MoodHistory() when $default != null:
return $default(_that.elderlyId,_that.elderlyName,_that.days,_that.goodDays,_that.okayDays,_that.lowDays,_that.lowStreak,_that.latest);case _:
  return null;

}
}

}

/// @nodoc


class _MoodHistory extends MoodHistory {
  const _MoodHistory({required this.elderlyId, required this.elderlyName, required final  List<MoodDay> days, required this.goodDays, required this.okayDays, required this.lowDays, required this.lowStreak, this.latest}): _days = days,super._();
  

@override final  int elderlyId;
@override final  String elderlyName;
 final  List<MoodDay> _days;
@override List<MoodDay> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

@override final  int goodDays;
@override final  int okayDays;
@override final  int lowDays;
@override final  int lowStreak;
@override final  MoodEntry? latest;

/// Create a copy of MoodHistory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoodHistoryCopyWith<_MoodHistory> get copyWith => __$MoodHistoryCopyWithImpl<_MoodHistory>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoodHistory&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.elderlyName, elderlyName) || other.elderlyName == elderlyName)&&const DeepCollectionEquality().equals(other._days, _days)&&(identical(other.goodDays, goodDays) || other.goodDays == goodDays)&&(identical(other.okayDays, okayDays) || other.okayDays == okayDays)&&(identical(other.lowDays, lowDays) || other.lowDays == lowDays)&&(identical(other.lowStreak, lowStreak) || other.lowStreak == lowStreak)&&(identical(other.latest, latest) || other.latest == latest));
}


@override
int get hashCode => Object.hash(runtimeType,elderlyId,elderlyName,const DeepCollectionEquality().hash(_days),goodDays,okayDays,lowDays,lowStreak,latest);

@override
String toString() {
  return 'MoodHistory(elderlyId: $elderlyId, elderlyName: $elderlyName, days: $days, goodDays: $goodDays, okayDays: $okayDays, lowDays: $lowDays, lowStreak: $lowStreak, latest: $latest)';
}


}

/// @nodoc
abstract mixin class _$MoodHistoryCopyWith<$Res> implements $MoodHistoryCopyWith<$Res> {
  factory _$MoodHistoryCopyWith(_MoodHistory value, $Res Function(_MoodHistory) _then) = __$MoodHistoryCopyWithImpl;
@override @useResult
$Res call({
 int elderlyId, String elderlyName, List<MoodDay> days, int goodDays, int okayDays, int lowDays, int lowStreak, MoodEntry? latest
});


@override $MoodEntryCopyWith<$Res>? get latest;

}
/// @nodoc
class __$MoodHistoryCopyWithImpl<$Res>
    implements _$MoodHistoryCopyWith<$Res> {
  __$MoodHistoryCopyWithImpl(this._self, this._then);

  final _MoodHistory _self;
  final $Res Function(_MoodHistory) _then;

/// Create a copy of MoodHistory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? elderlyId = null,Object? elderlyName = null,Object? days = null,Object? goodDays = null,Object? okayDays = null,Object? lowDays = null,Object? lowStreak = null,Object? latest = freezed,}) {
  return _then(_MoodHistory(
elderlyId: null == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int,elderlyName: null == elderlyName ? _self.elderlyName : elderlyName // ignore: cast_nullable_to_non_nullable
as String,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<MoodDay>,goodDays: null == goodDays ? _self.goodDays : goodDays // ignore: cast_nullable_to_non_nullable
as int,okayDays: null == okayDays ? _self.okayDays : okayDays // ignore: cast_nullable_to_non_nullable
as int,lowDays: null == lowDays ? _self.lowDays : lowDays // ignore: cast_nullable_to_non_nullable
as int,lowStreak: null == lowStreak ? _self.lowStreak : lowStreak // ignore: cast_nullable_to_non_nullable
as int,latest: freezed == latest ? _self.latest : latest // ignore: cast_nullable_to_non_nullable
as MoodEntry?,
  ));
}

/// Create a copy of MoodHistory
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoodEntryCopyWith<$Res>? get latest {
    if (_self.latest == null) {
    return null;
  }

  return $MoodEntryCopyWith<$Res>(_self.latest!, (value) {
    return _then(_self.copyWith(latest: value));
  });
}
}

// dart format on
