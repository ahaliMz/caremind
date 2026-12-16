// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'activity_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ActivityCountDto {

 int get days; int get correct; int get total;
/// Create a copy of ActivityCountDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivityCountDtoCopyWith<ActivityCountDto> get copyWith => _$ActivityCountDtoCopyWithImpl<ActivityCountDto>(this as ActivityCountDto, _$identity);

  /// Serializes this ActivityCountDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActivityCountDto&&(identical(other.days, days) || other.days == days)&&(identical(other.correct, correct) || other.correct == correct)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,days,correct,total);

@override
String toString() {
  return 'ActivityCountDto(days: $days, correct: $correct, total: $total)';
}


}

/// @nodoc
abstract mixin class $ActivityCountDtoCopyWith<$Res>  {
  factory $ActivityCountDtoCopyWith(ActivityCountDto value, $Res Function(ActivityCountDto) _then) = _$ActivityCountDtoCopyWithImpl;
@useResult
$Res call({
 int days, int correct, int total
});




}
/// @nodoc
class _$ActivityCountDtoCopyWithImpl<$Res>
    implements $ActivityCountDtoCopyWith<$Res> {
  _$ActivityCountDtoCopyWithImpl(this._self, this._then);

  final ActivityCountDto _self;
  final $Res Function(ActivityCountDto) _then;

/// Create a copy of ActivityCountDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? days = null,Object? correct = null,Object? total = null,}) {
  return _then(_self.copyWith(
days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int,correct: null == correct ? _self.correct : correct // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ActivityCountDto].
extension ActivityCountDtoPatterns on ActivityCountDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActivityCountDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActivityCountDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActivityCountDto value)  $default,){
final _that = this;
switch (_that) {
case _ActivityCountDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActivityCountDto value)?  $default,){
final _that = this;
switch (_that) {
case _ActivityCountDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int days,  int correct,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActivityCountDto() when $default != null:
return $default(_that.days,_that.correct,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int days,  int correct,  int total)  $default,) {final _that = this;
switch (_that) {
case _ActivityCountDto():
return $default(_that.days,_that.correct,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int days,  int correct,  int total)?  $default,) {final _that = this;
switch (_that) {
case _ActivityCountDto() when $default != null:
return $default(_that.days,_that.correct,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ActivityCountDto implements ActivityCountDto {
  const _ActivityCountDto({this.days = 0, this.correct = 0, this.total = 0});
  factory _ActivityCountDto.fromJson(Map<String, dynamic> json) => _$ActivityCountDtoFromJson(json);

@override@JsonKey() final  int days;
@override@JsonKey() final  int correct;
@override@JsonKey() final  int total;

/// Create a copy of ActivityCountDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActivityCountDtoCopyWith<_ActivityCountDto> get copyWith => __$ActivityCountDtoCopyWithImpl<_ActivityCountDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ActivityCountDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActivityCountDto&&(identical(other.days, days) || other.days == days)&&(identical(other.correct, correct) || other.correct == correct)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,days,correct,total);

@override
String toString() {
  return 'ActivityCountDto(days: $days, correct: $correct, total: $total)';
}


}

/// @nodoc
abstract mixin class _$ActivityCountDtoCopyWith<$Res> implements $ActivityCountDtoCopyWith<$Res> {
  factory _$ActivityCountDtoCopyWith(_ActivityCountDto value, $Res Function(_ActivityCountDto) _then) = __$ActivityCountDtoCopyWithImpl;
@override @useResult
$Res call({
 int days, int correct, int total
});




}
/// @nodoc
class __$ActivityCountDtoCopyWithImpl<$Res>
    implements _$ActivityCountDtoCopyWith<$Res> {
  __$ActivityCountDtoCopyWithImpl(this._self, this._then);

  final _ActivityCountDto _self;
  final $Res Function(_ActivityCountDto) _then;

/// Create a copy of ActivityCountDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? days = null,Object? correct = null,Object? total = null,}) {
  return _then(_ActivityCountDto(
days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int,correct: null == correct ? _self.correct : correct // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ActivitySummaryDto {

 ActivityCountDto get calm; ActivityCountDto get stories; ActivityCountDto get brain;
/// Create a copy of ActivitySummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivitySummaryDtoCopyWith<ActivitySummaryDto> get copyWith => _$ActivitySummaryDtoCopyWithImpl<ActivitySummaryDto>(this as ActivitySummaryDto, _$identity);

  /// Serializes this ActivitySummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActivitySummaryDto&&(identical(other.calm, calm) || other.calm == calm)&&(identical(other.stories, stories) || other.stories == stories)&&(identical(other.brain, brain) || other.brain == brain));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,calm,stories,brain);

@override
String toString() {
  return 'ActivitySummaryDto(calm: $calm, stories: $stories, brain: $brain)';
}


}

/// @nodoc
abstract mixin class $ActivitySummaryDtoCopyWith<$Res>  {
  factory $ActivitySummaryDtoCopyWith(ActivitySummaryDto value, $Res Function(ActivitySummaryDto) _then) = _$ActivitySummaryDtoCopyWithImpl;
@useResult
$Res call({
 ActivityCountDto calm, ActivityCountDto stories, ActivityCountDto brain
});


$ActivityCountDtoCopyWith<$Res> get calm;$ActivityCountDtoCopyWith<$Res> get stories;$ActivityCountDtoCopyWith<$Res> get brain;

}
/// @nodoc
class _$ActivitySummaryDtoCopyWithImpl<$Res>
    implements $ActivitySummaryDtoCopyWith<$Res> {
  _$ActivitySummaryDtoCopyWithImpl(this._self, this._then);

  final ActivitySummaryDto _self;
  final $Res Function(ActivitySummaryDto) _then;

/// Create a copy of ActivitySummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? calm = null,Object? stories = null,Object? brain = null,}) {
  return _then(_self.copyWith(
calm: null == calm ? _self.calm : calm // ignore: cast_nullable_to_non_nullable
as ActivityCountDto,stories: null == stories ? _self.stories : stories // ignore: cast_nullable_to_non_nullable
as ActivityCountDto,brain: null == brain ? _self.brain : brain // ignore: cast_nullable_to_non_nullable
as ActivityCountDto,
  ));
}
/// Create a copy of ActivitySummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActivityCountDtoCopyWith<$Res> get calm {
  
  return $ActivityCountDtoCopyWith<$Res>(_self.calm, (value) {
    return _then(_self.copyWith(calm: value));
  });
}/// Create a copy of ActivitySummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActivityCountDtoCopyWith<$Res> get stories {
  
  return $ActivityCountDtoCopyWith<$Res>(_self.stories, (value) {
    return _then(_self.copyWith(stories: value));
  });
}/// Create a copy of ActivitySummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActivityCountDtoCopyWith<$Res> get brain {
  
  return $ActivityCountDtoCopyWith<$Res>(_self.brain, (value) {
    return _then(_self.copyWith(brain: value));
  });
}
}


/// Adds pattern-matching-related methods to [ActivitySummaryDto].
extension ActivitySummaryDtoPatterns on ActivitySummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActivitySummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActivitySummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActivitySummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _ActivitySummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActivitySummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _ActivitySummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ActivityCountDto calm,  ActivityCountDto stories,  ActivityCountDto brain)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActivitySummaryDto() when $default != null:
return $default(_that.calm,_that.stories,_that.brain);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ActivityCountDto calm,  ActivityCountDto stories,  ActivityCountDto brain)  $default,) {final _that = this;
switch (_that) {
case _ActivitySummaryDto():
return $default(_that.calm,_that.stories,_that.brain);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ActivityCountDto calm,  ActivityCountDto stories,  ActivityCountDto brain)?  $default,) {final _that = this;
switch (_that) {
case _ActivitySummaryDto() when $default != null:
return $default(_that.calm,_that.stories,_that.brain);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ActivitySummaryDto extends ActivitySummaryDto {
  const _ActivitySummaryDto({this.calm = const ActivityCountDto(), this.stories = const ActivityCountDto(), this.brain = const ActivityCountDto()}): super._();
  factory _ActivitySummaryDto.fromJson(Map<String, dynamic> json) => _$ActivitySummaryDtoFromJson(json);

@override@JsonKey() final  ActivityCountDto calm;
@override@JsonKey() final  ActivityCountDto stories;
@override@JsonKey() final  ActivityCountDto brain;

/// Create a copy of ActivitySummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActivitySummaryDtoCopyWith<_ActivitySummaryDto> get copyWith => __$ActivitySummaryDtoCopyWithImpl<_ActivitySummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ActivitySummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActivitySummaryDto&&(identical(other.calm, calm) || other.calm == calm)&&(identical(other.stories, stories) || other.stories == stories)&&(identical(other.brain, brain) || other.brain == brain));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,calm,stories,brain);

@override
String toString() {
  return 'ActivitySummaryDto(calm: $calm, stories: $stories, brain: $brain)';
}


}

/// @nodoc
abstract mixin class _$ActivitySummaryDtoCopyWith<$Res> implements $ActivitySummaryDtoCopyWith<$Res> {
  factory _$ActivitySummaryDtoCopyWith(_ActivitySummaryDto value, $Res Function(_ActivitySummaryDto) _then) = __$ActivitySummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 ActivityCountDto calm, ActivityCountDto stories, ActivityCountDto brain
});


@override $ActivityCountDtoCopyWith<$Res> get calm;@override $ActivityCountDtoCopyWith<$Res> get stories;@override $ActivityCountDtoCopyWith<$Res> get brain;

}
/// @nodoc
class __$ActivitySummaryDtoCopyWithImpl<$Res>
    implements _$ActivitySummaryDtoCopyWith<$Res> {
  __$ActivitySummaryDtoCopyWithImpl(this._self, this._then);

  final _ActivitySummaryDto _self;
  final $Res Function(_ActivitySummaryDto) _then;

/// Create a copy of ActivitySummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? calm = null,Object? stories = null,Object? brain = null,}) {
  return _then(_ActivitySummaryDto(
calm: null == calm ? _self.calm : calm // ignore: cast_nullable_to_non_nullable
as ActivityCountDto,stories: null == stories ? _self.stories : stories // ignore: cast_nullable_to_non_nullable
as ActivityCountDto,brain: null == brain ? _self.brain : brain // ignore: cast_nullable_to_non_nullable
as ActivityCountDto,
  ));
}

/// Create a copy of ActivitySummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActivityCountDtoCopyWith<$Res> get calm {
  
  return $ActivityCountDtoCopyWith<$Res>(_self.calm, (value) {
    return _then(_self.copyWith(calm: value));
  });
}/// Create a copy of ActivitySummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActivityCountDtoCopyWith<$Res> get stories {
  
  return $ActivityCountDtoCopyWith<$Res>(_self.stories, (value) {
    return _then(_self.copyWith(stories: value));
  });
}/// Create a copy of ActivitySummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActivityCountDtoCopyWith<$Res> get brain {
  
  return $ActivityCountDtoCopyWith<$Res>(_self.brain, (value) {
    return _then(_self.copyWith(brain: value));
  });
}
}

// dart format on
