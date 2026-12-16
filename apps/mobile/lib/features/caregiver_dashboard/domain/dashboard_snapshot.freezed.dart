// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DashboardSnapshot {

 int get dosesTaken; int get dosesPending; int get totalMemories; List<String> get latestMemories; String? get dailySummary;/// The same summary in English (null from an older server).
 String? get dailySummaryEn; List<ReminderLine> get reminders;/// The AI engine is down and the server answers in fallback mode.
 bool get aiOffline;
/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardSnapshotCopyWith<DashboardSnapshot> get copyWith => _$DashboardSnapshotCopyWithImpl<DashboardSnapshot>(this as DashboardSnapshot, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardSnapshot&&(identical(other.dosesTaken, dosesTaken) || other.dosesTaken == dosesTaken)&&(identical(other.dosesPending, dosesPending) || other.dosesPending == dosesPending)&&(identical(other.totalMemories, totalMemories) || other.totalMemories == totalMemories)&&const DeepCollectionEquality().equals(other.latestMemories, latestMemories)&&(identical(other.dailySummary, dailySummary) || other.dailySummary == dailySummary)&&(identical(other.dailySummaryEn, dailySummaryEn) || other.dailySummaryEn == dailySummaryEn)&&const DeepCollectionEquality().equals(other.reminders, reminders)&&(identical(other.aiOffline, aiOffline) || other.aiOffline == aiOffline));
}


@override
int get hashCode => Object.hash(runtimeType,dosesTaken,dosesPending,totalMemories,const DeepCollectionEquality().hash(latestMemories),dailySummary,dailySummaryEn,const DeepCollectionEquality().hash(reminders),aiOffline);

@override
String toString() {
  return 'DashboardSnapshot(dosesTaken: $dosesTaken, dosesPending: $dosesPending, totalMemories: $totalMemories, latestMemories: $latestMemories, dailySummary: $dailySummary, dailySummaryEn: $dailySummaryEn, reminders: $reminders, aiOffline: $aiOffline)';
}


}

/// @nodoc
abstract mixin class $DashboardSnapshotCopyWith<$Res>  {
  factory $DashboardSnapshotCopyWith(DashboardSnapshot value, $Res Function(DashboardSnapshot) _then) = _$DashboardSnapshotCopyWithImpl;
@useResult
$Res call({
 int dosesTaken, int dosesPending, int totalMemories, List<String> latestMemories, String? dailySummary, String? dailySummaryEn, List<ReminderLine> reminders, bool aiOffline
});




}
/// @nodoc
class _$DashboardSnapshotCopyWithImpl<$Res>
    implements $DashboardSnapshotCopyWith<$Res> {
  _$DashboardSnapshotCopyWithImpl(this._self, this._then);

  final DashboardSnapshot _self;
  final $Res Function(DashboardSnapshot) _then;

/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dosesTaken = null,Object? dosesPending = null,Object? totalMemories = null,Object? latestMemories = null,Object? dailySummary = freezed,Object? dailySummaryEn = freezed,Object? reminders = null,Object? aiOffline = null,}) {
  return _then(_self.copyWith(
dosesTaken: null == dosesTaken ? _self.dosesTaken : dosesTaken // ignore: cast_nullable_to_non_nullable
as int,dosesPending: null == dosesPending ? _self.dosesPending : dosesPending // ignore: cast_nullable_to_non_nullable
as int,totalMemories: null == totalMemories ? _self.totalMemories : totalMemories // ignore: cast_nullable_to_non_nullable
as int,latestMemories: null == latestMemories ? _self.latestMemories : latestMemories // ignore: cast_nullable_to_non_nullable
as List<String>,dailySummary: freezed == dailySummary ? _self.dailySummary : dailySummary // ignore: cast_nullable_to_non_nullable
as String?,dailySummaryEn: freezed == dailySummaryEn ? _self.dailySummaryEn : dailySummaryEn // ignore: cast_nullable_to_non_nullable
as String?,reminders: null == reminders ? _self.reminders : reminders // ignore: cast_nullable_to_non_nullable
as List<ReminderLine>,aiOffline: null == aiOffline ? _self.aiOffline : aiOffline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardSnapshot].
extension DashboardSnapshotPatterns on DashboardSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _DashboardSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int dosesTaken,  int dosesPending,  int totalMemories,  List<String> latestMemories,  String? dailySummary,  String? dailySummaryEn,  List<ReminderLine> reminders,  bool aiOffline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardSnapshot() when $default != null:
return $default(_that.dosesTaken,_that.dosesPending,_that.totalMemories,_that.latestMemories,_that.dailySummary,_that.dailySummaryEn,_that.reminders,_that.aiOffline);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int dosesTaken,  int dosesPending,  int totalMemories,  List<String> latestMemories,  String? dailySummary,  String? dailySummaryEn,  List<ReminderLine> reminders,  bool aiOffline)  $default,) {final _that = this;
switch (_that) {
case _DashboardSnapshot():
return $default(_that.dosesTaken,_that.dosesPending,_that.totalMemories,_that.latestMemories,_that.dailySummary,_that.dailySummaryEn,_that.reminders,_that.aiOffline);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int dosesTaken,  int dosesPending,  int totalMemories,  List<String> latestMemories,  String? dailySummary,  String? dailySummaryEn,  List<ReminderLine> reminders,  bool aiOffline)?  $default,) {final _that = this;
switch (_that) {
case _DashboardSnapshot() when $default != null:
return $default(_that.dosesTaken,_that.dosesPending,_that.totalMemories,_that.latestMemories,_that.dailySummary,_that.dailySummaryEn,_that.reminders,_that.aiOffline);case _:
  return null;

}
}

}

