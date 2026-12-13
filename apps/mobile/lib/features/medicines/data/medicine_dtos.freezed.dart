// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'medicine_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScheduleDto {

@JsonKey(fromJson: _int) int get id;@JsonKey(fromJson: _text) String get timeOfDay;
/// Create a copy of ScheduleDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleDtoCopyWith<ScheduleDto> get copyWith => _$ScheduleDtoCopyWithImpl<ScheduleDto>(this as ScheduleDto, _$identity);

  /// Serializes this ScheduleDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleDto&&(identical(other.id, id) || other.id == id)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,timeOfDay);

@override
String toString() {
  return 'ScheduleDto(id: $id, timeOfDay: $timeOfDay)';
}


}

/// @nodoc
abstract mixin class $ScheduleDtoCopyWith<$Res>  {
  factory $ScheduleDtoCopyWith(ScheduleDto value, $Res Function(ScheduleDto) _then) = _$ScheduleDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _int) int id,@JsonKey(fromJson: _text) String timeOfDay
});




}
/// @nodoc
class _$ScheduleDtoCopyWithImpl<$Res>
    implements $ScheduleDtoCopyWith<$Res> {
  _$ScheduleDtoCopyWithImpl(this._self, this._then);

  final ScheduleDto _self;
  final $Res Function(ScheduleDto) _then;

/// Create a copy of ScheduleDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? timeOfDay = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,timeOfDay: null == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleDto].
extension ScheduleDtoPatterns on ScheduleDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleDto value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleDto value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String timeOfDay)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleDto() when $default != null:
return $default(_that.id,_that.timeOfDay);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String timeOfDay)  $default,) {final _that = this;
switch (_that) {
case _ScheduleDto():
return $default(_that.id,_that.timeOfDay);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String timeOfDay)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleDto() when $default != null:
return $default(_that.id,_that.timeOfDay);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ScheduleDto implements ScheduleDto {
  const _ScheduleDto({@JsonKey(fromJson: _int) required this.id, @JsonKey(fromJson: _text) this.timeOfDay = ''});
  factory _ScheduleDto.fromJson(Map<String, dynamic> json) => _$ScheduleDtoFromJson(json);

@override@JsonKey(fromJson: _int) final  int id;
@override@JsonKey(fromJson: _text) final  String timeOfDay;

/// Create a copy of ScheduleDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleDtoCopyWith<_ScheduleDto> get copyWith => __$ScheduleDtoCopyWithImpl<_ScheduleDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScheduleDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleDto&&(identical(other.id, id) || other.id == id)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,timeOfDay);

@override
String toString() {
  return 'ScheduleDto(id: $id, timeOfDay: $timeOfDay)';
}


}

/// @nodoc
abstract mixin class _$ScheduleDtoCopyWith<$Res> implements $ScheduleDtoCopyWith<$Res> {
  factory _$ScheduleDtoCopyWith(_ScheduleDto value, $Res Function(_ScheduleDto) _then) = __$ScheduleDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _int) int id,@JsonKey(fromJson: _text) String timeOfDay
});




}
/// @nodoc
class __$ScheduleDtoCopyWithImpl<$Res>
    implements _$ScheduleDtoCopyWith<$Res> {
  __$ScheduleDtoCopyWithImpl(this._self, this._then);

  final _ScheduleDto _self;
  final $Res Function(_ScheduleDto) _then;

/// Create a copy of ScheduleDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? timeOfDay = null,}) {
  return _then(_ScheduleDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,timeOfDay: null == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MedicineDto {

@JsonKey(fromJson: _int) int get id;@JsonKey(fromJson: _text) String get name;@JsonKey(fromJson: _text) String get dosage;@JsonKey(fromJson: _text) String get instructions;@JsonKey(fromJson: _intOrNull) int? get elderlyId;@JsonKey(fromJson: _text) String get elderlyFirstName;@JsonKey(fromJson: _text) String get elderlyLastName; List<ScheduleDto> get schedules;
/// Create a copy of MedicineDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedicineDtoCopyWith<MedicineDto> get copyWith => _$MedicineDtoCopyWithImpl<MedicineDto>(this as MedicineDto, _$identity);

  /// Serializes this MedicineDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MedicineDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.dosage, dosage) || other.dosage == dosage)&&(identical(other.instructions, instructions) || other.instructions == instructions)&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.elderlyFirstName, elderlyFirstName) || other.elderlyFirstName == elderlyFirstName)&&(identical(other.elderlyLastName, elderlyLastName) || other.elderlyLastName == elderlyLastName)&&const DeepCollectionEquality().equals(other.schedules, schedules));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,dosage,instructions,elderlyId,elderlyFirstName,elderlyLastName,const DeepCollectionEquality().hash(schedules));

@override
String toString() {
  return 'MedicineDto(id: $id, name: $name, dosage: $dosage, instructions: $instructions, elderlyId: $elderlyId, elderlyFirstName: $elderlyFirstName, elderlyLastName: $elderlyLastName, schedules: $schedules)';
}


}

/// @nodoc
abstract mixin class $MedicineDtoCopyWith<$Res>  {
  factory $MedicineDtoCopyWith(MedicineDto value, $Res Function(MedicineDto) _then) = _$MedicineDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _int) int id,@JsonKey(fromJson: _text) String name,@JsonKey(fromJson: _text) String dosage,@JsonKey(fromJson: _text) String instructions,@JsonKey(fromJson: _intOrNull) int? elderlyId,@JsonKey(fromJson: _text) String elderlyFirstName,@JsonKey(fromJson: _text) String elderlyLastName, List<ScheduleDto> schedules
});




}
/// @nodoc
class _$MedicineDtoCopyWithImpl<$Res>
    implements $MedicineDtoCopyWith<$Res> {
  _$MedicineDtoCopyWithImpl(this._self, this._then);

  final MedicineDto _self;
  final $Res Function(MedicineDto) _then;

/// Create a copy of MedicineDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? dosage = null,Object? instructions = null,Object? elderlyId = freezed,Object? elderlyFirstName = null,Object? elderlyLastName = null,Object? schedules = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,instructions: null == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String,elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,elderlyFirstName: null == elderlyFirstName ? _self.elderlyFirstName : elderlyFirstName // ignore: cast_nullable_to_non_nullable
as String,elderlyLastName: null == elderlyLastName ? _self.elderlyLastName : elderlyLastName // ignore: cast_nullable_to_non_nullable
as String,schedules: null == schedules ? _self.schedules : schedules // ignore: cast_nullable_to_non_nullable
as List<ScheduleDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [MedicineDto].
extension MedicineDtoPatterns on MedicineDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MedicineDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MedicineDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MedicineDto value)  $default,){
final _that = this;
switch (_that) {
case _MedicineDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MedicineDto value)?  $default,){
final _that = this;
switch (_that) {
case _MedicineDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String name, @JsonKey(fromJson: _text)  String dosage, @JsonKey(fromJson: _text)  String instructions, @JsonKey(fromJson: _intOrNull)  int? elderlyId, @JsonKey(fromJson: _text)  String elderlyFirstName, @JsonKey(fromJson: _text)  String elderlyLastName,  List<ScheduleDto> schedules)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MedicineDto() when $default != null:
return $default(_that.id,_that.name,_that.dosage,_that.instructions,_that.elderlyId,_that.elderlyFirstName,_that.elderlyLastName,_that.schedules);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String name, @JsonKey(fromJson: _text)  String dosage, @JsonKey(fromJson: _text)  String instructions, @JsonKey(fromJson: _intOrNull)  int? elderlyId, @JsonKey(fromJson: _text)  String elderlyFirstName, @JsonKey(fromJson: _text)  String elderlyLastName,  List<ScheduleDto> schedules)  $default,) {final _that = this;
switch (_that) {
case _MedicineDto():
return $default(_that.id,_that.name,_that.dosage,_that.instructions,_that.elderlyId,_that.elderlyFirstName,_that.elderlyLastName,_that.schedules);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _int)  int id, @JsonKey(fromJson: _text)  String name, @JsonKey(fromJson: _text)  String dosage, @JsonKey(fromJson: _text)  String instructions, @JsonKey(fromJson: _intOrNull)  int? elderlyId, @JsonKey(fromJson: _text)  String elderlyFirstName, @JsonKey(fromJson: _text)  String elderlyLastName,  List<ScheduleDto> schedules)?  $default,) {final _that = this;
switch (_that) {
case _MedicineDto() when $default != null:
return $default(_that.id,_that.name,_that.dosage,_that.instructions,_that.elderlyId,_that.elderlyFirstName,_that.elderlyLastName,_that.schedules);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _MedicineDto extends MedicineDto {
  const _MedicineDto({@JsonKey(fromJson: _int) required this.id, @JsonKey(fromJson: _text) this.name = '', @JsonKey(fromJson: _text) this.dosage = '', @JsonKey(fromJson: _text) this.instructions = '', @JsonKey(fromJson: _intOrNull) this.elderlyId, @JsonKey(fromJson: _text) this.elderlyFirstName = '', @JsonKey(fromJson: _text) this.elderlyLastName = '', final  List<ScheduleDto> schedules = const <ScheduleDto>[]}): _schedules = schedules,super._();
  factory _MedicineDto.fromJson(Map<String, dynamic> json) => _$MedicineDtoFromJson(json);

@override@JsonKey(fromJson: _int) final  int id;
@override@JsonKey(fromJson: _text) final  String name;
@override@JsonKey(fromJson: _text) final  String dosage;
@override@JsonKey(fromJson: _text) final  String instructions;
@override@JsonKey(fromJson: _intOrNull) final  int? elderlyId;
@override@JsonKey(fromJson: _text) final  String elderlyFirstName;
@override@JsonKey(fromJson: _text) final  String elderlyLastName;
 final  List<ScheduleDto> _schedules;
@override@JsonKey() List<ScheduleDto> get schedules {
  if (_schedules is EqualUnmodifiableListView) return _schedules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_schedules);
}


/// Create a copy of MedicineDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MedicineDtoCopyWith<_MedicineDto> get copyWith => __$MedicineDtoCopyWithImpl<_MedicineDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MedicineDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MedicineDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.dosage, dosage) || other.dosage == dosage)&&(identical(other.instructions, instructions) || other.instructions == instructions)&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.elderlyFirstName, elderlyFirstName) || other.elderlyFirstName == elderlyFirstName)&&(identical(other.elderlyLastName, elderlyLastName) || other.elderlyLastName == elderlyLastName)&&const DeepCollectionEquality().equals(other._schedules, _schedules));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,dosage,instructions,elderlyId,elderlyFirstName,elderlyLastName,const DeepCollectionEquality().hash(_schedules));

@override
String toString() {
  return 'MedicineDto(id: $id, name: $name, dosage: $dosage, instructions: $instructions, elderlyId: $elderlyId, elderlyFirstName: $elderlyFirstName, elderlyLastName: $elderlyLastName, schedules: $schedules)';
}


}

/// @nodoc
abstract mixin class _$MedicineDtoCopyWith<$Res> implements $MedicineDtoCopyWith<$Res> {
  factory _$MedicineDtoCopyWith(_MedicineDto value, $Res Function(_MedicineDto) _then) = __$MedicineDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _int) int id,@JsonKey(fromJson: _text) String name,@JsonKey(fromJson: _text) String dosage,@JsonKey(fromJson: _text) String instructions,@JsonKey(fromJson: _intOrNull) int? elderlyId,@JsonKey(fromJson: _text) String elderlyFirstName,@JsonKey(fromJson: _text) String elderlyLastName, List<ScheduleDto> schedules
});




}
/// @nodoc
class __$MedicineDtoCopyWithImpl<$Res>
    implements _$MedicineDtoCopyWith<$Res> {
  __$MedicineDtoCopyWithImpl(this._self, this._then);

  final _MedicineDto _self;
  final $Res Function(_MedicineDto) _then;

/// Create a copy of MedicineDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? dosage = null,Object? instructions = null,Object? elderlyId = freezed,Object? elderlyFirstName = null,Object? elderlyLastName = null,Object? schedules = null,}) {
  return _then(_MedicineDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,instructions: null == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String,elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,elderlyFirstName: null == elderlyFirstName ? _self.elderlyFirstName : elderlyFirstName // ignore: cast_nullable_to_non_nullable
as String,elderlyLastName: null == elderlyLastName ? _self.elderlyLastName : elderlyLastName // ignore: cast_nullable_to_non_nullable
as String,schedules: null == schedules ? _self._schedules : schedules // ignore: cast_nullable_to_non_nullable
as List<ScheduleDto>,
  ));
}


}


