// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'brain_exercise.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BrainQuestion {

 List<Object> get options; Object get answer;



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrainQuestion&&const DeepCollectionEquality().equals(other.options, options)&&const DeepCollectionEquality().equals(other.answer, answer));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(options),const DeepCollectionEquality().hash(answer));

@override
String toString() {
  return 'BrainQuestion(options: $options, answer: $answer)';
}


}

/// @nodoc
class $BrainQuestionCopyWith<$Res>  {
$BrainQuestionCopyWith(BrainQuestion _, $Res Function(BrainQuestion) __);
}


/// Adds pattern-matching-related methods to [BrainQuestion].
extension BrainQuestionPatterns on BrainQuestion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OddOneOutQuestion value)?  oddOneOut,TResult Function( RememberQuestion value)?  remember,TResult Function( SumQuestion value)?  sum,TResult Function( NextDayQuestion value)?  nextDay,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OddOneOutQuestion() when oddOneOut != null:
return oddOneOut(_that);case RememberQuestion() when remember != null:
return remember(_that);case SumQuestion() when sum != null:
return sum(_that);case NextDayQuestion() when nextDay != null:
return nextDay(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OddOneOutQuestion value)  oddOneOut,required TResult Function( RememberQuestion value)  remember,required TResult Function( SumQuestion value)  sum,required TResult Function( NextDayQuestion value)  nextDay,}){
final _that = this;
switch (_that) {
case OddOneOutQuestion():
return oddOneOut(_that);case RememberQuestion():
return remember(_that);case SumQuestion():
return sum(_that);case NextDayQuestion():
return nextDay(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OddOneOutQuestion value)?  oddOneOut,TResult? Function( RememberQuestion value)?  remember,TResult? Function( SumQuestion value)?  sum,TResult? Function( NextDayQuestion value)?  nextDay,}){
final _that = this;
switch (_that) {
case OddOneOutQuestion() when oddOneOut != null:
return oddOneOut(_that);case RememberQuestion() when remember != null:
return remember(_that);case SumQuestion() when sum != null:
return sum(_that);case NextDayQuestion() when nextDay != null:
return nextDay(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( List<BrainPicture> options,  BrainPicture answer)?  oddOneOut,TResult Function( List<BrainPicture> shown,  List<BrainPicture> options,  BrainPicture answer)?  remember,TResult Function( int a,  int b,  List<int> options,  int answer)?  sum,TResult Function( int day,  List<int> options,  int answer)?  nextDay,required TResult orElse(),}) {final _that = this;
switch (_that) {
case OddOneOutQuestion() when oddOneOut != null:
return oddOneOut(_that.options,_that.answer);case RememberQuestion() when remember != null:
return remember(_that.shown,_that.options,_that.answer);case SumQuestion() when sum != null:
return sum(_that.a,_that.b,_that.options,_that.answer);case NextDayQuestion() when nextDay != null:
return nextDay(_that.day,_that.options,_that.answer);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( List<BrainPicture> options,  BrainPicture answer)  oddOneOut,required TResult Function( List<BrainPicture> shown,  List<BrainPicture> options,  BrainPicture answer)  remember,required TResult Function( int a,  int b,  List<int> options,  int answer)  sum,required TResult Function( int day,  List<int> options,  int answer)  nextDay,}) {final _that = this;
switch (_that) {
case OddOneOutQuestion():
return oddOneOut(_that.options,_that.answer);case RememberQuestion():
return remember(_that.shown,_that.options,_that.answer);case SumQuestion():
return sum(_that.a,_that.b,_that.options,_that.answer);case NextDayQuestion():
return nextDay(_that.day,_that.options,_that.answer);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( List<BrainPicture> options,  BrainPicture answer)?  oddOneOut,TResult? Function( List<BrainPicture> shown,  List<BrainPicture> options,  BrainPicture answer)?  remember,TResult? Function( int a,  int b,  List<int> options,  int answer)?  sum,TResult? Function( int day,  List<int> options,  int answer)?  nextDay,}) {final _that = this;
switch (_that) {
case OddOneOutQuestion() when oddOneOut != null:
return oddOneOut(_that.options,_that.answer);case RememberQuestion() when remember != null:
return remember(_that.shown,_that.options,_that.answer);case SumQuestion() when sum != null:
return sum(_that.a,_that.b,_that.options,_that.answer);case NextDayQuestion() when nextDay != null:
return nextDay(_that.day,_that.options,_that.answer);case _:
  return null;

}
}

}

