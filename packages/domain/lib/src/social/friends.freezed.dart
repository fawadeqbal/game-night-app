// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'friends.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Person {

 String get userId; String get name; Relation get relation; int get gamesTogether;/// The friendship or request between them, when there is one.
 String? get friendshipId;/// When they became friends, or when the request was sent.
 DateTime? get since;
/// Create a copy of Person
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonCopyWith<Person> get copyWith => _$PersonCopyWithImpl<Person>(this as Person, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Person;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Person&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.relation, _this.relation) || other.relation == _this.relation)&&(identical(other.gamesTogether, _this.gamesTogether) || other.gamesTogether == _this.gamesTogether)&&(identical(other.friendshipId, _this.friendshipId) || other.friendshipId == _this.friendshipId)&&(identical(other.since, _this.since) || other.since == _this.since));
}


@override
int get hashCode {
  final _this = this as Person;
  return Object.hash(runtimeType,_this.userId,_this.name,_this.relation,_this.gamesTogether,_this.friendshipId,_this.since);
}

@override
String toString() {
  final _this = this as Person;
  return 'Person(userId: ${_this.userId}, name: ${_this.name}, relation: ${_this.relation}, gamesTogether: ${_this.gamesTogether}, friendshipId: ${_this.friendshipId}, since: ${_this.since})';
}


}

/// @nodoc
abstract mixin class $PersonCopyWith<$Res>  {
  factory $PersonCopyWith(Person value, $Res Function(Person) _then) = _$PersonCopyWithImpl;
@useResult
$Res call({
 String userId, String name, Relation relation, int gamesTogether, String? friendshipId, DateTime? since
});




}
/// @nodoc
class _$PersonCopyWithImpl<$Res>
    implements $PersonCopyWith<$Res> {
  _$PersonCopyWithImpl(this._self, this._then);

  final Person _self;
  final $Res Function(Person) _then;

/// Create a copy of Person
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? name = null,Object? relation = null,Object? gamesTogether = null,Object? friendshipId = freezed,Object? since = freezed,}) {
  return _then(Person(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,relation: null == relation ? _self.relation : relation // ignore: cast_nullable_to_non_nullable
as Relation,gamesTogether: null == gamesTogether ? _self.gamesTogether : gamesTogether // ignore: cast_nullable_to_non_nullable
as int,friendshipId: freezed == friendshipId ? _self.friendshipId : friendshipId // ignore: cast_nullable_to_non_nullable
as String?,since: freezed == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Person].
extension PersonPatterns on Person {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Person value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Person() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Person value)  $default,){
final _that = this;
switch (_that) {
case _Person():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Person value)?  $default,){
final _that = this;
switch (_that) {
case _Person() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String name,  Relation relation,  int gamesTogether,  String? friendshipId,  DateTime? since)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Person() when $default != null:
return $default(_that.userId,_that.name,_that.relation,_that.gamesTogether,_that.friendshipId,_that.since);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String name,  Relation relation,  int gamesTogether,  String? friendshipId,  DateTime? since)  $default,) {final _that = this;
switch (_that) {
case _Person():
return $default(_that.userId,_that.name,_that.relation,_that.gamesTogether,_that.friendshipId,_that.since);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String name,  Relation relation,  int gamesTogether,  String? friendshipId,  DateTime? since)?  $default,) {final _that = this;
switch (_that) {
case _Person() when $default != null:
return $default(_that.userId,_that.name,_that.relation,_that.gamesTogether,_that.friendshipId,_that.since);case _:
  return null;

}
}

}

/// @nodoc


class _Person implements Person {
  const _Person({required this.userId, required this.name, required this.relation, this.gamesTogether = 0, this.friendshipId, this.since});
  

@override final  String userId;
@override final  String name;
@override final  Relation relation;
@override@JsonKey() final  int gamesTogether;
/// The friendship or request between them, when there is one.
@override final  String? friendshipId;
/// When they became friends, or when the request was sent.
@override final  DateTime? since;

/// Create a copy of Person
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonCopyWith<_Person> get copyWith => __$PersonCopyWithImpl<_Person>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Person&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.relation, relation) || other.relation == relation)&&(identical(other.gamesTogether, gamesTogether) || other.gamesTogether == gamesTogether)&&(identical(other.friendshipId, friendshipId) || other.friendshipId == friendshipId)&&(identical(other.since, since) || other.since == since));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,name,relation,gamesTogether,friendshipId,since);
}

@override
String toString() {
    return 'Person(userId: $userId, name: $name, relation: $relation, gamesTogether: $gamesTogether, friendshipId: $friendshipId, since: $since)';
}


}

