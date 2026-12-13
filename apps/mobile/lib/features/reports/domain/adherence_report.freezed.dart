// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'adherence_report.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportDose {

 int get id; String get medicine; String get dosage; DateTime? get scheduledFor; DoseStatus get status;
/// Create a copy of ReportDose
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportDoseCopyWith<ReportDose> get copyWith => _$ReportDoseCopyWithImpl<ReportDose>(this as ReportDose, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportDose&&(identical(other.id, id) || other.id == id)&&(identical(other.medicine, medicine) || other.medicine == medicine)&&(identical(other.dosage, dosage) || other.dosage == dosage)&&(identical(other.scheduledFor, scheduledFor) || other.scheduledFor == scheduledFor)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,id,medicine,dosage,scheduledFor,status);

@override
String toString() {
  return 'ReportDose(id: $id, medicine: $medicine, dosage: $dosage, scheduledFor: $scheduledFor, status: $status)';
}


}

/// @nodoc
abstract mixin class $ReportDoseCopyWith<$Res>  {
  factory $ReportDoseCopyWith(ReportDose value, $Res Function(ReportDose) _then) = _$ReportDoseCopyWithImpl;
@useResult
$Res call({
 int id, String medicine, String dosage, DateTime? scheduledFor, DoseStatus status
});




}
/// @nodoc
class _$ReportDoseCopyWithImpl<$Res>
    implements $ReportDoseCopyWith<$Res> {
  _$ReportDoseCopyWithImpl(this._self, this._then);

  final ReportDose _self;
  final $Res Function(ReportDose) _then;

/// Create a copy of ReportDose
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? medicine = null,Object? dosage = null,Object? scheduledFor = freezed,Object? status = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,medicine: null == medicine ? _self.medicine : medicine // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,scheduledFor: freezed == scheduledFor ? _self.scheduledFor : scheduledFor // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DoseStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportDose].
extension ReportDosePatterns on ReportDose {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportDose value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportDose() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportDose value)  $default,){
final _that = this;
switch (_that) {
case _ReportDose():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportDose value)?  $default,){
final _that = this;
switch (_that) {
case _ReportDose() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String medicine,  String dosage,  DateTime? scheduledFor,  DoseStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportDose() when $default != null:
return $default(_that.id,_that.medicine,_that.dosage,_that.scheduledFor,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String medicine,  String dosage,  DateTime? scheduledFor,  DoseStatus status)  $default,) {final _that = this;
switch (_that) {
case _ReportDose():
return $default(_that.id,_that.medicine,_that.dosage,_that.scheduledFor,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String medicine,  String dosage,  DateTime? scheduledFor,  DoseStatus status)?  $default,) {final _that = this;
switch (_that) {
case _ReportDose() when $default != null:
return $default(_that.id,_that.medicine,_that.dosage,_that.scheduledFor,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _ReportDose implements ReportDose {
  const _ReportDose({required this.id, required this.medicine, this.dosage = '', this.scheduledFor, required this.status});
  

@override final  int id;
@override final  String medicine;
@override@JsonKey() final  String dosage;
@override final  DateTime? scheduledFor;
@override final  DoseStatus status;

/// Create a copy of ReportDose
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportDoseCopyWith<_ReportDose> get copyWith => __$ReportDoseCopyWithImpl<_ReportDose>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportDose&&(identical(other.id, id) || other.id == id)&&(identical(other.medicine, medicine) || other.medicine == medicine)&&(identical(other.dosage, dosage) || other.dosage == dosage)&&(identical(other.scheduledFor, scheduledFor) || other.scheduledFor == scheduledFor)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,id,medicine,dosage,scheduledFor,status);

@override
String toString() {
  return 'ReportDose(id: $id, medicine: $medicine, dosage: $dosage, scheduledFor: $scheduledFor, status: $status)';
}


}

/// @nodoc
abstract mixin class _$ReportDoseCopyWith<$Res> implements $ReportDoseCopyWith<$Res> {
  factory _$ReportDoseCopyWith(_ReportDose value, $Res Function(_ReportDose) _then) = __$ReportDoseCopyWithImpl;
@override @useResult
$Res call({
 int id, String medicine, String dosage, DateTime? scheduledFor, DoseStatus status
});




}
/// @nodoc
class __$ReportDoseCopyWithImpl<$Res>
    implements _$ReportDoseCopyWith<$Res> {
  __$ReportDoseCopyWithImpl(this._self, this._then);

  final _ReportDose _self;
  final $Res Function(_ReportDose) _then;

/// Create a copy of ReportDose
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? medicine = null,Object? dosage = null,Object? scheduledFor = freezed,Object? status = null,}) {
  return _then(_ReportDose(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,medicine: null == medicine ? _self.medicine : medicine // ignore: cast_nullable_to_non_nullable
as String,dosage: null == dosage ? _self.dosage : dosage // ignore: cast_nullable_to_non_nullable
as String,scheduledFor: freezed == scheduledFor ? _self.scheduledFor : scheduledFor // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DoseStatus,
  ));
}


}

/// @nodoc
mixin _$ReportDay {

 DateTime get date; int get total; int get taken; int get late; int get missed;
/// Create a copy of ReportDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportDayCopyWith<ReportDay> get copyWith => _$ReportDayCopyWithImpl<ReportDay>(this as ReportDay, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportDay&&(identical(other.date, date) || other.date == date)&&(identical(other.total, total) || other.total == total)&&(identical(other.taken, taken) || other.taken == taken)&&(identical(other.late, late) || other.late == late)&&(identical(other.missed, missed) || other.missed == missed));
}


@override
int get hashCode => Object.hash(runtimeType,date,total,taken,late,missed);

@override
String toString() {
  return 'ReportDay(date: $date, total: $total, taken: $taken, late: $late, missed: $missed)';
}


}

/// @nodoc
abstract mixin class $ReportDayCopyWith<$Res>  {
  factory $ReportDayCopyWith(ReportDay value, $Res Function(ReportDay) _then) = _$ReportDayCopyWithImpl;
@useResult
$Res call({
 DateTime date, int total, int taken, int late, int missed
});




}
/// @nodoc
class _$ReportDayCopyWithImpl<$Res>
    implements $ReportDayCopyWith<$Res> {
  _$ReportDayCopyWithImpl(this._self, this._then);

  final ReportDay _self;
  final $Res Function(ReportDay) _then;

/// Create a copy of ReportDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? total = null,Object? taken = null,Object? late = null,Object? missed = null,}) {
  return _then(_self.copyWith(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,taken: null == taken ? _self.taken : taken // ignore: cast_nullable_to_non_nullable
as int,late: null == late ? _self.late : late // ignore: cast_nullable_to_non_nullable
as int,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportDay].
extension ReportDayPatterns on ReportDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportDay value)  $default,){
final _that = this;
switch (_that) {
case _ReportDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportDay value)?  $default,){
final _that = this;
switch (_that) {
case _ReportDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  int total,  int taken,  int late,  int missed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportDay() when $default != null:
return $default(_that.date,_that.total,_that.taken,_that.late,_that.missed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  int total,  int taken,  int late,  int missed)  $default,) {final _that = this;
switch (_that) {
case _ReportDay():
return $default(_that.date,_that.total,_that.taken,_that.late,_that.missed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  int total,  int taken,  int late,  int missed)?  $default,) {final _that = this;
switch (_that) {
case _ReportDay() when $default != null:
return $default(_that.date,_that.total,_that.taken,_that.late,_that.missed);case _:
  return null;

}
}

}

/// @nodoc


class _ReportDay implements ReportDay {
  const _ReportDay({required this.date, this.total = 0, this.taken = 0, this.late = 0, this.missed = 0});
  

@override final  DateTime date;
@override@JsonKey() final  int total;
@override@JsonKey() final  int taken;
@override@JsonKey() final  int late;
@override@JsonKey() final  int missed;

/// Create a copy of ReportDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportDayCopyWith<_ReportDay> get copyWith => __$ReportDayCopyWithImpl<_ReportDay>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportDay&&(identical(other.date, date) || other.date == date)&&(identical(other.total, total) || other.total == total)&&(identical(other.taken, taken) || other.taken == taken)&&(identical(other.late, late) || other.late == late)&&(identical(other.missed, missed) || other.missed == missed));
}


@override
int get hashCode => Object.hash(runtimeType,date,total,taken,late,missed);

@override
String toString() {
  return 'ReportDay(date: $date, total: $total, taken: $taken, late: $late, missed: $missed)';
}


}

/// @nodoc
abstract mixin class _$ReportDayCopyWith<$Res> implements $ReportDayCopyWith<$Res> {
  factory _$ReportDayCopyWith(_ReportDay value, $Res Function(_ReportDay) _then) = __$ReportDayCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, int total, int taken, int late, int missed
});




}
/// @nodoc
class __$ReportDayCopyWithImpl<$Res>
    implements _$ReportDayCopyWith<$Res> {
  __$ReportDayCopyWithImpl(this._self, this._then);

  final _ReportDay _self;
  final $Res Function(_ReportDay) _then;

/// Create a copy of ReportDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? total = null,Object? taken = null,Object? late = null,Object? missed = null,}) {
  return _then(_ReportDay(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,taken: null == taken ? _self.taken : taken // ignore: cast_nullable_to_non_nullable
as int,late: null == late ? _self.late : late // ignore: cast_nullable_to_non_nullable
as int,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$AdherenceReport {

 String get patientName; String get careLevel; String get spaceName; int get totalDoses; int get takenDoses; int get lateDoses; int get missedDoses; int get adherenceRate; int get confusionCount; int get sosCount; List<ReportDose> get doses; List<ReportDay> get days; String get recommendationBn; String get recommendationEn;
/// Create a copy of AdherenceReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdherenceReportCopyWith<AdherenceReport> get copyWith => _$AdherenceReportCopyWithImpl<AdherenceReport>(this as AdherenceReport, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdherenceReport&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.careLevel, careLevel) || other.careLevel == careLevel)&&(identical(other.spaceName, spaceName) || other.spaceName == spaceName)&&(identical(other.totalDoses, totalDoses) || other.totalDoses == totalDoses)&&(identical(other.takenDoses, takenDoses) || other.takenDoses == takenDoses)&&(identical(other.lateDoses, lateDoses) || other.lateDoses == lateDoses)&&(identical(other.missedDoses, missedDoses) || other.missedDoses == missedDoses)&&(identical(other.adherenceRate, adherenceRate) || other.adherenceRate == adherenceRate)&&(identical(other.confusionCount, confusionCount) || other.confusionCount == confusionCount)&&(identical(other.sosCount, sosCount) || other.sosCount == sosCount)&&const DeepCollectionEquality().equals(other.doses, doses)&&const DeepCollectionEquality().equals(other.days, days)&&(identical(other.recommendationBn, recommendationBn) || other.recommendationBn == recommendationBn)&&(identical(other.recommendationEn, recommendationEn) || other.recommendationEn == recommendationEn));
}


@override
int get hashCode => Object.hash(runtimeType,patientName,careLevel,spaceName,totalDoses,takenDoses,lateDoses,missedDoses,adherenceRate,confusionCount,sosCount,const DeepCollectionEquality().hash(doses),const DeepCollectionEquality().hash(days),recommendationBn,recommendationEn);

@override
String toString() {
  return 'AdherenceReport(patientName: $patientName, careLevel: $careLevel, spaceName: $spaceName, totalDoses: $totalDoses, takenDoses: $takenDoses, lateDoses: $lateDoses, missedDoses: $missedDoses, adherenceRate: $adherenceRate, confusionCount: $confusionCount, sosCount: $sosCount, doses: $doses, days: $days, recommendationBn: $recommendationBn, recommendationEn: $recommendationEn)';
}


}

/// @nodoc
abstract mixin class $AdherenceReportCopyWith<$Res>  {
  factory $AdherenceReportCopyWith(AdherenceReport value, $Res Function(AdherenceReport) _then) = _$AdherenceReportCopyWithImpl;
@useResult
$Res call({
 String patientName, String careLevel, String spaceName, int totalDoses, int takenDoses, int lateDoses, int missedDoses, int adherenceRate, int confusionCount, int sosCount, List<ReportDose> doses, List<ReportDay> days, String recommendationBn, String recommendationEn
});




}
/// @nodoc
class _$AdherenceReportCopyWithImpl<$Res>
    implements $AdherenceReportCopyWith<$Res> {
  _$AdherenceReportCopyWithImpl(this._self, this._then);

  final AdherenceReport _self;
  final $Res Function(AdherenceReport) _then;

/// Create a copy of AdherenceReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? patientName = null,Object? careLevel = null,Object? spaceName = null,Object? totalDoses = null,Object? takenDoses = null,Object? lateDoses = null,Object? missedDoses = null,Object? adherenceRate = null,Object? confusionCount = null,Object? sosCount = null,Object? doses = null,Object? days = null,Object? recommendationBn = null,Object? recommendationEn = null,}) {
  return _then(_self.copyWith(
patientName: null == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String,careLevel: null == careLevel ? _self.careLevel : careLevel // ignore: cast_nullable_to_non_nullable
as String,spaceName: null == spaceName ? _self.spaceName : spaceName // ignore: cast_nullable_to_non_nullable
as String,totalDoses: null == totalDoses ? _self.totalDoses : totalDoses // ignore: cast_nullable_to_non_nullable
as int,takenDoses: null == takenDoses ? _self.takenDoses : takenDoses // ignore: cast_nullable_to_non_nullable
as int,lateDoses: null == lateDoses ? _self.lateDoses : lateDoses // ignore: cast_nullable_to_non_nullable
as int,missedDoses: null == missedDoses ? _self.missedDoses : missedDoses // ignore: cast_nullable_to_non_nullable
as int,adherenceRate: null == adherenceRate ? _self.adherenceRate : adherenceRate // ignore: cast_nullable_to_non_nullable
as int,confusionCount: null == confusionCount ? _self.confusionCount : confusionCount // ignore: cast_nullable_to_non_nullable
as int,sosCount: null == sosCount ? _self.sosCount : sosCount // ignore: cast_nullable_to_non_nullable
as int,doses: null == doses ? _self.doses : doses // ignore: cast_nullable_to_non_nullable
as List<ReportDose>,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<ReportDay>,recommendationBn: null == recommendationBn ? _self.recommendationBn : recommendationBn // ignore: cast_nullable_to_non_nullable
as String,recommendationEn: null == recommendationEn ? _self.recommendationEn : recommendationEn // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AdherenceReport].
extension AdherenceReportPatterns on AdherenceReport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdherenceReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdherenceReport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdherenceReport value)  $default,){
final _that = this;
switch (_that) {
case _AdherenceReport():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdherenceReport value)?  $default,){
final _that = this;
switch (_that) {
case _AdherenceReport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String patientName,  String careLevel,  String spaceName,  int totalDoses,  int takenDoses,  int lateDoses,  int missedDoses,  int adherenceRate,  int confusionCount,  int sosCount,  List<ReportDose> doses,  List<ReportDay> days,  String recommendationBn,  String recommendationEn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdherenceReport() when $default != null:
return $default(_that.patientName,_that.careLevel,_that.spaceName,_that.totalDoses,_that.takenDoses,_that.lateDoses,_that.missedDoses,_that.adherenceRate,_that.confusionCount,_that.sosCount,_that.doses,_that.days,_that.recommendationBn,_that.recommendationEn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String patientName,  String careLevel,  String spaceName,  int totalDoses,  int takenDoses,  int lateDoses,  int missedDoses,  int adherenceRate,  int confusionCount,  int sosCount,  List<ReportDose> doses,  List<ReportDay> days,  String recommendationBn,  String recommendationEn)  $default,) {final _that = this;
switch (_that) {
case _AdherenceReport():
return $default(_that.patientName,_that.careLevel,_that.spaceName,_that.totalDoses,_that.takenDoses,_that.lateDoses,_that.missedDoses,_that.adherenceRate,_that.confusionCount,_that.sosCount,_that.doses,_that.days,_that.recommendationBn,_that.recommendationEn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String patientName,  String careLevel,  String spaceName,  int totalDoses,  int takenDoses,  int lateDoses,  int missedDoses,  int adherenceRate,  int confusionCount,  int sosCount,  List<ReportDose> doses,  List<ReportDay> days,  String recommendationBn,  String recommendationEn)?  $default,) {final _that = this;
switch (_that) {
case _AdherenceReport() when $default != null:
return $default(_that.patientName,_that.careLevel,_that.spaceName,_that.totalDoses,_that.takenDoses,_that.lateDoses,_that.missedDoses,_that.adherenceRate,_that.confusionCount,_that.sosCount,_that.doses,_that.days,_that.recommendationBn,_that.recommendationEn);case _:
  return null;

}
}

}

/// @nodoc


class _AdherenceReport implements AdherenceReport {
  const _AdherenceReport({this.patientName = '', this.careLevel = '', this.spaceName = '', this.totalDoses = 0, this.takenDoses = 0, this.lateDoses = 0, this.missedDoses = 0, this.adherenceRate = 100, this.confusionCount = 0, this.sosCount = 0, final  List<ReportDose> doses = const <ReportDose>[], final  List<ReportDay> days = const <ReportDay>[], this.recommendationBn = '', this.recommendationEn = ''}): _doses = doses,_days = days;
  

@override@JsonKey() final  String patientName;
@override@JsonKey() final  String careLevel;
@override@JsonKey() final  String spaceName;
@override@JsonKey() final  int totalDoses;
@override@JsonKey() final  int takenDoses;
@override@JsonKey() final  int lateDoses;
@override@JsonKey() final  int missedDoses;
@override@JsonKey() final  int adherenceRate;
@override@JsonKey() final  int confusionCount;
@override@JsonKey() final  int sosCount;
 final  List<ReportDose> _doses;
@override@JsonKey() List<ReportDose> get doses {
  if (_doses is EqualUnmodifiableListView) return _doses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_doses);
}

 final  List<ReportDay> _days;
@override@JsonKey() List<ReportDay> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

@override@JsonKey() final  String recommendationBn;
@override@JsonKey() final  String recommendationEn;

/// Create a copy of AdherenceReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdherenceReportCopyWith<_AdherenceReport> get copyWith => __$AdherenceReportCopyWithImpl<_AdherenceReport>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdherenceReport&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.careLevel, careLevel) || other.careLevel == careLevel)&&(identical(other.spaceName, spaceName) || other.spaceName == spaceName)&&(identical(other.totalDoses, totalDoses) || other.totalDoses == totalDoses)&&(identical(other.takenDoses, takenDoses) || other.takenDoses == takenDoses)&&(identical(other.lateDoses, lateDoses) || other.lateDoses == lateDoses)&&(identical(other.missedDoses, missedDoses) || other.missedDoses == missedDoses)&&(identical(other.adherenceRate, adherenceRate) || other.adherenceRate == adherenceRate)&&(identical(other.confusionCount, confusionCount) || other.confusionCount == confusionCount)&&(identical(other.sosCount, sosCount) || other.sosCount == sosCount)&&const DeepCollectionEquality().equals(other._doses, _doses)&&const DeepCollectionEquality().equals(other._days, _days)&&(identical(other.recommendationBn, recommendationBn) || other.recommendationBn == recommendationBn)&&(identical(other.recommendationEn, recommendationEn) || other.recommendationEn == recommendationEn));
}


@override
int get hashCode => Object.hash(runtimeType,patientName,careLevel,spaceName,totalDoses,takenDoses,lateDoses,missedDoses,adherenceRate,confusionCount,sosCount,const DeepCollectionEquality().hash(_doses),const DeepCollectionEquality().hash(_days),recommendationBn,recommendationEn);

@override
String toString() {
  return 'AdherenceReport(patientName: $patientName, careLevel: $careLevel, spaceName: $spaceName, totalDoses: $totalDoses, takenDoses: $takenDoses, lateDoses: $lateDoses, missedDoses: $missedDoses, adherenceRate: $adherenceRate, confusionCount: $confusionCount, sosCount: $sosCount, doses: $doses, days: $days, recommendationBn: $recommendationBn, recommendationEn: $recommendationEn)';
}


}

/// @nodoc
abstract mixin class _$AdherenceReportCopyWith<$Res> implements $AdherenceReportCopyWith<$Res> {
  factory _$AdherenceReportCopyWith(_AdherenceReport value, $Res Function(_AdherenceReport) _then) = __$AdherenceReportCopyWithImpl;
@override @useResult
$Res call({
 String patientName, String careLevel, String spaceName, int totalDoses, int takenDoses, int lateDoses, int missedDoses, int adherenceRate, int confusionCount, int sosCount, List<ReportDose> doses, List<ReportDay> days, String recommendationBn, String recommendationEn
});




}
/// @nodoc
class __$AdherenceReportCopyWithImpl<$Res>
    implements _$AdherenceReportCopyWith<$Res> {
  __$AdherenceReportCopyWithImpl(this._self, this._then);

  final _AdherenceReport _self;
  final $Res Function(_AdherenceReport) _then;

/// Create a copy of AdherenceReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? patientName = null,Object? careLevel = null,Object? spaceName = null,Object? totalDoses = null,Object? takenDoses = null,Object? lateDoses = null,Object? missedDoses = null,Object? adherenceRate = null,Object? confusionCount = null,Object? sosCount = null,Object? doses = null,Object? days = null,Object? recommendationBn = null,Object? recommendationEn = null,}) {
  return _then(_AdherenceReport(
patientName: null == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String,careLevel: null == careLevel ? _self.careLevel : careLevel // ignore: cast_nullable_to_non_nullable
as String,spaceName: null == spaceName ? _self.spaceName : spaceName // ignore: cast_nullable_to_non_nullable
as String,totalDoses: null == totalDoses ? _self.totalDoses : totalDoses // ignore: cast_nullable_to_non_nullable
as int,takenDoses: null == takenDoses ? _self.takenDoses : takenDoses // ignore: cast_nullable_to_non_nullable
as int,lateDoses: null == lateDoses ? _self.lateDoses : lateDoses // ignore: cast_nullable_to_non_nullable
as int,missedDoses: null == missedDoses ? _self.missedDoses : missedDoses // ignore: cast_nullable_to_non_nullable
as int,adherenceRate: null == adherenceRate ? _self.adherenceRate : adherenceRate // ignore: cast_nullable_to_non_nullable
as int,confusionCount: null == confusionCount ? _self.confusionCount : confusionCount // ignore: cast_nullable_to_non_nullable
as int,sosCount: null == sosCount ? _self.sosCount : sosCount // ignore: cast_nullable_to_non_nullable
as int,doses: null == doses ? _self._doses : doses // ignore: cast_nullable_to_non_nullable
as List<ReportDose>,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<ReportDay>,recommendationBn: null == recommendationBn ? _self.recommendationBn : recommendationBn // ignore: cast_nullable_to_non_nullable
as String,recommendationEn: null == recommendationEn ? _self.recommendationEn : recommendationEn // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
