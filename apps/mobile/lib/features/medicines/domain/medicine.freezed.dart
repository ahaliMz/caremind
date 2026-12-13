// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'medicine.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ClockTime {

 int get hour; int get minute;
/// Create a copy of ClockTime
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClockTimeCopyWith<ClockTime> get copyWith => _$ClockTimeCopyWithImpl<ClockTime>(this as ClockTime, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClockTime&&(identical(other.hour, hour) || other.hour == hour)&&(identical(other.minute, minute) || other.minute == minute));
}


@override
int get hashCode => Object.hash(runtimeType,hour,minute);

@override
String toString() {
  return 'ClockTime(hour: $hour, minute: $minute)';
}


}

/// @nodoc
abstract mixin class $ClockTimeCopyWith<$Res>  {
  factory $ClockTimeCopyWith(ClockTime value, $Res Function(ClockTime) _then) = _$ClockTimeCopyWithImpl;
@useResult
$Res call({
 int hour, int minute
});




}
/// @nodoc
class _$ClockTimeCopyWithImpl<$Res>
    implements $ClockTimeCopyWith<$Res> {
  _$ClockTimeCopyWithImpl(this._self, this._then);

  final ClockTime _self;
  final $Res Function(ClockTime) _then;

/// Create a copy of ClockTime
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hour = null,Object? minute = null,}) {
  return _then(_self.copyWith(
hour: null == hour ? _self.hour : hour // ignore: cast_nullable_to_non_nullable
as int,minute: null == minute ? _self.minute : minute // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ClockTime].
extension ClockTimePatterns on ClockTime {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClockTime value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClockTime() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClockTime value)  $default,){
final _that = this;
switch (_that) {
case _ClockTime():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClockTime value)?  $default,){
final _that = this;
switch (_that) {
case _ClockTime() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int hour,  int minute)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClockTime() when $default != null:
return $default(_that.hour,_that.minute);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int hour,  int minute)  $default,) {final _that = this;
switch (_that) {
case _ClockTime():
return $default(_that.hour,_that.minute);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int hour,  int minute)?  $default,) {final _that = this;
switch (_that) {
case _ClockTime() when $default != null:
return $default(_that.hour,_that.minute);case _:
  return null;

}
}

}

/// @nodoc


class _ClockTime extends ClockTime {
  const _ClockTime({required this.hour, required this.minute}): super._();
  

@override final  int hour;
@override final  int minute;

/// Create a copy of ClockTime
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClockTimeCopyWith<_ClockTime> get copyWith => __$ClockTimeCopyWithImpl<_ClockTime>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClockTime&&(identical(other.hour, hour) || other.hour == hour)&&(identical(other.minute, minute) || other.minute == minute));
}


@override
int get hashCode => Object.hash(runtimeType,hour,minute);

@override
String toString() {
  return 'ClockTime(hour: $hour, minute: $minute)';
}


}

/// @nodoc
abstract mixin class _$ClockTimeCopyWith<$Res> implements $ClockTimeCopyWith<$Res> {
  factory _$ClockTimeCopyWith(_ClockTime value, $Res Function(_ClockTime) _then) = __$ClockTimeCopyWithImpl;
@override @useResult
$Res call({
 int hour, int minute
});




}
/// @nodoc
class __$ClockTimeCopyWithImpl<$Res>
    implements _$ClockTimeCopyWith<$Res> {
  __$ClockTimeCopyWithImpl(this._self, this._then);

  final _ClockTime _self;
  final $Res Function(_ClockTime) _then;

/// Create a copy of ClockTime
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hour = null,Object? minute = null,}) {
  return _then(_ClockTime(
hour: null == hour ? _self.hour : hour // ignore: cast_nullable_to_non_nullable
as int,minute: null == minute ? _self.minute : minute // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$MedicineSchedule {

 int get id; ClockTime get time;
/// Create a copy of MedicineSchedule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedicineScheduleCopyWith<MedicineSchedule> get copyWith => _$MedicineScheduleCopyWithImpl<MedicineSchedule>(this as MedicineSchedule, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MedicineSchedule&&(identical(other.id, id) || other.id == id)&&(identical(other.time, time) || other.time == time));
}


@override
int get hashCode => Object.hash(runtimeType,id,time);

@override
String toString() {
  return 'MedicineSchedule(id: $id, time: $time)';
}


}

/// @nodoc
abstract mixin class $MedicineScheduleCopyWith<$Res>  {
  factory $MedicineScheduleCopyWith(MedicineSchedule value, $Res Function(MedicineSchedule) _then) = _$MedicineScheduleCopyWithImpl;
@useResult
$Res call({
 int id, ClockTime time
});


$ClockTimeCopyWith<$Res> get time;

}
/// @nodoc
class _$MedicineScheduleCopyWithImpl<$Res>
    implements $MedicineScheduleCopyWith<$Res> {
  _$MedicineScheduleCopyWithImpl(this._self, this._then);

  final MedicineSchedule _self;
  final $Res Function(MedicineSchedule) _then;

/// Create a copy of MedicineSchedule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? time = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as ClockTime,
  ));
}
/// Create a copy of MedicineSchedule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClockTimeCopyWith<$Res> get time {
  
  return $ClockTimeCopyWith<$Res>(_self.time, (value) {
    return _then(_self.copyWith(time: value));
  });
}
}