/// @nodoc
abstract mixin class _$PersonCopyWith<$Res> implements $PersonCopyWith<$Res> {
  factory _$PersonCopyWith(_Person value, $Res Function(_Person) _then) = __$PersonCopyWithImpl;
@override @useResult
$Res call({
 String userId, String name, Relation relation, int gamesTogether, String? friendshipId, DateTime? since
});




}
/// @nodoc
class __$PersonCopyWithImpl<$Res>
    implements _$PersonCopyWith<$Res> {
  __$PersonCopyWithImpl(this._self, this._then);

  final _Person _self;
  final $Res Function(_Person) _then;

/// Create a copy of Person
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? name = null,Object? relation = null,Object? gamesTogether = null,Object? friendshipId = freezed,Object? since = freezed,}) {
  return _then(_Person(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,relation: null == relation ? _self.relation : relation // ignore: cast_nullable_to_non_nullable
as Relation,gamesTogether: null == gamesTogether ? _self.gamesTogether : gamesTogether // ignore: cast_nullable_to_non_nullable
as int,friendshipId: freezed == friendshipId ? _self.friendshipId : friendshipId // ignore: cast_nullable_to_non_nullable
as String?,since: freezed == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$GameInvite {

 String get id; String get fromId; String get fromName; bool get isTournament; String get code; String get title; DateTime get at;/// Put away without answering.
 bool get dismissed;
/// Create a copy of GameInvite
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameInviteCopyWith<GameInvite> get copyWith => _$GameInviteCopyWithImpl<GameInvite>(this as GameInvite, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GameInvite;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameInvite&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fromId, _this.fromId) || other.fromId == _this.fromId)&&(identical(other.fromName, _this.fromName) || other.fromName == _this.fromName)&&(identical(other.isTournament, _this.isTournament) || other.isTournament == _this.isTournament)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.dismissed, _this.dismissed) || other.dismissed == _this.dismissed));
}


@override
int get hashCode {
  final _this = this as GameInvite;
  return Object.hash(runtimeType,_this.id,_this.fromId,_this.fromName,_this.isTournament,_this.code,_this.title,_this.at,_this.dismissed);
}

@override
String toString() {
  final _this = this as GameInvite;
  return 'GameInvite(id: ${_this.id}, fromId: ${_this.fromId}, fromName: ${_this.fromName}, isTournament: ${_this.isTournament}, code: ${_this.code}, title: ${_this.title}, at: ${_this.at}, dismissed: ${_this.dismissed})';
}


}

/// @nodoc
abstract mixin class $GameInviteCopyWith<$Res>  {
  factory $GameInviteCopyWith(GameInvite value, $Res Function(GameInvite) _then) = _$GameInviteCopyWithImpl;
@useResult
$Res call({
 String id, String fromId, String fromName, bool isTournament, String code, String title, DateTime at, bool dismissed
});




}
/// @nodoc
class _$GameInviteCopyWithImpl<$Res>
    implements $GameInviteCopyWith<$Res> {
  _$GameInviteCopyWithImpl(this._self, this._then);

  final GameInvite _self;
  final $Res Function(GameInvite) _then;

/// Create a copy of GameInvite
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fromId = null,Object? fromName = null,Object? isTournament = null,Object? code = null,Object? title = null,Object? at = null,Object? dismissed = null,}) {
  return _then(GameInvite(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,fromName: null == fromName ? _self.fromName : fromName // ignore: cast_nullable_to_non_nullable
as String,isTournament: null == isTournament ? _self.isTournament : isTournament // ignore: cast_nullable_to_non_nullable
as bool,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,dismissed: null == dismissed ? _self.dismissed : dismissed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GameInvite].
extension GameInvitePatterns on GameInvite {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameInvite value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameInvite() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameInvite value)  $default,){
final _that = this;
switch (_that) {
case _GameInvite():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameInvite value)?  $default,){
final _that = this;
switch (_that) {
case _GameInvite() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String fromId,  String fromName,  bool isTournament,  String code,  String title,  DateTime at,  bool dismissed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameInvite() when $default != null:
return $default(_that.id,_that.fromId,_that.fromName,_that.isTournament,_that.code,_that.title,_that.at,_that.dismissed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String fromId,  String fromName,  bool isTournament,  String code,  String title,  DateTime at,  bool dismissed)  $default,) {final _that = this;
switch (_that) {
case _GameInvite():
return $default(_that.id,_that.fromId,_that.fromName,_that.isTournament,_that.code,_that.title,_that.at,_that.dismissed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String fromId,  String fromName,  bool isTournament,  String code,  String title,  DateTime at,  bool dismissed)?  $default,) {final _that = this;
switch (_that) {
case _GameInvite() when $default != null:
return $default(_that.id,_that.fromId,_that.fromName,_that.isTournament,_that.code,_that.title,_that.at,_that.dismissed);case _:
  return null;

}
}

}

/// @nodoc


class _GameInvite implements GameInvite {
  const _GameInvite({required this.id, required this.fromId, required this.fromName, required this.isTournament, required this.code, required this.title, required this.at, required this.dismissed});
  

@override final  String id;
@override final  String fromId;
@override final  String fromName;
@override final  bool isTournament;
@override final  String code;
@override final  String title;
@override final  DateTime at;
/// Put away without answering.
@override final  bool dismissed;

/// Create a copy of GameInvite
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameInviteCopyWith<_GameInvite> get copyWith => __$GameInviteCopyWithImpl<_GameInvite>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameInvite&&(identical(other.id, id) || other.id == id)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.fromName, fromName) || other.fromName == fromName)&&(identical(other.isTournament, isTournament) || other.isTournament == isTournament)&&(identical(other.code, code) || other.code == code)&&(identical(other.title, title) || other.title == title)&&(identical(other.at, at) || other.at == at)&&(identical(other.dismissed, dismissed) || other.dismissed == dismissed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,fromId,fromName,isTournament,code,title,at,dismissed);
}

