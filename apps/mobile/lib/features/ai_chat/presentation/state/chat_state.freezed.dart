// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChatScope {

 ChatOwner get owner; int? get elderlyId;
/// Create a copy of ChatScope
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatScopeCopyWith<ChatScope> get copyWith => _$ChatScopeCopyWithImpl<ChatScope>(this as ChatScope, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatScope&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId));
}


@override
int get hashCode => Object.hash(runtimeType,owner,elderlyId);

@override
String toString() {
  return 'ChatScope(owner: $owner, elderlyId: $elderlyId)';
}


}

/// @nodoc
abstract mixin class $ChatScopeCopyWith<$Res>  {
  factory $ChatScopeCopyWith(ChatScope value, $Res Function(ChatScope) _then) = _$ChatScopeCopyWithImpl;
@useResult
$Res call({
 ChatOwner owner, int? elderlyId
});




}
/// @nodoc
class _$ChatScopeCopyWithImpl<$Res>
    implements $ChatScopeCopyWith<$Res> {
  _$ChatScopeCopyWithImpl(this._self, this._then);

  final ChatScope _self;
  final $Res Function(ChatScope) _then;

/// Create a copy of ChatScope
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? owner = null,Object? elderlyId = freezed,}) {
  return _then(_self.copyWith(
owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as ChatOwner,elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatScope].
extension ChatScopePatterns on ChatScope {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatScope value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatScope() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatScope value)  $default,){
final _that = this;
switch (_that) {
case _ChatScope():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatScope value)?  $default,){
final _that = this;
switch (_that) {
case _ChatScope() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ChatOwner owner,  int? elderlyId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatScope() when $default != null:
return $default(_that.owner,_that.elderlyId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ChatOwner owner,  int? elderlyId)  $default,) {final _that = this;
switch (_that) {
case _ChatScope():
return $default(_that.owner,_that.elderlyId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ChatOwner owner,  int? elderlyId)?  $default,) {final _that = this;
switch (_that) {
case _ChatScope() when $default != null:
return $default(_that.owner,_that.elderlyId);case _:
  return null;

}
}

}

/// @nodoc


class _ChatScope implements ChatScope {
  const _ChatScope({required this.owner, this.elderlyId});
  

@override final  ChatOwner owner;
@override final  int? elderlyId;

/// Create a copy of ChatScope
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatScopeCopyWith<_ChatScope> get copyWith => __$ChatScopeCopyWithImpl<_ChatScope>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatScope&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId));
}


@override
int get hashCode => Object.hash(runtimeType,owner,elderlyId);

@override
String toString() {
  return 'ChatScope(owner: $owner, elderlyId: $elderlyId)';
}


}

/// @nodoc
abstract mixin class _$ChatScopeCopyWith<$Res> implements $ChatScopeCopyWith<$Res> {
  factory _$ChatScopeCopyWith(_ChatScope value, $Res Function(_ChatScope) _then) = __$ChatScopeCopyWithImpl;
@override @useResult
$Res call({
 ChatOwner owner, int? elderlyId
});




}
/// @nodoc
class __$ChatScopeCopyWithImpl<$Res>
    implements _$ChatScopeCopyWith<$Res> {
  __$ChatScopeCopyWithImpl(this._self, this._then);

  final _ChatScope _self;
  final $Res Function(_ChatScope) _then;

/// Create a copy of ChatScope
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? owner = null,Object? elderlyId = freezed,}) {
  return _then(_ChatScope(
owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as ChatOwner,elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$ChatState {

 List<ChatMessage> get messages; HistoryStatus get history; bool get hasMoreHistory; bool get isLoadingEarlier; Failure? get earlierError; bool get isSending;/// The server answered recently (the status dot in the app bar).
 bool get connected;
/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatStateCopyWith<ChatState> get copyWith => _$ChatStateCopyWithImpl<ChatState>(this as ChatState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatState&&const DeepCollectionEquality().equals(other.messages, messages)&&(identical(other.history, history) || other.history == history)&&(identical(other.hasMoreHistory, hasMoreHistory) || other.hasMoreHistory == hasMoreHistory)&&(identical(other.isLoadingEarlier, isLoadingEarlier) || other.isLoadingEarlier == isLoadingEarlier)&&(identical(other.earlierError, earlierError) || other.earlierError == earlierError)&&(identical(other.isSending, isSending) || other.isSending == isSending)&&(identical(other.connected, connected) || other.connected == connected));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(messages),history,hasMoreHistory,isLoadingEarlier,earlierError,isSending,connected);

@override
String toString() {
  return 'ChatState(messages: $messages, history: $history, hasMoreHistory: $hasMoreHistory, isLoadingEarlier: $isLoadingEarlier, earlierError: $earlierError, isSending: $isSending, connected: $connected)';
}


}

/// @nodoc
abstract mixin class $ChatStateCopyWith<$Res>  {
  factory $ChatStateCopyWith(ChatState value, $Res Function(ChatState) _then) = _$ChatStateCopyWithImpl;
@useResult
$Res call({
 List<ChatMessage> messages, HistoryStatus history, bool hasMoreHistory, bool isLoadingEarlier, Failure? earlierError, bool isSending, bool connected
});




}
/// @nodoc
class _$ChatStateCopyWithImpl<$Res>
    implements $ChatStateCopyWith<$Res> {
  _$ChatStateCopyWithImpl(this._self, this._then);

  final ChatState _self;
  final $Res Function(ChatState) _then;

/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? messages = null,Object? history = null,Object? hasMoreHistory = null,Object? isLoadingEarlier = null,Object? earlierError = freezed,Object? isSending = null,Object? connected = null,}) {
  return _then(_self.copyWith(
messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as HistoryStatus,hasMoreHistory: null == hasMoreHistory ? _self.hasMoreHistory : hasMoreHistory // ignore: cast_nullable_to_non_nullable
as bool,isLoadingEarlier: null == isLoadingEarlier ? _self.isLoadingEarlier : isLoadingEarlier // ignore: cast_nullable_to_non_nullable
as bool,earlierError: freezed == earlierError ? _self.earlierError : earlierError // ignore: cast_nullable_to_non_nullable
as Failure?,isSending: null == isSending ? _self.isSending : isSending // ignore: cast_nullable_to_non_nullable
as bool,connected: null == connected ? _self.connected : connected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatState].
extension ChatStatePatterns on ChatState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatState value)  $default,){
final _that = this;
switch (_that) {
case _ChatState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatState value)?  $default,){
final _that = this;
switch (_that) {
case _ChatState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ChatMessage> messages,  HistoryStatus history,  bool hasMoreHistory,  bool isLoadingEarlier,  Failure? earlierError,  bool isSending,  bool connected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatState() when $default != null:
return $default(_that.messages,_that.history,_that.hasMoreHistory,_that.isLoadingEarlier,_that.earlierError,_that.isSending,_that.connected);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ChatMessage> messages,  HistoryStatus history,  bool hasMoreHistory,  bool isLoadingEarlier,  Failure? earlierError,  bool isSending,  bool connected)  $default,) {final _that = this;
switch (_that) {
case _ChatState():
return $default(_that.messages,_that.history,_that.hasMoreHistory,_that.isLoadingEarlier,_that.earlierError,_that.isSending,_that.connected);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ChatMessage> messages,  HistoryStatus history,  bool hasMoreHistory,  bool isLoadingEarlier,  Failure? earlierError,  bool isSending,  bool connected)?  $default,) {final _that = this;
switch (_that) {
case _ChatState() when $default != null:
return $default(_that.messages,_that.history,_that.hasMoreHistory,_that.isLoadingEarlier,_that.earlierError,_that.isSending,_that.connected);case _:
  return null;

}
}

}