/// @nodoc


class _DashboardSnapshot implements DashboardSnapshot {
  const _DashboardSnapshot({this.dosesTaken = 0, this.dosesPending = 0, this.totalMemories = 0, final  List<String> latestMemories = const <String>[], this.dailySummary, this.dailySummaryEn, final  List<ReminderLine> reminders = const <ReminderLine>[], this.aiOffline = false}): _latestMemories = latestMemories,_reminders = reminders;
  

@override@JsonKey() final  int dosesTaken;
@override@JsonKey() final  int dosesPending;
@override@JsonKey() final  int totalMemories;
 final  List<String> _latestMemories;
@override@JsonKey() List<String> get latestMemories {
  if (_latestMemories is EqualUnmodifiableListView) return _latestMemories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_latestMemories);
}

@override final  String? dailySummary;
/// The same summary in English (null from an older server).
@override final  String? dailySummaryEn;
 final  List<ReminderLine> _reminders;
@override@JsonKey() List<ReminderLine> get reminders {
  if (_reminders is EqualUnmodifiableListView) return _reminders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reminders);
}

/// The AI engine is down and the server answers in fallback mode.
@override@JsonKey() final  bool aiOffline;

/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardSnapshotCopyWith<_DashboardSnapshot> get copyWith => __$DashboardSnapshotCopyWithImpl<_DashboardSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardSnapshot&&(identical(other.dosesTaken, dosesTaken) || other.dosesTaken == dosesTaken)&&(identical(other.dosesPending, dosesPending) || other.dosesPending == dosesPending)&&(identical(other.totalMemories, totalMemories) || other.totalMemories == totalMemories)&&const DeepCollectionEquality().equals(other._latestMemories, _latestMemories)&&(identical(other.dailySummary, dailySummary) || other.dailySummary == dailySummary)&&(identical(other.dailySummaryEn, dailySummaryEn) || other.dailySummaryEn == dailySummaryEn)&&const DeepCollectionEquality().equals(other._reminders, _reminders)&&(identical(other.aiOffline, aiOffline) || other.aiOffline == aiOffline));
}


@override
int get hashCode => Object.hash(runtimeType,dosesTaken,dosesPending,totalMemories,const DeepCollectionEquality().hash(_latestMemories),dailySummary,dailySummaryEn,const DeepCollectionEquality().hash(_reminders),aiOffline);

@override
String toString() {
  return 'DashboardSnapshot(dosesTaken: $dosesTaken, dosesPending: $dosesPending, totalMemories: $totalMemories, latestMemories: $latestMemories, dailySummary: $dailySummary, dailySummaryEn: $dailySummaryEn, reminders: $reminders, aiOffline: $aiOffline)';
}


}

/// @nodoc
abstract mixin class _$DashboardSnapshotCopyWith<$Res> implements $DashboardSnapshotCopyWith<$Res> {
  factory _$DashboardSnapshotCopyWith(_DashboardSnapshot value, $Res Function(_DashboardSnapshot) _then) = __$DashboardSnapshotCopyWithImpl;
@override @useResult
$Res call({
 int dosesTaken, int dosesPending, int totalMemories, List<String> latestMemories, String? dailySummary, String? dailySummaryEn, List<ReminderLine> reminders, bool aiOffline
});




}
/// @nodoc
class __$DashboardSnapshotCopyWithImpl<$Res>
    implements _$DashboardSnapshotCopyWith<$Res> {
  __$DashboardSnapshotCopyWithImpl(this._self, this._then);

  final _DashboardSnapshot _self;
  final $Res Function(_DashboardSnapshot) _then;

/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dosesTaken = null,Object? dosesPending = null,Object? totalMemories = null,Object? latestMemories = null,Object? dailySummary = freezed,Object? dailySummaryEn = freezed,Object? reminders = null,Object? aiOffline = null,}) {
  return _then(_DashboardSnapshot(
dosesTaken: null == dosesTaken ? _self.dosesTaken : dosesTaken // ignore: cast_nullable_to_non_nullable
as int,dosesPending: null == dosesPending ? _self.dosesPending : dosesPending // ignore: cast_nullable_to_non_nullable
as int,totalMemories: null == totalMemories ? _self.totalMemories : totalMemories // ignore: cast_nullable_to_non_nullable
as int,latestMemories: null == latestMemories ? _self._latestMemories : latestMemories // ignore: cast_nullable_to_non_nullable
as List<String>,dailySummary: freezed == dailySummary ? _self.dailySummary : dailySummary // ignore: cast_nullable_to_non_nullable
as String?,dailySummaryEn: freezed == dailySummaryEn ? _self.dailySummaryEn : dailySummaryEn // ignore: cast_nullable_to_non_nullable
as String?,reminders: null == reminders ? _self._reminders : reminders // ignore: cast_nullable_to_non_nullable
as List<ReminderLine>,aiOffline: null == aiOffline ? _self.aiOffline : aiOffline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
