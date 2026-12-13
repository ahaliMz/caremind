// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'memory.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Memory {

/// Null for a memory recorded offline that has not synced yet.
 int? get id; String get text; MemoryCategory? get category;/// The photo (base64), when the list was loaded with photos.
 String? get photo; int? get elderlyId; String get elderlyName; bool get byCaregiver;
/// Create a copy of Memory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemoryCopyWith<Memory> get copyWith => _$MemoryCopyWithImpl<Memory>(this as Memory, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Memory&&(identical(other.id, id) || other.id == id)&&(identical(other.text, text) || other.text == text)&&(identical(other.category, category) || other.category == category)&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.elderlyName, elderlyName) || other.elderlyName == elderlyName)&&(identical(other.byCaregiver, byCaregiver) || other.byCaregiver == byCaregiver));
}


@override
int get hashCode => Object.hash(runtimeType,id,text,category,photo,elderlyId,elderlyName,byCaregiver);

@override
String toString() {
  return 'Memory(id: $id, text: $text, category: $category, photo: $photo, elderlyId: $elderlyId, elderlyName: $elderlyName, byCaregiver: $byCaregiver)';
}


}

/// @nodoc
abstract mixin class $MemoryCopyWith<$Res>  {
  factory $MemoryCopyWith(Memory value, $Res Function(Memory) _then) = _$MemoryCopyWithImpl;
@useResult
$Res call({
 int? id, String text, MemoryCategory? category, String? photo, int? elderlyId, String elderlyName, bool byCaregiver
});




}
/// @nodoc
class _$MemoryCopyWithImpl<$Res>
    implements $MemoryCopyWith<$Res> {
  _$MemoryCopyWithImpl(this._self, this._then);

  final Memory _self;
  final $Res Function(Memory) _then;

/// Create a copy of Memory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? text = null,Object? category = freezed,Object? photo = freezed,Object? elderlyId = freezed,Object? elderlyName = null,Object? byCaregiver = null,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as MemoryCategory?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String?,elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,elderlyName: null == elderlyName ? _self.elderlyName : elderlyName // ignore: cast_nullable_to_non_nullable
as String,byCaregiver: null == byCaregiver ? _self.byCaregiver : byCaregiver // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Memory].
extension MemoryPatterns on Memory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Memory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Memory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Memory value)  $default,){
final _that = this;
switch (_that) {
case _Memory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Memory value)?  $default,){
final _that = this;
switch (_that) {
case _Memory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String text,  MemoryCategory? category,  String? photo,  int? elderlyId,  String elderlyName,  bool byCaregiver)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Memory() when $default != null:
return $default(_that.id,_that.text,_that.category,_that.photo,_that.elderlyId,_that.elderlyName,_that.byCaregiver);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String text,  MemoryCategory? category,  String? photo,  int? elderlyId,  String elderlyName,  bool byCaregiver)  $default,) {final _that = this;
switch (_that) {
case _Memory():
return $default(_that.id,_that.text,_that.category,_that.photo,_that.elderlyId,_that.elderlyName,_that.byCaregiver);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String text,  MemoryCategory? category,  String? photo,  int? elderlyId,  String elderlyName,  bool byCaregiver)?  $default,) {final _that = this;
switch (_that) {
case _Memory() when $default != null:
return $default(_that.id,_that.text,_that.category,_that.photo,_that.elderlyId,_that.elderlyName,_that.byCaregiver);case _:
  return null;

}
}

}

/// @nodoc


class _Memory extends Memory {
  const _Memory({this.id, required this.text, this.category, this.photo, this.elderlyId, this.elderlyName = '', this.byCaregiver = false}): super._();
  

/// Null for a memory recorded offline that has not synced yet.
@override final  int? id;
@override final  String text;
@override final  MemoryCategory? category;
/// The photo (base64), when the list was loaded with photos.
@override final  String? photo;
@override final  int? elderlyId;
@override@JsonKey() final  String elderlyName;
@override@JsonKey() final  bool byCaregiver;

/// Create a copy of Memory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemoryCopyWith<_Memory> get copyWith => __$MemoryCopyWithImpl<_Memory>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Memory&&(identical(other.id, id) || other.id == id)&&(identical(other.text, text) || other.text == text)&&(identical(other.category, category) || other.category == category)&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.elderlyName, elderlyName) || other.elderlyName == elderlyName)&&(identical(other.byCaregiver, byCaregiver) || other.byCaregiver == byCaregiver));
}


@override
int get hashCode => Object.hash(runtimeType,id,text,category,photo,elderlyId,elderlyName,byCaregiver);

@override
String toString() {
  return 'Memory(id: $id, text: $text, category: $category, photo: $photo, elderlyId: $elderlyId, elderlyName: $elderlyName, byCaregiver: $byCaregiver)';
}


}