/// @nodoc
mixin _$TodayDoseDto {

@JsonKey(fromJson: _intOrNull) int? get id;@JsonKey(fromJson: _intOrNull) int? get medicineId;@JsonKey(fromJson: _intOrNull) int? get scheduleId;@JsonKey(fromJson: _text) String get medicineName;@JsonKey(fromJson: _text) String get dosage;@JsonKey(fromJson: _text) String get instructions;@JsonKey(fromJson: _text) String get timeOfDay;@JsonKey(fromJson: _text) String get status;
/// Create a copy of TodayDoseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodayDoseDtoCopyWith<TodayDoseDto> get copyWith => _$TodayDoseDtoCopyWithImpl<TodayDoseDto>(this as TodayDoseDto, _$identity);

  /// Serializes this TodayDoseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodayDoseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.medicineId, medicineId) || other.medicineId == medicineId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&(identical(other.medicineName, medicineName) || other.medicineName == medicineName)&&(identical(other.dosage, dosage) || other.dosage == dosage)&&(identical(other.instructions, instructions) || other.instructions == instructions)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,medicineId,scheduleId,medicineName,dosage,instructions,timeOfDay,status);

@override
String toString() {
  return 'TodayDoseDto(id: $id, medicineId: $medicineId, scheduleId: $scheduleId, medicineName: $medicineName, dosage: $dosage, instructions: $instructions, timeOfDay: $timeOfDay, status: $status)';
}


}