/// @nodoc


class _ChatState extends ChatState {
  const _ChatState({final  List<ChatMessage> messages = const <ChatMessage>[], this.history = HistoryStatus.loading, this.hasMoreHistory = false, this.isLoadingEarlier = false, this.earlierError, this.isSending = false, this.connected = false}): _messages = messages,super._();
  

 final  List<ChatMessage> _messages;
@override@JsonKey() List<ChatMessage> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

@override@JsonKey() final  HistoryStatus history;
@override@JsonKey() final  bool hasMoreHistory;
@override@JsonKey() final  bool isLoadingEarlier;
@override final  Failure? earlierError;
@override@JsonKey() final  bool isSending;
/// The server answered recently (the status dot in the app bar).
@override@JsonKey() final  bool connected;

/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatStateCopyWith<_ChatState> get copyWith => __$ChatStateCopyWithImpl<_ChatState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatState&&const DeepCollectionEquality().equals(other._messages, _messages)&&(identical(other.history, history) || other.history == history)&&(identical(other.hasMoreHistory, hasMoreHistory) || other.hasMoreHistory == hasMoreHistory)&&(identical(other.isLoadingEarlier, isLoadingEarlier) || other.isLoadingEarlier == isLoadingEarlier)&&(identical(other.earlierError, earlierError) || other.earlierError == earlierError)&&(identical(other.isSending, isSending) || other.isSending == isSending)&&(identical(other.connected, connected) || other.connected == connected));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_messages),history,hasMoreHistory,isLoadingEarlier,earlierError,isSending,connected);

@override
String toString() {
  return 'ChatState(messages: $messages, history: $history, hasMoreHistory: $hasMoreHistory, isLoadingEarlier: $isLoadingEarlier, earlierError: $earlierError, isSending: $isSending, connected: $connected)';
}


}

/// @nodoc
abstract mixin class _$ChatStateCopyWith<$Res> implements $ChatStateCopyWith<$Res> {
  factory _$ChatStateCopyWith(_ChatState value, $Res Function(_ChatState) _then) = __$ChatStateCopyWithImpl;
@override @useResult
$Res call({
 List<ChatMessage> messages, HistoryStatus history, bool hasMoreHistory, bool isLoadingEarlier, Failure? earlierError, bool isSending, bool connected
});




}
/// @nodoc
class __$ChatStateCopyWithImpl<$Res>
    implements _$ChatStateCopyWith<$Res> {
  __$ChatStateCopyWithImpl(this._self, this._then);

  final _ChatState _self;
  final $Res Function(_ChatState) _then;

/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? messages = null,Object? history = null,Object? hasMoreHistory = null,Object? isLoadingEarlier = null,Object? earlierError = freezed,Object? isSending = null,Object? connected = null,}) {
  return _then(_ChatState(
messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as HistoryStatus,hasMoreHistory: null == hasMoreHistory ? _self.hasMoreHistory : hasMoreHistory // ignore: cast_nullable_to_non_nullable
as bool,isLoadingEarlier: null == isLoadingEarlier ? _self.isLoadingEarlier : isLoadingEarlier // ignore: cast_nullable_to_non_nullable
as bool,earlierError: freezed == earlierError ? _self.earlierError : earlierError // ignore: cast_nullable_to_non_nullable
as Failure?,isSending: null == isSending ? _self.isSending : isSending // ignore: cast_nullable_to_non_nullable
as bool,connected: null == connected ? _self.connected : connected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