/// @nodoc
abstract mixin class _$MemoryCopyWith<$Res> implements $MemoryCopyWith<$Res> {
  factory _$MemoryCopyWith(_Memory value, $Res Function(_Memory) _then) = __$MemoryCopyWithImpl;
@override @useResult
$Res call({
 int? id, String text, MemoryCategory? category, String? photo, int? elderlyId, String elderlyName, bool byCaregiver
});




}
/// @nodoc
class __$MemoryCopyWithImpl<$Res>
    implements _$MemoryCopyWith<$Res> {
  __$MemoryCopyWithImpl(this._self, this._then);

  final _Memory _self;
  final $Res Function(_Memory) _then;

/// Create a copy of Memory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? text = null,Object? category = freezed,Object? photo = freezed,Object? elderlyId = freezed,Object? elderlyName = null,Object? byCaregiver = null,}) {
  return _then(_Memory(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as MemoryCategory?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String?,elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,elderlyName: null == elderlyName ? _self.elderlyName : elderlyName // ignore: cast_nullable_to_non_nullable
as String,byCaregiver: null == byCaregiver ? _self.byCaregiver : byCaregiver // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$MemoryPage {

 List<Memory> get items; bool get hasMore; bool get fromCache;
/// Create a copy of MemoryPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemoryPageCopyWith<MemoryPage> get copyWith => _$MemoryPageCopyWithImpl<MemoryPage>(this as MemoryPage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemoryPage&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.fromCache, fromCache) || other.fromCache == fromCache));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),hasMore,fromCache);

@override
String toString() {
  return 'MemoryPage(items: $items, hasMore: $hasMore, fromCache: $fromCache)';
}


}

/// @nodoc
abstract mixin class $MemoryPageCopyWith<$Res>  {
  factory $MemoryPageCopyWith(MemoryPage value, $Res Function(MemoryPage) _then) = _$MemoryPageCopyWithImpl;
@useResult
$Res call({
 List<Memory> items, bool hasMore, bool fromCache
});




}
/// @nodoc
class _$MemoryPageCopyWithImpl<$Res>
    implements $MemoryPageCopyWith<$Res> {
  _$MemoryPageCopyWithImpl(this._self, this._then);

  final MemoryPage _self;
  final $Res Function(MemoryPage) _then;

/// Create a copy of MemoryPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? hasMore = null,Object? fromCache = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Memory>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,fromCache: null == fromCache ? _self.fromCache : fromCache // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MemoryPage].
extension MemoryPagePatterns on MemoryPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemoryPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemoryPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemoryPage value)  $default,){
final _that = this;
switch (_that) {
case _MemoryPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemoryPage value)?  $default,){
final _that = this;
switch (_that) {
case _MemoryPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Memory> items,  bool hasMore,  bool fromCache)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemoryPage() when $default != null:
return $default(_that.items,_that.hasMore,_that.fromCache);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Memory> items,  bool hasMore,  bool fromCache)  $default,) {final _that = this;
switch (_that) {
case _MemoryPage():
return $default(_that.items,_that.hasMore,_that.fromCache);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Memory> items,  bool hasMore,  bool fromCache)?  $default,) {final _that = this;
switch (_that) {
case _MemoryPage() when $default != null:
return $default(_that.items,_that.hasMore,_that.fromCache);case _:
  return null;

}
}

}

/// @nodoc


class _MemoryPage implements MemoryPage {
  const _MemoryPage({required final  List<Memory> items, required this.hasMore, this.fromCache = false}): _items = items;
  

 final  List<Memory> _items;
@override List<Memory> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  bool hasMore;
@override@JsonKey() final  bool fromCache;

/// Create a copy of MemoryPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemoryPageCopyWith<_MemoryPage> get copyWith => __$MemoryPageCopyWithImpl<_MemoryPage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemoryPage&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.fromCache, fromCache) || other.fromCache == fromCache));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),hasMore,fromCache);

@override
String toString() {
  return 'MemoryPage(items: $items, hasMore: $hasMore, fromCache: $fromCache)';
}


}