/// Adds pattern-matching-related methods to [MedicineSchedule].
extension MedicineSchedulePatterns on MedicineSchedule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MedicineSchedule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MedicineSchedule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MedicineSchedule value)  $default,){
final _that = this;
switch (_that) {
case _MedicineSchedule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MedicineSchedule value)?  $default,){
final _that = this;
switch (_that) {
case _MedicineSchedule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  ClockTime time)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MedicineSchedule() when $default != null:
return $default(_that.id,_that.time);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  ClockTime time)  $default,) {final _that = this;
switch (_that) {
case _MedicineSchedule():
return $default(_that.id,_that.time);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  ClockTime time)?  $default,) {final _that = this;
switch (_that) {
case _MedicineSchedule() when $default != null:
return $default(_that.id,_that.time);case _:
  return null;

}
}

}

/// @nodoc


class _MedicineSchedule implements MedicineSchedule {
  const _MedicineSchedule({required this.id, required this.time});
  

@override final  int id;
@override final  ClockTime time;

/// Create a copy of MedicineSchedule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MedicineScheduleCopyWith<_MedicineSchedule> get copyWith => __$MedicineScheduleCopyWithImpl<_MedicineSchedule>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MedicineSchedule&&(identical(other.id, id) || other.id == id)&&(identical(other.time, time) || other.time == time));
}


@override
int get hashCode => Object.hash(runtimeType,id,time);

@override
String toString() {
  return 'MedicineSchedule(id: $id, time: $time)';
}


}

/// @nodoc
abstract mixin class _$MedicineScheduleCopyWith<$Res> implements $MedicineScheduleCopyWith<$Res> {
  factory _$MedicineScheduleCopyWith(_MedicineSchedule value, $Res Function(_MedicineSchedule) _then) = __$MedicineScheduleCopyWithImpl;
@override @useResult
$Res call({
 int id, ClockTime time
});


@override $ClockTimeCopyWith<$Res> get time;

}
/// @nodoc
class __$MedicineScheduleCopyWithImpl<$Res>
    implements _$MedicineScheduleCopyWith<$Res> {
  __$MedicineScheduleCopyWithImpl(this._self, this._then);

  final _MedicineSchedule _self;
  final $Res Function(_MedicineSchedule) _then;

/// Create a copy of MedicineSchedule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? time = null,}) {
  return _then(_MedicineSchedule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as ClockTime,
  ));
}

/// Create a copy of MedicineSchedule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClockTimeCopyWith<$Res> get time {
  
  return $ClockTimeCopyWith<$Res>(_self.time, (value) {
    return _then(_self.copyWith(time: value));
  });
}
}

/// @nodoc
mixin _$Medicine {

 int get id; String get name; String get dosage; String get instructions; int? get elderlyId; String get elderlyName; List<MedicineSchedule> get schedules;
/// Create a copy of Medicine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedicineCopyWith<Medicine> get copyWith => _$MedicineCopyWithImpl<Medicine>(this as Medicine, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Medicine&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.dosage, dosage) || other.dosage == dosage)&&(identical(other.instructions, instructions) || other.instructions == instructions)&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.elderlyName, elderlyName) || other.elderlyName == elderlyName)&&const DeepCollectionEquality().equals(other.schedules, schedules));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,dosage,instructions,elderlyId,elderlyName,const DeepCollectionEquality().hash(schedules));

@override
String toString() {
  return 'Medicine(id: $id, name: $name, dosage: $dosage, instructions: $instructions, elderlyId: $elderlyId, elderlyName: $elderlyName, schedules: $schedules)';
}


}