/// @nodoc
abstract mixin class $TodayDoseDtoCopyWith<$Res>  {
  factory $TodayDoseDtoCopyWith(TodayDoseDto value, $Res Function(TodayDoseDto) _then) = _$TodayDoseDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _intOrNull) int? id,@JsonKey(fromJson: _intOrNull) int? medicineId,@JsonKey(fromJson: _intOrNull) int? scheduleId,@JsonKey(fromJson: _text) String medicineName,@JsonKey(fromJson: _text) String dosage,@JsonKey(fromJson: _text) String instructions,@JsonKey(fromJson: _text) String timeOfDay,@JsonKey(fromJson: _text) String status
});




}
/// @nodoc
class _$TodayDoseDtoCopyWithImpl<$Res>
    implements $TodayDoseDtoCopyWith<$Res> {
  _$TodayDoseDtoCopyWithImpl(this._self, this._then);

  final TodayDoseDto _self;
  final $Res Function(TodayDoseDto) _then;

/// Create a copy of TodayDoseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? medicineId = freezed,Object? scheduleId = freezed,Object? medicineName = null,Object? dosage = null,Object? instructions = null,Object? timeOfDay = null,Object? status = null,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,medicineId: freezed == medicineId ? _self.medicineId : medicineId // ignore: cast_nullable_to_non_nullable
as int?,scheduleId: freezed == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int?,medicineName: null == medicineName ? _self.medicineName : medicineName // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,instructions: null == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String,timeOfDay: null == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TodayDoseDto].
extension TodayDoseDtoPatterns on TodayDoseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TodayDoseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TodayDoseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TodayDoseDto value)  $default,){
final _that = this;
switch (_that) {
case _TodayDoseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TodayDoseDto value)?  $default,){
final _that = this;
switch (_that) {
case _TodayDoseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _intOrNull)  int? id, @JsonKey(fromJson: _intOrNull)  int? medicineId, @JsonKey(fromJson: _intOrNull)  int? scheduleId, @JsonKey(fromJson: _text)  String medicineName, @JsonKey(fromJson: _text)  String dosage, @JsonKey(fromJson: _text)  String instructions, @JsonKey(fromJson: _text)  String timeOfDay, @JsonKey(fromJson: _text)  String status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TodayDoseDto() when $default != null:
return $default(_that.id,_that.medicineId,_that.scheduleId,_that.medicineName,_that.dosage,_that.instructions,_that.timeOfDay,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _intOrNull)  int? id, @JsonKey(fromJson: _intOrNull)  int? medicineId, @JsonKey(fromJson: _intOrNull)  int? scheduleId, @JsonKey(fromJson: _text)  String medicineName, @JsonKey(fromJson: _text)  String dosage, @JsonKey(fromJson: _text)  String instructions, @JsonKey(fromJson: _text)  String timeOfDay, @JsonKey(fromJson: _text)  String status)  $default,) {final _that = this;
switch (_that) {
case _TodayDoseDto():
return $default(_that.id,_that.medicineId,_that.scheduleId,_that.medicineName,_that.dosage,_that.instructions,_that.timeOfDay,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _intOrNull)  int? id, @JsonKey(fromJson: _intOrNull)  int? medicineId, @JsonKey(fromJson: _intOrNull)  int? scheduleId, @JsonKey(fromJson: _text)  String medicineName, @JsonKey(fromJson: _text)  String dosage, @JsonKey(fromJson: _text)  String instructions, @JsonKey(fromJson: _text)  String timeOfDay, @JsonKey(fromJson: _text)  String status)?  $default,) {final _that = this;
switch (_that) {
case _TodayDoseDto() when $default != null:
return $default(_that.id,_that.medicineId,_that.scheduleId,_that.medicineName,_that.dosage,_that.instructions,_that.timeOfDay,_that.status);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _TodayDoseDto extends TodayDoseDto {
  const _TodayDoseDto({@JsonKey(fromJson: _intOrNull) this.id, @JsonKey(fromJson: _intOrNull) this.medicineId, @JsonKey(fromJson: _intOrNull) this.scheduleId, @JsonKey(fromJson: _text) this.medicineName = '', @JsonKey(fromJson: _text) this.dosage = '', @JsonKey(fromJson: _text) this.instructions = '', @JsonKey(fromJson: _text) this.timeOfDay = '', @JsonKey(fromJson: _text) this.status = ''}): super._();
  factory _TodayDoseDto.fromJson(Map<String, dynamic> json) => _$TodayDoseDtoFromJson(json);

@override@JsonKey(fromJson: _intOrNull) final  int? id;
@override@JsonKey(fromJson: _intOrNull) final  int? medicineId;
@override@JsonKey(fromJson: _intOrNull) final  int? scheduleId;
@override@JsonKey(fromJson: _text) final  String medicineName;
@override@JsonKey(fromJson: _text) final  String dosage;
@override@JsonKey(fromJson: _text) final  String instructions;
@override@JsonKey(fromJson: _text) final  String timeOfDay;
@override@JsonKey(fromJson: _text) final  String status;

/// Create a copy of TodayDoseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TodayDoseDtoCopyWith<_TodayDoseDto> get copyWith => __$TodayDoseDtoCopyWithImpl<_TodayDoseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TodayDoseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TodayDoseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.medicineId, medicineId) || other.medicineId == medicineId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&(identical(other.medicineName, medicineName) || other.medicineName == medicineName)&&(identical(other.dosage, dosage) || other.dosage == dosage)&&(identical(other.instructions, instructions) || other.instructions == instructions)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,medicineId,scheduleId,medicineName,dosage,instructions,timeOfDay,status);

@override
String toString() {
  return 'TodayDoseDto(id: $id, medicineId: $medicineId, scheduleId: $scheduleId, medicineName: $medicineName, dosage: $dosage, instructions: $instructions, timeOfDay: $timeOfDay, status: $status)';
}


}

/// @nodoc
abstract mixin class _$TodayDoseDtoCopyWith<$Res> implements $TodayDoseDtoCopyWith<$Res> {
  factory _$TodayDoseDtoCopyWith(_TodayDoseDto value, $Res Function(_TodayDoseDto) _then) = __$TodayDoseDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _intOrNull) int? id,@JsonKey(fromJson: _intOrNull) int? medicineId,@JsonKey(fromJson: _intOrNull) int? scheduleId,@JsonKey(fromJson: _text) String medicineName,@JsonKey(fromJson: _text) String dosage,@JsonKey(fromJson: _text) String instructions,@JsonKey(fromJson: _text) String timeOfDay,@JsonKey(fromJson: _text) String status
});




}
/// @nodoc
class __$TodayDoseDtoCopyWithImpl<$Res>
    implements _$TodayDoseDtoCopyWith<$Res> {
  __$TodayDoseDtoCopyWithImpl(this._self, this._then);

  final _TodayDoseDto _self;
  final $Res Function(_TodayDoseDto) _then;

/// Create a copy of TodayDoseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? medicineId = freezed,Object? scheduleId = freezed,Object? medicineName = null,Object? dosage = null,Object? instructions = null,Object? timeOfDay = null,Object? status = null,}) {
  return _then(_TodayDoseDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,medicineId: freezed == medicineId ? _self.medicineId : medicineId // ignore: cast_nullable_to_non_nullable
as int?,scheduleId: freezed == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as int?,medicineName: null == medicineName ? _self.medicineName : medicineName // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,instructions: null == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String,timeOfDay: null == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
