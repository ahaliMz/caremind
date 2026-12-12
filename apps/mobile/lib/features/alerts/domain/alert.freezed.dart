// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alert.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CareAlert {

 int get id; AlertKind get kind; bool get active; DateTime? get createdAt; String get patientName; String? get patientPhone;/// The confusion topic, or the missed medicine's name.
 String get topic; int? get questionCount; String get dosage;
/// Create a copy of CareAlert
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CareAlertCopyWith<CareAlert> get copyWith => _$CareAlertCopyWithImpl<CareAlert>(this as CareAlert, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CareAlert&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.active, active) || other.active == active)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.patientPhone, patientPhone) || other.patientPhone == patientPhone)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.questionCount, questionCount) || other.questionCount == questionCount)&&(identical(other.dosage, dosage) || other.dosage == dosage));
}


@override
int get hashCode => Object.hash(runtimeType,id,kind,active,createdAt,patientName,patientPhone,topic,questionCount,dosage);

@override
String toString() {
  return 'CareAlert(id: $id, kind: $kind, active: $active, createdAt: $createdAt, patientName: $patientName, patientPhone: $patientPhone, topic: $topic, questionCount: $questionCount, dosage: $dosage)';
}


}

/// @nodoc
abstract mixin class $CareAlertCopyWith<$Res>  {
  factory $CareAlertCopyWith(CareAlert value, $Res Function(CareAlert) _then) = _$CareAlertCopyWithImpl;
@useResult
$Res call({
 int id, AlertKind kind, bool active, DateTime? createdAt, String patientName, String? patientPhone, String topic, int? questionCount, String dosage
});




}
/// @nodoc
class _$CareAlertCopyWithImpl<$Res>
    implements $CareAlertCopyWith<$Res> {
  _$CareAlertCopyWithImpl(this._self, this._then);

  final CareAlert _self;
  final $Res Function(CareAlert) _then;

/// Create a copy of CareAlert
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? active = null,Object? createdAt = freezed,Object? patientName = null,Object? patientPhone = freezed,Object? topic = null,Object? questionCount = freezed,Object? dosage = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AlertKind,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,patientName: null == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String,patientPhone: freezed == patientPhone ? _self.patientPhone : patientPhone // ignore: cast_nullable_to_non_nullable
as String?,topic: null == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String,questionCount: freezed == questionCount ? _self.questionCount : questionCount // ignore: cast_nullable_to_non_nullable
as int?,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CareAlert].
extension CareAlertPatterns on CareAlert {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CareAlert value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CareAlert() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CareAlert value)  $default,){
final _that = this;
switch (_that) {
case _CareAlert():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CareAlert value)?  $default,){
final _that = this;
switch (_that) {
case _CareAlert() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  AlertKind kind,  bool active,  DateTime? createdAt,  String patientName,  String? patientPhone,  String topic,  int? questionCount,  String dosage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CareAlert() when $default != null:
return $default(_that.id,_that.kind,_that.active,_that.createdAt,_that.patientName,_that.patientPhone,_that.topic,_that.questionCount,_that.dosage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  AlertKind kind,  bool active,  DateTime? createdAt,  String patientName,  String? patientPhone,  String topic,  int? questionCount,  String dosage)  $default,) {final _that = this;
switch (_that) {
case _CareAlert():
return $default(_that.id,_that.kind,_that.active,_that.createdAt,_that.patientName,_that.patientPhone,_that.topic,_that.questionCount,_that.dosage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  AlertKind kind,  bool active,  DateTime? createdAt,  String patientName,  String? patientPhone,  String topic,  int? questionCount,  String dosage)?  $default,) {final _that = this;
switch (_that) {
case _CareAlert() when $default != null:
return $default(_that.id,_that.kind,_that.active,_that.createdAt,_that.patientName,_that.patientPhone,_that.topic,_that.questionCount,_that.dosage);case _:
  return null;

}
}

}

/// @nodoc


class _CareAlert implements CareAlert {
  const _CareAlert({required this.id, required this.kind, required this.active, this.createdAt, this.patientName = '', this.patientPhone, this.topic = '', this.questionCount, this.dosage = ''});
  

@override final  int id;
@override final  AlertKind kind;
@override final  bool active;
@override final  DateTime? createdAt;
@override@JsonKey() final  String patientName;
@override final  String? patientPhone;
/// The confusion topic, or the missed medicine's name.
@override@JsonKey() final  String topic;
@override final  int? questionCount;
@override@JsonKey() final  String dosage;

/// Create a copy of CareAlert
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CareAlertCopyWith<_CareAlert> get copyWith => __$CareAlertCopyWithImpl<_CareAlert>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CareAlert&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.active, active) || other.active == active)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.patientPhone, patientPhone) || other.patientPhone == patientPhone)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.questionCount, questionCount) || other.questionCount == questionCount)&&(identical(other.dosage, dosage) || other.dosage == dosage));
}


@override
int get hashCode => Object.hash(runtimeType,id,kind,active,createdAt,patientName,patientPhone,topic,questionCount,dosage);

@override
String toString() {
  return 'CareAlert(id: $id, kind: $kind, active: $active, createdAt: $createdAt, patientName: $patientName, patientPhone: $patientPhone, topic: $topic, questionCount: $questionCount, dosage: $dosage)';
}


}

/// @nodoc
abstract mixin class _$CareAlertCopyWith<$Res> implements $CareAlertCopyWith<$Res> {
  factory _$CareAlertCopyWith(_CareAlert value, $Res Function(_CareAlert) _then) = __$CareAlertCopyWithImpl;
@override @useResult
$Res call({
 int id, AlertKind kind, bool active, DateTime? createdAt, String patientName, String? patientPhone, String topic, int? questionCount, String dosage
});




}
/// @nodoc
class __$CareAlertCopyWithImpl<$Res>
    implements _$CareAlertCopyWith<$Res> {
  __$CareAlertCopyWithImpl(this._self, this._then);

  final _CareAlert _self;
  final $Res Function(_CareAlert) _then;

/// Create a copy of CareAlert
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? active = null,Object? createdAt = freezed,Object? patientName = null,Object? patientPhone = freezed,Object? topic = null,Object? questionCount = freezed,Object? dosage = null,}) {
  return _then(_CareAlert(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AlertKind,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,patientName: null == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String,patientPhone: freezed == patientPhone ? _self.patientPhone : patientPhone // ignore: cast_nullable_to_non_nullable
as String?,topic: null == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String,questionCount: freezed == questionCount ? _self.questionCount : questionCount // ignore: cast_nullable_to_non_nullable
as int?,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