/// @nodoc
abstract mixin class $MedicineCopyWith<$Res>  {
  factory $MedicineCopyWith(Medicine value, $Res Function(Medicine) _then) = _$MedicineCopyWithImpl;
@useResult
$Res call({
 int id, String name, String dosage, String instructions, int? elderlyId, String elderlyName, List<MedicineSchedule> schedules
});




}
/// @nodoc
class _$MedicineCopyWithImpl<$Res>
    implements $MedicineCopyWith<$Res> {
  _$MedicineCopyWithImpl(this._self, this._then);

  final Medicine _self;
  final $Res Function(Medicine) _then;

/// Create a copy of Medicine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? dosage = null,Object? instructions = null,Object? elderlyId = freezed,Object? elderlyName = null,Object? schedules = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,instructions: null == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String,elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,elderlyName: null == elderlyName ? _self.elderlyName : elderlyName // ignore: cast_nullable_to_non_nullable
as String,schedules: null == schedules ? _self.schedules : schedules // ignore: cast_nullable_to_non_nullable
as List<MedicineSchedule>,
  ));
}

}


/// Adds pattern-matching-related methods to [Medicine].
extension MedicinePatterns on Medicine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Medicine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Medicine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Medicine value)  $default,){
final _that = this;
switch (_that) {
case _Medicine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Medicine value)?  $default,){
final _that = this;
switch (_that) {
case _Medicine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String dosage,  String instructions,  int? elderlyId,  String elderlyName,  List<MedicineSchedule> schedules)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Medicine() when $default != null:
return $default(_that.id,_that.name,_that.dosage,_that.instructions,_that.elderlyId,_that.elderlyName,_that.schedules);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String dosage,  String instructions,  int? elderlyId,  String elderlyName,  List<MedicineSchedule> schedules)  $default,) {final _that = this;
switch (_that) {
case _Medicine():
return $default(_that.id,_that.name,_that.dosage,_that.instructions,_that.elderlyId,_that.elderlyName,_that.schedules);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String dosage,  String instructions,  int? elderlyId,  String elderlyName,  List<MedicineSchedule> schedules)?  $default,) {final _that = this;
switch (_that) {
case _Medicine() when $default != null:
return $default(_that.id,_that.name,_that.dosage,_that.instructions,_that.elderlyId,_that.elderlyName,_that.schedules);case _:
  return null;

}
}

}

/// @nodoc


class _Medicine implements Medicine {
  const _Medicine({required this.id, required this.name, this.dosage = '', this.instructions = '', this.elderlyId, this.elderlyName = '', final  List<MedicineSchedule> schedules = const <MedicineSchedule>[]}): _schedules = schedules;
  

@override final  int id;
@override final  String name;
@override@JsonKey() final  String dosage;
@override@JsonKey() final  String instructions;
@override final  int? elderlyId;
@override@JsonKey() final  String elderlyName;
 final  List<MedicineSchedule> _schedules;
@override@JsonKey() List<MedicineSchedule> get schedules {
  if (_schedules is EqualUnmodifiableListView) return _schedules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_schedules);
}


/// Create a copy of Medicine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MedicineCopyWith<_Medicine> get copyWith => __$MedicineCopyWithImpl<_Medicine>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Medicine&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.dosage, dosage) || other.dosage == dosage)&&(identical(other.instructions, instructions) || other.instructions == instructions)&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.elderlyName, elderlyName) || other.elderlyName == elderlyName)&&const DeepCollectionEquality().equals(other._schedules, _schedules));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,dosage,instructions,elderlyId,elderlyName,const DeepCollectionEquality().hash(_schedules));

@override
String toString() {
  return 'Medicine(id: $id, name: $name, dosage: $dosage, instructions: $instructions, elderlyId: $elderlyId, elderlyName: $elderlyName, schedules: $schedules)';
}


}

