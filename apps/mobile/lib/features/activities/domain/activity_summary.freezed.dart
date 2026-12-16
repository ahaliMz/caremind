// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'activity_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ActivitySummary {

 int get calmDays; int get storyDays; int get brainDays;/// Brain exercise answers right at the first try, out of [brainTotal].
 int get brainCorrect; int get brainTotal;
/// Create a copy of ActivitySummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivitySummaryCopyWith<ActivitySummary> get copyWith => _$ActivitySummaryCopyWithImpl<ActivitySummary>(this as ActivitySummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActivitySummary&&(identical(other.calmDays, calmDays) || other.calmDays == calmDays)&&(identical(other.storyDays, storyDays) || other.storyDays == storyDays)&&(identical(other.brainDays, brainDays) || other.brainDays == brainDays)&&(identical(other.brainCorrect, brainCorrect) || other.brainCorrect == brainCorrect)&&(identical(other.brainTotal, brainTotal) || other.brainTotal == brainTotal));
}


@override
int get hashCode => Object.hash(runtimeType,calmDays,storyDays,brainDays,brainCorrect,brainTotal);

@override
String toString() {
  return 'ActivitySummary(calmDays: $calmDays, storyDays: $storyDays, brainDays: $brainDays, brainCorrect: $brainCorrect, brainTotal: $brainTotal)';
}


}

/// @nodoc
abstract mixin class $ActivitySummaryCopyWith<$Res>  {
  factory $ActivitySummaryCopyWith(ActivitySummary value, $Res Function(ActivitySummary) _then) = _$ActivitySummaryCopyWithImpl;
@useResult
$Res call({
 int calmDays, int storyDays, int brainDays, int brainCorrect, int brainTotal
});




}
/// @nodoc
class _$ActivitySummaryCopyWithImpl<$Res>
    implements $ActivitySummaryCopyWith<$Res> {
  _$ActivitySummaryCopyWithImpl(this._self, this._then);

  final ActivitySummary _self;
  final $Res Function(ActivitySummary) _then;

/// Create a copy of ActivitySummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? calmDays = null,Object? storyDays = null,Object? brainDays = null,Object? brainCorrect = null,Object? brainTotal = null,}) {
  return _then(_self.copyWith(
calmDays: null == calmDays ? _self.calmDays : calmDays // ignore: cast_nullable_to_non_nullable
as int,storyDays: null == storyDays ? _self.storyDays : storyDays // ignore: cast_nullable_to_non_nullable
as int,brainDays: null == brainDays ? _self.brainDays : brainDays // ignore: cast_nullable_to_non_nullable
as int,brainCorrect: null == brainCorrect ? _self.brainCorrect : brainCorrect // ignore: cast_nullable_to_non_nullable
as int,brainTotal: null == brainTotal ? _self.brainTotal : brainTotal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ActivitySummary].
extension ActivitySummaryPatterns on ActivitySummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActivitySummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActivitySummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActivitySummary value)  $default,){
final _that = this;
switch (_that) {
case _ActivitySummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActivitySummary value)?  $default,){
final _that = this;
switch (_that) {
case _ActivitySummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int calmDays,  int storyDays,  int brainDays,  int brainCorrect,  int brainTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActivitySummary() when $default != null:
return $default(_that.calmDays,_that.storyDays,_that.brainDays,_that.brainCorrect,_that.brainTotal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int calmDays,  int storyDays,  int brainDays,  int brainCorrect,  int brainTotal)  $default,) {final _that = this;
switch (_that) {
case _ActivitySummary():
return $default(_that.calmDays,_that.storyDays,_that.brainDays,_that.brainCorrect,_that.brainTotal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int calmDays,  int storyDays,  int brainDays,  int brainCorrect,  int brainTotal)?  $default,) {final _that = this;
switch (_that) {
case _ActivitySummary() when $default != null:
return $default(_that.calmDays,_that.storyDays,_that.brainDays,_that.brainCorrect,_that.brainTotal);case _:
  return null;

}
}

}

/// @nodoc


class _ActivitySummary implements ActivitySummary {
  const _ActivitySummary({this.calmDays = 0, this.storyDays = 0, this.brainDays = 0, this.brainCorrect = 0, this.brainTotal = 0});
  

@override@JsonKey() final  int calmDays;
@override@JsonKey() final  int storyDays;
@override@JsonKey() final  int brainDays;
/// Brain exercise answers right at the first try, out of [brainTotal].
@override@JsonKey() final  int brainCorrect;
@override@JsonKey() final  int brainTotal;

/// Create a copy of ActivitySummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActivitySummaryCopyWith<_ActivitySummary> get copyWith => __$ActivitySummaryCopyWithImpl<_ActivitySummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActivitySummary&&(identical(other.calmDays, calmDays) || other.calmDays == calmDays)&&(identical(other.storyDays, storyDays) || other.storyDays == storyDays)&&(identical(other.brainDays, brainDays) || other.brainDays == brainDays)&&(identical(other.brainCorrect, brainCorrect) || other.brainCorrect == brainCorrect)&&(identical(other.brainTotal, brainTotal) || other.brainTotal == brainTotal));
}


@override
int get hashCode => Object.hash(runtimeType,calmDays,storyDays,brainDays,brainCorrect,brainTotal);

@override
String toString() {
  return 'ActivitySummary(calmDays: $calmDays, storyDays: $storyDays, brainDays: $brainDays, brainCorrect: $brainCorrect, brainTotal: $brainTotal)';
}


}

/// @nodoc
abstract mixin class _$ActivitySummaryCopyWith<$Res> implements $ActivitySummaryCopyWith<$Res> {
  factory _$ActivitySummaryCopyWith(_ActivitySummary value, $Res Function(_ActivitySummary) _then) = __$ActivitySummaryCopyWithImpl;
@override @useResult
$Res call({
 int calmDays, int storyDays, int brainDays, int brainCorrect, int brainTotal
});




}
/// @nodoc
class __$ActivitySummaryCopyWithImpl<$Res>
    implements _$ActivitySummaryCopyWith<$Res> {
  __$ActivitySummaryCopyWithImpl(this._self, this._then);

  final _ActivitySummary _self;
  final $Res Function(_ActivitySummary) _then;

/// Create a copy of ActivitySummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? calmDays = null,Object? storyDays = null,Object? brainDays = null,Object? brainCorrect = null,Object? brainTotal = null,}) {
  return _then(_ActivitySummary(
calmDays: null == calmDays ? _self.calmDays : calmDays // ignore: cast_nullable_to_non_nullable
as int,storyDays: null == storyDays ? _self.storyDays : storyDays // ignore: cast_nullable_to_non_nullable
as int,brainDays: null == brainDays ? _self.brainDays : brainDays // ignore: cast_nullable_to_non_nullable
as int,brainCorrect: null == brainCorrect ? _self.brainCorrect : brainCorrect // ignore: cast_nullable_to_non_nullable
as int,brainTotal: null == brainTotal ? _self.brainTotal : brainTotal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