/// @nodoc


class OddOneOutQuestion extends BrainQuestion {
  const OddOneOutQuestion({required final  List<BrainPicture> options, required this.answer}): _options = options,super._();
  

 final  List<BrainPicture> _options;
@override List<BrainPicture> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override final  BrainPicture answer;

/// Create a copy of BrainQuestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OddOneOutQuestionCopyWith<OddOneOutQuestion> get copyWith => _$OddOneOutQuestionCopyWithImpl<OddOneOutQuestion>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OddOneOutQuestion&&const DeepCollectionEquality().equals(other._options, _options)&&(identical(other.answer, answer) || other.answer == answer));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_options),answer);

@override
String toString() {
  return 'BrainQuestion.oddOneOut(options: $options, answer: $answer)';
}


}

/// @nodoc
abstract mixin class $OddOneOutQuestionCopyWith<$Res> implements $BrainQuestionCopyWith<$Res> {
  factory $OddOneOutQuestionCopyWith(OddOneOutQuestion value, $Res Function(OddOneOutQuestion) _then) = _$OddOneOutQuestionCopyWithImpl;
@useResult
$Res call({
 List<BrainPicture> options, BrainPicture answer
});




}
/// @nodoc
class _$OddOneOutQuestionCopyWithImpl<$Res>
    implements $OddOneOutQuestionCopyWith<$Res> {
  _$OddOneOutQuestionCopyWithImpl(this._self, this._then);

  final OddOneOutQuestion _self;
  final $Res Function(OddOneOutQuestion) _then;

/// Create a copy of BrainQuestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? options = null,Object? answer = null,}) {
  return _then(OddOneOutQuestion(
options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<BrainPicture>,answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as BrainPicture,
  ));
}


}

/// @nodoc


class RememberQuestion extends BrainQuestion {
  const RememberQuestion({required final  List<BrainPicture> shown, required final  List<BrainPicture> options, required this.answer}): _shown = shown,_options = options,super._();
  

 final  List<BrainPicture> _shown;
 List<BrainPicture> get shown {
  if (_shown is EqualUnmodifiableListView) return _shown;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_shown);
}

 final  List<BrainPicture> _options;
@override List<BrainPicture> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override final  BrainPicture answer;

/// Create a copy of BrainQuestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RememberQuestionCopyWith<RememberQuestion> get copyWith => _$RememberQuestionCopyWithImpl<RememberQuestion>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RememberQuestion&&const DeepCollectionEquality().equals(other._shown, _shown)&&const DeepCollectionEquality().equals(other._options, _options)&&(identical(other.answer, answer) || other.answer == answer));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_shown),const DeepCollectionEquality().hash(_options),answer);

@override
String toString() {
  return 'BrainQuestion.remember(shown: $shown, options: $options, answer: $answer)';
}


}

/// @nodoc
abstract mixin class $RememberQuestionCopyWith<$Res> implements $BrainQuestionCopyWith<$Res> {
  factory $RememberQuestionCopyWith(RememberQuestion value, $Res Function(RememberQuestion) _then) = _$RememberQuestionCopyWithImpl;
@useResult
$Res call({
 List<BrainPicture> shown, List<BrainPicture> options, BrainPicture answer
});




}
/// @nodoc
class _$RememberQuestionCopyWithImpl<$Res>
    implements $RememberQuestionCopyWith<$Res> {
  _$RememberQuestionCopyWithImpl(this._self, this._then);

  final RememberQuestion _self;
  final $Res Function(RememberQuestion) _then;

/// Create a copy of BrainQuestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? shown = null,Object? options = null,Object? answer = null,}) {
  return _then(RememberQuestion(
shown: null == shown ? _self._shown : shown // ignore: cast_nullable_to_non_nullable
as List<BrainPicture>,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<BrainPicture>,answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as BrainPicture,
  ));
}


}