/// @nodoc
abstract mixin class _$MedicineCopyWith<$Res> implements $MedicineCopyWith<$Res> {
  factory _$MedicineCopyWith(_Medicine value, $Res Function(_Medicine) _then) = __$MedicineCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String dosage, String instructions, int? elderlyId, String elderlyName, List<MedicineSchedule> schedules
});




}
/// @nodoc
class __$MedicineCopyWithImpl<$Res>
    implements _$MedicineCopyWith<$Res> {
  __$MedicineCopyWithImpl(this._self, this._then);

  final _Medicine _self;
  final $Res Function(_Medicine) _then;

/// Create a copy of Medicine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? dosage = null,Object? instructions = null,Object? elderlyId = freezed,Object? elderlyName = null,Object? schedules = null,}) {
  return _then(_Medicine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,instructions: null == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String,elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,elderlyName: null == elderlyName ? _self.elderlyName : elderlyName // ignore: cast_nullable_to_non_nullable
as String,schedules: null == schedules ? _self._schedules : schedules // ignore: cast_nullable_to_non_nullable
as List<MedicineSchedule>,
  ));
}


}

/// @nodoc
mixin _$TodayDose {

/// The dose log's id; null for a medicine still waiting to sync.
 int? get logId; int? get medicineId; int? get scheduleId; String get name; String get dosage; String get instructions; ClockTime? get time; DoseStatus get status;
/// Create a copy of TodayDose
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodayDoseCopyWith<TodayDose> get copyWith => _$TodayDoseCopyWithImpl<TodayDose>(this as TodayDose, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodayDose&&(identical(other.logId, logId) || other.logId == logId)&&(identical(other.medicineId, medicineId) || other.medicineId == medicineId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&(identical(other.name, name) || other.name == name)&&(identical(other.dosage, dosage) || other.dosage == dosage)&&(identical(other.instructions, instructions) || other.instructions == instructions)&&(identical(other.time, time) || other.time == time)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,logId,medicineId,scheduleId,name,dosage,instructions,time,status);

@override
String toString() {
  return 'TodayDose(logId: $logId, medicineId: $medicineId, scheduleId: $scheduleId, name: $name, dosage: $dosage, instructions: $instructions, time: $time, status: $status)';
}


}

/// @nodoc
abstract mixin class $TodayDoseCopyWith<$Res>  {
  factory $TodayDoseCopyWith(TodayDose value, $Res Function(TodayDose) _then) = _$TodayDoseCopyWithImpl;
@useResult
$Res call({
 int? logId, int? medicineId, int? scheduleId, String name, String dosage, String instructions, ClockTime? time, DoseStatus status
});


$ClockTimeCopyWith<$Res>? get time;

}
/// @nodoc
class _$TodayDoseCopyWithImpl<$Res>
    implements $TodayDoseCopyWith<$Res> {
  _$TodayDoseCopyWithImpl(this._self, this._then);

  final TodayDose _self;
  final $Res Function(TodayDose) _then;

/// Create a copy of TodayDose
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? logId = freezed,Object? medicineId = freezed,Object? scheduleId = freezed,Object? name = null,Object? dosage = null,Object? instructions = null,Object? time = freezed,Object? status = null,}) {
  return _then(_self.copyWith(
logId: freezed == logId ? _self.logId : logId // ignore: cast_nullable_to_non_nullable
as int?,medicineId: freezed == medicineId ? _self.medicineId : medicineId // ignore: cast_nullable_to_non_nullable
as int?,scheduleId: freezed == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,instructions: null == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as ClockTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DoseStatus,
  ));
}
/// Create a copy of TodayDose
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClockTimeCopyWith<$Res>? get time {
    if (_self.time == null) {
    return null;
  }

  return $ClockTimeCopyWith<$Res>(_self.time!, (value) {
    return _then(_self.copyWith(time: value));
  });
}
}