/// @nodoc
abstract mixin class _$MemoryPageCopyWith<$Res> implements $MemoryPageCopyWith<$Res> {
  factory _$MemoryPageCopyWith(_MemoryPage value, $Res Function(_MemoryPage) _then) = __$MemoryPageCopyWithImpl;
@override @useResult
$Res call({
 List<Memory> items, bool hasMore, bool fromCache
});




}
/// @nodoc
class __$MemoryPageCopyWithImpl<$Res>
    implements _$MemoryPageCopyWith<$Res> {
  __$MemoryPageCopyWithImpl(this._self, this._then);

  final _MemoryPage _self;
  final $Res Function(_MemoryPage) _then;

/// Create a copy of MemoryPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? hasMore = null,Object? fromCache = null,}) {
  return _then(_MemoryPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Memory>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,fromCache: null == fromCache ? _self.fromCache : fromCache // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$MemoryDraft {

/// For one person; null for the whole family (caregiver) or oneself.
 int? get elderlyId; String get text;/// Null: let the AI decide.
 MemoryCategory? get category; String? get photo;
/// Create a copy of MemoryDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemoryDraftCopyWith<MemoryDraft> get copyWith => _$MemoryDraftCopyWithImpl<MemoryDraft>(this as MemoryDraft, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemoryDraft&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.text, text) || other.text == text)&&(identical(other.category, category) || other.category == category)&&(identical(other.photo, photo) || other.photo == photo));
}


@override
int get hashCode => Object.hash(runtimeType,elderlyId,text,category,photo);

@override
String toString() {
  return 'MemoryDraft(elderlyId: $elderlyId, text: $text, category: $category, photo: $photo)';
}


}

/// @nodoc
abstract mixin class $MemoryDraftCopyWith<$Res>  {
  factory $MemoryDraftCopyWith(MemoryDraft value, $Res Function(MemoryDraft) _then) = _$MemoryDraftCopyWithImpl;
@useResult
$Res call({
 int? elderlyId, String text, MemoryCategory? category, String? photo
});




}
/// @nodoc
class _$MemoryDraftCopyWithImpl<$Res>
    implements $MemoryDraftCopyWith<$Res> {
  _$MemoryDraftCopyWithImpl(this._self, this._then);

  final MemoryDraft _self;
  final $Res Function(MemoryDraft) _then;

/// Create a copy of MemoryDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? elderlyId = freezed,Object? text = null,Object? category = freezed,Object? photo = freezed,}) {
  return _then(_self.copyWith(
elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as MemoryCategory?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MemoryDraft].
extension MemoryDraftPatterns on MemoryDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemoryDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemoryDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemoryDraft value)  $default,){
final _that = this;
switch (_that) {
case _MemoryDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemoryDraft value)?  $default,){
final _that = this;
switch (_that) {
case _MemoryDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? elderlyId,  String text,  MemoryCategory? category,  String? photo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemoryDraft() when $default != null:
return $default(_that.elderlyId,_that.text,_that.category,_that.photo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? elderlyId,  String text,  MemoryCategory? category,  String? photo)  $default,) {final _that = this;
switch (_that) {
case _MemoryDraft():
return $default(_that.elderlyId,_that.text,_that.category,_that.photo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? elderlyId,  String text,  MemoryCategory? category,  String? photo)?  $default,) {final _that = this;
switch (_that) {
case _MemoryDraft() when $default != null:
return $default(_that.elderlyId,_that.text,_that.category,_that.photo);case _:
  return null;

}
}

}

/// @nodoc


class _MemoryDraft extends MemoryDraft {
  const _MemoryDraft({this.elderlyId, this.text = '', this.category, this.photo}): super._();
  

/// For one person; null for the whole family (caregiver) or oneself.
@override final  int? elderlyId;
@override@JsonKey() final  String text;
/// Null: let the AI decide.
@override final  MemoryCategory? category;
@override final  String? photo;

/// Create a copy of MemoryDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemoryDraftCopyWith<_MemoryDraft> get copyWith => __$MemoryDraftCopyWithImpl<_MemoryDraft>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemoryDraft&&(identical(other.elderlyId, elderlyId) || other.elderlyId == elderlyId)&&(identical(other.text, text) || other.text == text)&&(identical(other.category, category) || other.category == category)&&(identical(other.photo, photo) || other.photo == photo));
}


@override
int get hashCode => Object.hash(runtimeType,elderlyId,text,category,photo);

@override
String toString() {
  return 'MemoryDraft(elderlyId: $elderlyId, text: $text, category: $category, photo: $photo)';
}


}

/// @nodoc
abstract mixin class _$MemoryDraftCopyWith<$Res> implements $MemoryDraftCopyWith<$Res> {
  factory _$MemoryDraftCopyWith(_MemoryDraft value, $Res Function(_MemoryDraft) _then) = __$MemoryDraftCopyWithImpl;
@override @useResult
$Res call({
 int? elderlyId, String text, MemoryCategory? category, String? photo
});




}
/// @nodoc
class __$MemoryDraftCopyWithImpl<$Res>
    implements _$MemoryDraftCopyWith<$Res> {
  __$MemoryDraftCopyWithImpl(this._self, this._then);

  final _MemoryDraft _self;
  final $Res Function(_MemoryDraft) _then;

/// Create a copy of MemoryDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? elderlyId = freezed,Object? text = null,Object? category = freezed,Object? photo = freezed,}) {
  return _then(_MemoryDraft(
elderlyId: freezed == elderlyId ? _self.elderlyId : elderlyId // ignore: cast_nullable_to_non_nullable
as int?,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as MemoryCategory?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
