// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'brain_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BrainState {

 List<BrainQuestion> get questions; int get index;/// Choices already tried and not right; they can no longer be tapped.
 Set<Object> get tried;/// The current question is answered right; "next" shows.
 bool get solved;/// The pictures of a "remember" question are still being looked at.
 bool get looking;/// Right at the first try so far.
 int get correct; bool get finished;
/// Create a copy of BrainState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrainStateCopyWith<BrainState> get copyWith => _$BrainStateCopyWithImpl<BrainState>(this as BrainState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrainState&&const DeepCollectionEquality().equals(other.questions, questions)&&(identical(other.index, index) || other.index == index)&&const DeepCollectionEquality().equals(other.tried, tried)&&(identical(other.solved, solved) || other.solved == solved)&&(identical(other.looking, looking) || other.looking == looking)&&(identical(other.correct, correct) || other.correct == correct)&&(identical(other.finished, finished) || other.finished == finished));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(questions),index,const DeepCollectionEquality().hash(tried),solved,looking,correct,finished);

@override
String toString() {
  return 'BrainState(questions: $questions, index: $index, tried: $tried, solved: $solved, looking: $looking, correct: $correct, finished: $finished)';
}


}

/// @nodoc
abstract mixin class $BrainStateCopyWith<$Res>  {
  factory $BrainStateCopyWith(BrainState value, $Res Function(BrainState) _then) = _$BrainStateCopyWithImpl;
@useResult
$Res call({
 List<BrainQuestion> questions, int index, Set<Object> tried, bool solved, bool looking, int correct, bool finished
});




}
/// @nodoc
class _$BrainStateCopyWithImpl<$Res>
    implements $BrainStateCopyWith<$Res> {
  _$BrainStateCopyWithImpl(this._self, this._then);

  final BrainState _self;
  final $Res Function(BrainState) _then;

/// Create a copy of BrainState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? questions = null,Object? index = null,Object? tried = null,Object? solved = null,Object? looking = null,Object? correct = null,Object? finished = null,}) {
  return _then(_self.copyWith(
questions: null == questions ? _self.questions : questions // ignore: cast_nullable_to_non_nullable
as List<BrainQuestion>,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,tried: null == tried ? _self.tried : tried // ignore: cast_nullable_to_non_nullable
as Set<Object>,solved: null == solved ? _self.solved : solved // ignore: cast_nullable_to_non_nullable
as bool,looking: null == looking ? _self.looking : looking // ignore: cast_nullable_to_non_nullable
as bool,correct: null == correct ? _self.correct : correct // ignore: cast_nullable_to_non_nullable
as int,finished: null == finished ? _self.finished : finished // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BrainState].
extension BrainStatePatterns on BrainState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BrainState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BrainState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BrainState value)  $default,){
final _that = this;
switch (_that) {
case _BrainState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BrainState value)?  $default,){
final _that = this;
switch (_that) {
case _BrainState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<BrainQuestion> questions,  int index,  Set<Object> tried,  bool solved,  bool looking,  int correct,  bool finished)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BrainState() when $default != null:
return $default(_that.questions,_that.index,_that.tried,_that.solved,_that.looking,_that.correct,_that.finished);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<BrainQuestion> questions,  int index,  Set<Object> tried,  bool solved,  bool looking,  int correct,  bool finished)  $default,) {final _that = this;
switch (_that) {
case _BrainState():
return $default(_that.questions,_that.index,_that.tried,_that.solved,_that.looking,_that.correct,_that.finished);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<BrainQuestion> questions,  int index,  Set<Object> tried,  bool solved,  bool looking,  int correct,  bool finished)?  $default,) {final _that = this;
switch (_that) {
case _BrainState() when $default != null:
return $default(_that.questions,_that.index,_that.tried,_that.solved,_that.looking,_that.correct,_that.finished);case _:
  return null;

}
}

}

/// @nodoc


class _BrainState extends BrainState {
  const _BrainState({final  List<BrainQuestion> questions = const <BrainQuestion>[], this.index = 0, final  Set<Object> tried = const <Object>{}, this.solved = false, this.looking = false, this.correct = 0, this.finished = false}): _questions = questions,_tried = tried,super._();
  

 final  List<BrainQuestion> _questions;
@override@JsonKey() List<BrainQuestion> get questions {
  if (_questions is EqualUnmodifiableListView) return _questions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_questions);
}

@override@JsonKey() final  int index;
/// Choices already tried and not right; they can no longer be tapped.
 final  Set<Object> _tried;
/// Choices already tried and not right; they can no longer be tapped.
@override@JsonKey() Set<Object> get tried {
  if (_tried is EqualUnmodifiableSetView) return _tried;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_tried);
}

/// The current question is answered right; "next" shows.
@override@JsonKey() final  bool solved;
/// The pictures of a "remember" question are still being looked at.
@override@JsonKey() final  bool looking;
/// Right at the first try so far.
@override@JsonKey() final  int correct;
@override@JsonKey() final  bool finished;

/// Create a copy of BrainState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BrainStateCopyWith<_BrainState> get copyWith => __$BrainStateCopyWithImpl<_BrainState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BrainState&&const DeepCollectionEquality().equals(other._questions, _questions)&&(identical(other.index, index) || other.index == index)&&const DeepCollectionEquality().equals(other._tried, _tried)&&(identical(other.solved, solved) || other.solved == solved)&&(identical(other.looking, looking) || other.looking == looking)&&(identical(other.correct, correct) || other.correct == correct)&&(identical(other.finished, finished) || other.finished == finished));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_questions),index,const DeepCollectionEquality().hash(_tried),solved,looking,correct,finished);

@override
String toString() {
  return 'BrainState(questions: $questions, index: $index, tried: $tried, solved: $solved, looking: $looking, correct: $correct, finished: $finished)';
}


}

/// @nodoc
abstract mixin class _$BrainStateCopyWith<$Res> implements $BrainStateCopyWith<$Res> {
  factory _$BrainStateCopyWith(_BrainState value, $Res Function(_BrainState) _then) = __$BrainStateCopyWithImpl;
@override @useResult
$Res call({
 List<BrainQuestion> questions, int index, Set<Object> tried, bool solved, bool looking, int correct, bool finished
});




}
/// @nodoc
class __$BrainStateCopyWithImpl<$Res>
    implements _$BrainStateCopyWith<$Res> {
  __$BrainStateCopyWithImpl(this._self, this._then);

  final _BrainState _self;
  final $Res Function(_BrainState) _then;

/// Create a copy of BrainState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? questions = null,Object? index = null,Object? tried = null,Object? solved = null,Object? looking = null,Object? correct = null,Object? finished = null,}) {
  return _then(_BrainState(
questions: null == questions ? _self._questions : questions // ignore: cast_nullable_to_non_nullable
as List<BrainQuestion>,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,tried: null == tried ? _self._tried : tried // ignore: cast_nullable_to_non_nullable
as Set<Object>,solved: null == solved ? _self.solved : solved // ignore: cast_nullable_to_non_nullable
as bool,looking: null == looking ? _self.looking : looking // ignore: cast_nullable_to_non_nullable
as bool,correct: null == correct ? _self.correct : correct // ignore: cast_nullable_to_non_nullable
as int,finished: null == finished ? _self.finished : finished // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