/// Adds pattern-matching-related methods to [TodayDose].
extension TodayDosePatterns on TodayDose {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TodayDose value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TodayDose() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TodayDose value)  $default,){
final _that = this;
switch (_that) {
case _TodayDose():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TodayDose value)?  $default,){
final _that = this;
switch (_that) {
case _TodayDose() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? logId,  int? medicineId,  int? scheduleId,  String name,  String dosage,  String instructions,  ClockTime? time,  DoseStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TodayDose() when $default != null:
return $default(_that.logId,_that.medicineId,_that.scheduleId,_that.name,_that.dosage,_that.instructions,_that.time,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? logId,  int? medicineId,  int? scheduleId,  String name,  String dosage,  String instructions,  ClockTime? time,  DoseStatus status)  $default,) {final _that = this;
switch (_that) {
case _TodayDose():
return $default(_that.logId,_that.medicineId,_that.scheduleId,_that.name,_that.dosage,_that.instructions,_that.time,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? logId,  int? medicineId,  int? scheduleId,  String name,  String dosage,  String instructions,  ClockTime? time,  DoseStatus status)?  $default,) {final _that = this;
switch (_that) {
case _TodayDose() when $default != null:
return $default(_that.logId,_that.medicineId,_that.scheduleId,_that.name,_that.dosage,_that.instructions,_that.time,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _TodayDose implements TodayDose {
  const _TodayDose({this.logId, this.medicineId, this.scheduleId, required this.name, this.dosage = '', this.instructions = '', this.time, required this.status});
  

/// The dose log's id; null for a medicine still waiting to sync.
@override final  int? logId;
@override final  int? medicineId;
@override final  int? scheduleId;
@override final  String name;
@override@JsonKey() final  String dosage;
@override@JsonKey() final  String instructions;
@override final  ClockTime? time;
@override final  DoseStatus status;

/// Create a copy of TodayDose
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TodayDoseCopyWith<_TodayDose> get copyWith => __$TodayDoseCopyWithImpl<_TodayDose>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TodayDose&&(identical(other.logId, logId) || other.logId == logId)&&(identical(other.medicineId, medicineId) || other.medicineId == medicineId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&(identical(other.name, name) || other.name == name)&&(identical(other.dosage, dosage) || other.dosage == dosage)&&(identical(other.instructions, instructions) || other.instructions == instructions)&&(identical(other.time, time) || other.time == time)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,logId,medicineId,scheduleId,name,dosage,instructions,time,status);

@override
String toString() {
  return 'TodayDose(logId: $logId, medicineId: $medicineId, scheduleId: $scheduleId, name: $name, dosage: $dosage, instructions: $instructions, time: $time, status: $status)';
}


}

/// @nodoc
abstract mixin class _$TodayDoseCopyWith<$Res> implements $TodayDoseCopyWith<$Res> {
  factory _$TodayDoseCopyWith(_TodayDose value, $Res Function(_TodayDose) _then) = __$TodayDoseCopyWithImpl;
@override @useResult
$Res call({
 int? logId, int? medicineId, int? scheduleId, String name, String dosage, String instructions, ClockTime? time, DoseStatus status
});


@override $ClockTimeCopyWith<$Res>? get time;

}
/// @nodoc
class __$TodayDoseCopyWithImpl<$Res>
    implements _$TodayDoseCopyWith<$Res> {
  __$TodayDoseCopyWithImpl(this._self, this._then);

  final _TodayDose _self;
  final $Res Function(_TodayDose) _then;

/// Create a copy of TodayDose
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? logId = freezed,Object? medicineId = freezed,Object? scheduleId = freezed,Object? name = null,Object? dosage = null,Object? instructions = null,Object? time = freezed,Object? status = null,}) {
  return _then(_TodayDose(
logId: freezed == logId ? _self.logId : logId // ignore: cast_nullable_to_non_nullable
as int?,medicineId: freezed == medicineId ? _self.medicineId : medicineId // ignore: cast_nullable_to_non_nullable
as int?,scheduleId: freezed == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,instructions: null == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as ClockTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DoseStatus,
  ));
}

/// Create a copy of TodayDose
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClockTimeCopyWith<$Res>? get time {
    if (_self.time == null) {
    return null;
  }

  return $ClockTimeCopyWith<$Res>(_self.time!, (value) {
    return _then(_self.copyWith(time: value));
  });
}
}

/// @nodoc
mixin _$MedicineDraft {

/// Who it is for; the server uses the signed-in elderly person when null.
 int? get elderlyId; String get name; String get dosage; String get instructions; List<ClockTime> get times;
/// Create a copy of MedicineDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedicineDraftCopyWith<MedicineDraft> get copyWith => _$MedicineDraftCopyWithImpl<MedicineDraft>(this as MedicineDraft, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MedicineDraft&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.name, name) || other.name == name)&&(identical(other.dosage, dosage) || other.dosage == dosage)&&(identical(other.instructions, instructions) || other.instructions == instructions)&&const DeepCollectionEquality().equals(other.times, times));
}


@override
int get hashCode => Object.hash(runtimeType,elderlyId,name,dosage,instructions,const DeepCollectionEquality().hash(times));

@override
String toString() {
  return 'MedicineDraft(elderlyId: $elderlyId, name: $name, dosage: $dosage, instructions: $instructions, times: $times)';
}


}

/// @nodoc
abstract mixin class $MedicineDraftCopyWith<$Res>  {
  factory $MedicineDraftCopyWith(MedicineDraft value, $Res Function(MedicineDraft) _then) = _$MedicineDraftCopyWithImpl;
@useResult
$Res call({
 int? elderlyId, String name, String dosage, String instructions, List<ClockTime> times
});




}
/// @nodoc
class _$MedicineDraftCopyWithImpl<$Res>
    implements $MedicineDraftCopyWith<$Res> {
  _$MedicineDraftCopyWithImpl(this._self, this._then);

  final MedicineDraft _self;
  final $Res Function(MedicineDraft) _then;

/// Create a copy of MedicineDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? elderlyId = freezed,Object? name = null,Object? dosage = null,Object? instructions = null,Object? times = null,}) {
  return _then(_self.copyWith(
elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,instructions: null == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String,times: null == times ? _self.times : times // ignore: cast_nullable_to_non_nullable
as List<ClockTime>,
  ));
}

}


/// Adds pattern-matching-related methods to [MedicineDraft].
extension MedicineDraftPatterns on MedicineDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MedicineDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MedicineDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MedicineDraft value)  $default,){
final _that = this;
switch (_that) {
case _MedicineDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MedicineDraft value)?  $default,){
final _that = this;
switch (_that) {
case _MedicineDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? elderlyId,  String name,  String dosage,  String instructions,  List<ClockTime> times)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MedicineDraft() when $default != null:
return $default(_that.elderlyId,_that.name,_that.dosage,_that.instructions,_that.times);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? elderlyId,  String name,  String dosage,  String instructions,  List<ClockTime> times)  $default,) {final _that = this;
switch (_that) {
case _MedicineDraft():
return $default(_that.elderlyId,_that.name,_that.dosage,_that.instructions,_that.times);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? elderlyId,  String name,  String dosage,  String instructions,  List<ClockTime> times)?  $default,) {final _that = this;
switch (_that) {
case _MedicineDraft() when $default != null:
return $default(_that.elderlyId,_that.name,_that.dosage,_that.instructions,_that.times);case _:
  return null;

}
}

}