@override
String toString() {
    return 'GameInvite(id: $id, fromId: $fromId, fromName: $fromName, isTournament: $isTournament, code: $code, title: $title, at: $at, dismissed: $dismissed)';
}


}

/// @nodoc
abstract mixin class _$GameInviteCopyWith<$Res> implements $GameInviteCopyWith<$Res> {
  factory _$GameInviteCopyWith(_GameInvite value, $Res Function(_GameInvite) _then) = __$GameInviteCopyWithImpl;
@override @useResult
$Res call({
 String id, String fromId, String fromName, bool isTournament, String code, String title, DateTime at, bool dismissed
});




}
/// @nodoc
class __$GameInviteCopyWithImpl<$Res>
    implements _$GameInviteCopyWith<$Res> {
  __$GameInviteCopyWithImpl(this._self, this._then);

  final _GameInvite _self;
  final $Res Function(_GameInvite) _then;

/// Create a copy of GameInvite
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromId = null,Object? fromName = null,Object? isTournament = null,Object? code = null,Object? title = null,Object? at = null,Object? dismissed = null,}) {
  return _then(_GameInvite(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,fromName: null == fromName ? _self.fromName : fromName // ignore: cast_nullable_to_non_nullable
as String,isTournament: null == isTournament ? _self.isTournament : isTournament // ignore: cast_nullable_to_non_nullable
as bool,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,dismissed: null == dismissed ? _self.dismissed : dismissed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$LiveGame {

 String get roomId; String get code; String get roomName; GameKind get game; RoomKind get kind; List<RoomPlayer> get players; Set<String> get friendIds; DateTime? get startedAt;
/// Create a copy of LiveGame
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveGameCopyWith<LiveGame> get copyWith => _$LiveGameCopyWithImpl<LiveGame>(this as LiveGame, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LiveGame;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveGame&&(identical(other.roomId, _this.roomId) || other.roomId == _this.roomId)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.roomName, _this.roomName) || other.roomName == _this.roomName)&&(identical(other.game, _this.game) || other.game == _this.game)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&const DeepCollectionEquality().equals(other.players, _this.players)&&const DeepCollectionEquality().equals(other.friendIds, _this.friendIds)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt));
}


@override
int get hashCode {
  final _this = this as LiveGame;
  return Object.hash(runtimeType,_this.roomId,_this.code,_this.roomName,_this.game,_this.kind,const DeepCollectionEquality().hash(_this.players),const DeepCollectionEquality().hash(_this.friendIds),_this.startedAt);
}

@override
String toString() {
  final _this = this as LiveGame;
  return 'LiveGame(roomId: ${_this.roomId}, code: ${_this.code}, roomName: ${_this.roomName}, game: ${_this.game}, kind: ${_this.kind}, players: ${_this.players}, friendIds: ${_this.friendIds}, startedAt: ${_this.startedAt})';
}


}