/// @nodoc


class SumQuestion extends BrainQuestion {
  const SumQuestion({required this.a, required this.b, required final  List<int> options, required this.answer}): _options = options,super._();
  

 final  int a;
 final  int b;
 final  List<int> _options;
@override List<int> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override final  int answer;

/// Create a copy of BrainQuestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SumQuestionCopyWith<SumQuestion> get copyWith => _$SumQuestionCopyWithImpl<SumQuestion>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SumQuestion&&(identical(other.a, a) || other.a == a)&&(identical(other.b, b) || other.b == b)&&const DeepCollectionEquality().equals(other._options, _options)&&(identical(other.answer, answer) || other.answer == answer));
}


@override
int get hashCode => Object.hash(runtimeType,a,b,const DeepCollectionEquality().hash(_options),answer);

@override
String toString() {
  return 'BrainQuestion.sum(a: $a, b: $b, options: $options, answer: $answer)';
}


}

/// @nodoc
abstract mixin class $SumQuestionCopyWith<$Res> implements $BrainQuestionCopyWith<$Res> {
  factory $SumQuestionCopyWith(SumQuestion value, $Res Function(SumQuestion) _then) = _$SumQuestionCopyWithImpl;
@useResult
$Res call({
 int a, int b, List<int> options, int answer
});




}
/// @nodoc
class _$SumQuestionCopyWithImpl<$Res>
    implements $SumQuestionCopyWith<$Res> {
  _$SumQuestionCopyWithImpl(this._self, this._then);

  final SumQuestion _self;
  final $Res Function(SumQuestion) _then;

/// Create a copy of BrainQuestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? a = null,Object? b = null,Object? options = null,Object? answer = null,}) {
  return _then(SumQuestion(
a: null == a ? _self.a : a // ignore: cast_nullable_to_non_nullable
as int,b: null == b ? _self.b : b // ignore: cast_nullable_to_non_nullable
as int,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<int>,answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class NextDayQuestion extends BrainQuestion {
  const NextDayQuestion({required this.day, required final  List<int> options, required this.answer}): _options = options,super._();
  

 final  int day;
 final  List<int> _options;
@override List<int> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override final  int answer;

/// Create a copy of BrainQuestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NextDayQuestionCopyWith<NextDayQuestion> get copyWith => _$NextDayQuestionCopyWithImpl<NextDayQuestion>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NextDayQuestion&&(identical(other.day, day) || other.day == day)&&const DeepCollectionEquality().equals(other._options, _options)&&(identical(other.answer, answer) || other.answer == answer));
}


@override
int get hashCode => Object.hash(runtimeType,day,const DeepCollectionEquality().hash(_options),answer);

@override
String toString() {
  return 'BrainQuestion.nextDay(day: $day, options: $options, answer: $answer)';
}


}

/// @nodoc
abstract mixin class $NextDayQuestionCopyWith<$Res> implements $BrainQuestionCopyWith<$Res> {
  factory $NextDayQuestionCopyWith(NextDayQuestion value, $Res Function(NextDayQuestion) _then) = _$NextDayQuestionCopyWithImpl;
@useResult
$Res call({
 int day, List<int> options, int answer
});




}
/// @nodoc
class _$NextDayQuestionCopyWithImpl<$Res>
    implements $NextDayQuestionCopyWith<$Res> {
  _$NextDayQuestionCopyWithImpl(this._self, this._then);

  final NextDayQuestion _self;
  final $Res Function(NextDayQuestion) _then;

/// Create a copy of BrainQuestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? day = null,Object? options = null,Object? answer = null,}) {
  return _then(NextDayQuestion(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<int>,answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