/// @nodoc


class _MedicineDraft implements MedicineDraft {
  const _MedicineDraft({this.elderlyId, required this.name, this.dosage = '', this.instructions = '', required final  List<ClockTime> times}): _times = times;
  

/// Who it is for; the server uses the signed-in elderly person when null.
@override final  int? elderlyId;
@override final  String name;
@override@JsonKey() final  String dosage;
@override@JsonKey() final  String instructions;
 final  List<ClockTime> _times;
@override List<ClockTime> get times {
  if (_times is EqualUnmodifiableListView) return _times;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_times);
}


/// Create a copy of MedicineDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MedicineDraftCopyWith<_MedicineDraft> get copyWith => __$MedicineDraftCopyWithImpl<_MedicineDraft>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MedicineDraft&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.name, name) || other.name == name)&&(identical(other.dosage, dosage) || other.dosage == dosage)&&(identical(other.instructions, instructions) || other.instructions == instructions)&&const DeepCollectionEquality().equals(other._times, _times));
}


@override
int get hashCode => Object.hash(runtimeType,elderlyId,name,dosage,instructions,const DeepCollectionEquality().hash(_times));

@override
String toString() {
  return 'MedicineDraft(elderlyId: $elderlyId, name: $name, dosage: $dosage, instructions: $instructions, times: $times)';
}


}

/// @nodoc
abstract mixin class _$MedicineDraftCopyWith<$Res> implements $MedicineDraftCopyWith<$Res> {
  factory _$MedicineDraftCopyWith(_MedicineDraft value, $Res Function(_MedicineDraft) _then) = __$MedicineDraftCopyWithImpl;
@override @useResult
$Res call({
 int? elderlyId, String name, String dosage, String instructions, List<ClockTime> times
});




}
/// @nodoc
class __$MedicineDraftCopyWithImpl<$Res>
    implements _$MedicineDraftCopyWith<$Res> {
  __$MedicineDraftCopyWithImpl(this._self, this._then);

  final _MedicineDraft _self;
  final $Res Function(_MedicineDraft) _then;

/// Create a copy of MedicineDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? elderlyId = freezed,Object? name = null,Object? dosage = null,Object? instructions = null,Object? times = null,}) {
  return _then(_MedicineDraft(
elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,instructions: null == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String,times: null == times ? _self._times : times // ignore: cast_nullable_to_non_nullable
as List<ClockTime>,
  ));
}


}

// dart format on