/// @nodoc
abstract mixin class $LiveGameCopyWith<$Res>  {
  factory $LiveGameCopyWith(LiveGame value, $Res Function(LiveGame) _then) = _$LiveGameCopyWithImpl;
@useResult
$Res call({
 String roomId, String code, String roomName, GameKind game, RoomKind kind, List<RoomPlayer> players, Set<String> friendIds, DateTime? startedAt
});




}
/// @nodoc
class _$LiveGameCopyWithImpl<$Res>
    implements $LiveGameCopyWith<$Res> {
  _$LiveGameCopyWithImpl(this._self, this._then);

  final LiveGame _self;
  final $Res Function(LiveGame) _then;

/// Create a copy of LiveGame
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roomId = null,Object? code = null,Object? roomName = null,Object? game = null,Object? kind = null,Object? players = null,Object? friendIds = null,Object? startedAt = freezed,}) {
  return _then(LiveGame(
roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,roomName: null == roomName ? _self.roomName : roomName // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoomKind,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as List<RoomPlayer>,friendIds: null == friendIds ? _self.friendIds : friendIds // ignore: cast_nullable_to_non_nullable
as Set<String>,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveGame].
extension LiveGamePatterns on LiveGame {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveGame value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveGame() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveGame value)  $default,){
final _that = this;
switch (_that) {
case _LiveGame():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveGame value)?  $default,){
final _that = this;
switch (_that) {
case _LiveGame() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String roomId,  String code,  String roomName,  GameKind game,  RoomKind kind,  List<RoomPlayer> players,  Set<String> friendIds,  DateTime? startedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveGame() when $default != null:
return $default(_that.roomId,_that.code,_that.roomName,_that.game,_that.kind,_that.players,_that.friendIds,_that.startedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String roomId,  String code,  String roomName,  GameKind game,  RoomKind kind,  List<RoomPlayer> players,  Set<String> friendIds,  DateTime? startedAt)  $default,) {final _that = this;
switch (_that) {
case _LiveGame():
return $default(_that.roomId,_that.code,_that.roomName,_that.game,_that.kind,_that.players,_that.friendIds,_that.startedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String roomId,  String code,  String roomName,  GameKind game,  RoomKind kind,  List<RoomPlayer> players,  Set<String> friendIds,  DateTime? startedAt)?  $default,) {final _that = this;
switch (_that) {
case _LiveGame() when $default != null:
return $default(_that.roomId,_that.code,_that.roomName,_that.game,_that.kind,_that.players,_that.friendIds,_that.startedAt);case _:
  return null;

}
}

}

/// @nodoc


class _LiveGame implements LiveGame {
  const _LiveGame({required this.roomId, required this.code, required this.roomName, required this.game, required this.kind, required  List<RoomPlayer> players, required  Set<String> friendIds, this.startedAt}): _players = players,_friendIds = friendIds;
  

@override final  String roomId;
@override final  String code;
@override final  String roomName;
@override final  GameKind game;
@override final  RoomKind kind;
 final  List<RoomPlayer> _players;
@override List<RoomPlayer> get players {
  if (_players is EqualUnmodifiableListView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_players);
}

 final  Set<String> _friendIds;
@override Set<String> get friendIds {
  if (_friendIds is EqualUnmodifiableSetView) return _friendIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_friendIds);
}

@override final  DateTime? startedAt;

/// Create a copy of LiveGame
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveGameCopyWith<_LiveGame> get copyWith => __$LiveGameCopyWithImpl<_LiveGame>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveGame&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.code, code) || other.code == code)&&(identical(other.roomName, roomName) || other.roomName == roomName)&&(identical(other.game, game) || other.game == game)&&(identical(other.kind, kind) || other.kind == kind)&&const DeepCollectionEquality().equals(other.players, _players)&&const DeepCollectionEquality().equals(other.friendIds, _friendIds)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,roomId,code,roomName,game,kind,const DeepCollectionEquality().hash(_players),const DeepCollectionEquality().hash(_friendIds),startedAt);
}

@override
String toString() {
    return 'LiveGame(roomId: $roomId, code: $code, roomName: $roomName, game: $game, kind: $kind, players: $players, friendIds: $friendIds, startedAt: $startedAt)';
}


}

/// @nodoc
abstract mixin class _$LiveGameCopyWith<$Res> implements $LiveGameCopyWith<$Res> {
  factory _$LiveGameCopyWith(_LiveGame value, $Res Function(_LiveGame) _then) = __$LiveGameCopyWithImpl;
@override @useResult
$Res call({
 String roomId, String code, String roomName, GameKind game, RoomKind kind, List<RoomPlayer> players, Set<String> friendIds, DateTime? startedAt
});




}
/// @nodoc
class __$LiveGameCopyWithImpl<$Res>
    implements _$LiveGameCopyWith<$Res> {
  __$LiveGameCopyWithImpl(this._self, this._then);

  final _LiveGame _self;
  final $Res Function(_LiveGame) _then;

/// Create a copy of LiveGame
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roomId = null,Object? code = null,Object? roomName = null,Object? game = null,Object? kind = null,Object? players = null,Object? friendIds = null,Object? startedAt = freezed,}) {
  return _then(_LiveGame(
roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,roomName: null == roomName ? _self.roomName : roomName // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoomKind,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as List<RoomPlayer>,friendIds: null == friendIds ? _self._friendIds : friendIds // ignore: cast_nullable_to_non_nullable
as Set<String>,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
