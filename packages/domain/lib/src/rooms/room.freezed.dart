// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'room.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Room {

 String get id; String get code; GameKind get game; String get name; String get hostId; GameRules get rules; RoomStatus get status; RoomKind get kind;/// Which game this is in the room: 1 for the first, more after a rematch.
 int get round; int get maxPlayers; DateTime get updatedAt;/// Whose turn it is, while playing.
 int? get turnSeat;/// When the turn runs out, on the server's clock.
 DateTime? get turnDeadline;/// Set while the server waits for every player's board to load.
 DateTime? get loadUntil;/// The tournament match this room is for.
 String? get matchId;/// What everyone puts in, and what is in the pot now.
 int get stake; int get pot; bool get isPublic;/// The game's own state. Only that game's engine reads it.
 Map<String, Object?> get state;
/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomCopyWith<Room> get copyWith => _$RoomCopyWithImpl<Room>(this as Room, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Room;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Room&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.game, _this.game) || other.game == _this.game)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.rules, _this.rules) || other.rules == _this.rules)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.round, _this.round) || other.round == _this.round)&&(identical(other.maxPlayers, _this.maxPlayers) || other.maxPlayers == _this.maxPlayers)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.turnSeat, _this.turnSeat) || other.turnSeat == _this.turnSeat)&&(identical(other.turnDeadline, _this.turnDeadline) || other.turnDeadline == _this.turnDeadline)&&(identical(other.loadUntil, _this.loadUntil) || other.loadUntil == _this.loadUntil)&&(identical(other.matchId, _this.matchId) || other.matchId == _this.matchId)&&(identical(other.stake, _this.stake) || other.stake == _this.stake)&&(identical(other.pot, _this.pot) || other.pot == _this.pot)&&(identical(other.isPublic, _this.isPublic) || other.isPublic == _this.isPublic)&&const DeepCollectionEquality().equals(other.state, _this.state));
}


@override
int get hashCode {
  final _this = this as Room;
  return Object.hashAll([runtimeType,_this.id,_this.code,_this.game,_this.name,_this.hostId,_this.rules,_this.status,_this.kind,_this.round,_this.maxPlayers,_this.updatedAt,_this.turnSeat,_this.turnDeadline,_this.loadUntil,_this.matchId,_this.stake,_this.pot,_this.isPublic,const DeepCollectionEquality().hash(_this.state)]);
}

@override
String toString() {
  final _this = this as Room;
  return 'Room(id: ${_this.id}, code: ${_this.code}, game: ${_this.game}, name: ${_this.name}, hostId: ${_this.hostId}, rules: ${_this.rules}, status: ${_this.status}, kind: ${_this.kind}, round: ${_this.round}, maxPlayers: ${_this.maxPlayers}, updatedAt: ${_this.updatedAt}, turnSeat: ${_this.turnSeat}, turnDeadline: ${_this.turnDeadline}, loadUntil: ${_this.loadUntil}, matchId: ${_this.matchId}, stake: ${_this.stake}, pot: ${_this.pot}, isPublic: ${_this.isPublic}, state: ${_this.state})';
}


}

/// @nodoc
abstract mixin class $RoomCopyWith<$Res>  {
  factory $RoomCopyWith(Room value, $Res Function(Room) _then) = _$RoomCopyWithImpl;
@useResult
$Res call({
 String id, String code, GameKind game, String name, String hostId, GameRules rules, RoomStatus status, RoomKind kind, int round, int maxPlayers, DateTime updatedAt, int? turnSeat, DateTime? turnDeadline, DateTime? loadUntil, String? matchId, int stake, int pot, bool isPublic, Map<String, Object?> state
});


$GameRulesCopyWith<$Res> get rules;

}
/// @nodoc
class _$RoomCopyWithImpl<$Res>
    implements $RoomCopyWith<$Res> {
  _$RoomCopyWithImpl(this._self, this._then);

  final Room _self;
  final $Res Function(Room) _then;

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? game = null,Object? name = null,Object? hostId = null,Object? rules = null,Object? status = null,Object? kind = null,Object? round = null,Object? maxPlayers = null,Object? updatedAt = null,Object? turnSeat = freezed,Object? turnDeadline = freezed,Object? loadUntil = freezed,Object? matchId = freezed,Object? stake = null,Object? pot = null,Object? isPublic = null,Object? state = null,}) {
  return _then(Room(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as GameRules,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RoomStatus,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoomKind,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,turnSeat: freezed == turnSeat ? _self.turnSeat : turnSeat // ignore: cast_nullable_to_non_nullable
as int?,turnDeadline: freezed == turnDeadline ? _self.turnDeadline : turnDeadline // ignore: cast_nullable_to_non_nullable
as DateTime?,loadUntil: freezed == loadUntil ? _self.loadUntil : loadUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,matchId: freezed == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String?,stake: null == stake ? _self.stake : stake // ignore: cast_nullable_to_non_nullable
as int,pot: null == pot ? _self.pot : pot // ignore: cast_nullable_to_non_nullable
as int,isPublic: null == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get rules {
  
  return $GameRulesCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}
}


/// Adds pattern-matching-related methods to [Room].
extension RoomPatterns on Room {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Room value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Room() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Room value)  $default,){
final _that = this;
switch (_that) {
case _Room():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Room value)?  $default,){
final _that = this;
switch (_that) {
case _Room() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code,  GameKind game,  String name,  String hostId,  GameRules rules,  RoomStatus status,  RoomKind kind,  int round,  int maxPlayers,  DateTime updatedAt,  int? turnSeat,  DateTime? turnDeadline,  DateTime? loadUntil,  String? matchId,  int stake,  int pot,  bool isPublic,  Map<String, Object?> state)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Room() when $default != null:
return $default(_that.id,_that.code,_that.game,_that.name,_that.hostId,_that.rules,_that.status,_that.kind,_that.round,_that.maxPlayers,_that.updatedAt,_that.turnSeat,_that.turnDeadline,_that.loadUntil,_that.matchId,_that.stake,_that.pot,_that.isPublic,_that.state);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code,  GameKind game,  String name,  String hostId,  GameRules rules,  RoomStatus status,  RoomKind kind,  int round,  int maxPlayers,  DateTime updatedAt,  int? turnSeat,  DateTime? turnDeadline,  DateTime? loadUntil,  String? matchId,  int stake,  int pot,  bool isPublic,  Map<String, Object?> state)  $default,) {final _that = this;
switch (_that) {
case _Room():
return $default(_that.id,_that.code,_that.game,_that.name,_that.hostId,_that.rules,_that.status,_that.kind,_that.round,_that.maxPlayers,_that.updatedAt,_that.turnSeat,_that.turnDeadline,_that.loadUntil,_that.matchId,_that.stake,_that.pot,_that.isPublic,_that.state);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code,  GameKind game,  String name,  String hostId,  GameRules rules,  RoomStatus status,  RoomKind kind,  int round,  int maxPlayers,  DateTime updatedAt,  int? turnSeat,  DateTime? turnDeadline,  DateTime? loadUntil,  String? matchId,  int stake,  int pot,  bool isPublic,  Map<String, Object?> state)?  $default,) {final _that = this;
switch (_that) {
case _Room() when $default != null:
return $default(_that.id,_that.code,_that.game,_that.name,_that.hostId,_that.rules,_that.status,_that.kind,_that.round,_that.maxPlayers,_that.updatedAt,_that.turnSeat,_that.turnDeadline,_that.loadUntil,_that.matchId,_that.stake,_that.pot,_that.isPublic,_that.state);case _:
  return null;

}
}

}

/// @nodoc


class _Room extends Room {
  const _Room({required this.id, required this.code, required this.game, required this.name, required this.hostId, required this.rules, required this.status, required this.kind, required this.round, required this.maxPlayers, required this.updatedAt, this.turnSeat, this.turnDeadline, this.loadUntil, this.matchId, this.stake = 0, this.pot = 0, this.isPublic = false,  Map<String, Object?> state = const <String, Object?>{}}): _state = state,super._();
  

@override final  String id;
@override final  String code;
@override final  GameKind game;
@override final  String name;
@override final  String hostId;
@override final  GameRules rules;
@override final  RoomStatus status;
@override final  RoomKind kind;
/// Which game this is in the room: 1 for the first, more after a rematch.
@override final  int round;
@override final  int maxPlayers;
@override final  DateTime updatedAt;
/// Whose turn it is, while playing.
@override final  int? turnSeat;
/// When the turn runs out, on the server's clock.
@override final  DateTime? turnDeadline;
/// Set while the server waits for every player's board to load.
@override final  DateTime? loadUntil;
/// The tournament match this room is for.
@override final  String? matchId;
/// What everyone puts in, and what is in the pot now.
@override@JsonKey() final  int stake;
@override@JsonKey() final  int pot;
@override@JsonKey() final  bool isPublic;
/// The game's own state. Only that game's engine reads it.
 final  Map<String, Object?> _state;
/// The game's own state. Only that game's engine reads it.
@override@JsonKey() Map<String, Object?> get state {
  if (_state is EqualUnmodifiableMapView) return _state;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_state);
}


/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomCopyWith<_Room> get copyWith => __$RoomCopyWithImpl<_Room>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Room&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.game, game) || other.game == game)&&(identical(other.name, name) || other.name == name)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.rules, rules) || other.rules == rules)&&(identical(other.status, status) || other.status == status)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.round, round) || other.round == round)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.turnSeat, turnSeat) || other.turnSeat == turnSeat)&&(identical(other.turnDeadline, turnDeadline) || other.turnDeadline == turnDeadline)&&(identical(other.loadUntil, loadUntil) || other.loadUntil == loadUntil)&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.stake, stake) || other.stake == stake)&&(identical(other.pot, pot) || other.pot == pot)&&(identical(other.isPublic, isPublic) || other.isPublic == isPublic)&&const DeepCollectionEquality().equals(other.state, _state));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,code,game,name,hostId,rules,status,kind,round,maxPlayers,updatedAt,turnSeat,turnDeadline,loadUntil,matchId,stake,pot,isPublic,const DeepCollectionEquality().hash(_state)]);
}

@override
String toString() {
    return 'Room(id: $id, code: $code, game: $game, name: $name, hostId: $hostId, rules: $rules, status: $status, kind: $kind, round: $round, maxPlayers: $maxPlayers, updatedAt: $updatedAt, turnSeat: $turnSeat, turnDeadline: $turnDeadline, loadUntil: $loadUntil, matchId: $matchId, stake: $stake, pot: $pot, isPublic: $isPublic, state: $state)';
}


}

/// @nodoc
abstract mixin class _$RoomCopyWith<$Res> implements $RoomCopyWith<$Res> {
  factory _$RoomCopyWith(_Room value, $Res Function(_Room) _then) = __$RoomCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, GameKind game, String name, String hostId, GameRules rules, RoomStatus status, RoomKind kind, int round, int maxPlayers, DateTime updatedAt, int? turnSeat, DateTime? turnDeadline, DateTime? loadUntil, String? matchId, int stake, int pot, bool isPublic, Map<String, Object?> state
});


@override $GameRulesCopyWith<$Res> get rules;

}
/// @nodoc
class __$RoomCopyWithImpl<$Res>
    implements _$RoomCopyWith<$Res> {
  __$RoomCopyWithImpl(this._self, this._then);

  final _Room _self;
  final $Res Function(_Room) _then;

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? game = null,Object? name = null,Object? hostId = null,Object? rules = null,Object? status = null,Object? kind = null,Object? round = null,Object? maxPlayers = null,Object? updatedAt = null,Object? turnSeat = freezed,Object? turnDeadline = freezed,Object? loadUntil = freezed,Object? matchId = freezed,Object? stake = null,Object? pot = null,Object? isPublic = null,Object? state = null,}) {
  return _then(_Room(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as GameRules,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RoomStatus,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoomKind,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,turnSeat: freezed == turnSeat ? _self.turnSeat : turnSeat // ignore: cast_nullable_to_non_nullable
as int?,turnDeadline: freezed == turnDeadline ? _self.turnDeadline : turnDeadline // ignore: cast_nullable_to_non_nullable
as DateTime?,loadUntil: freezed == loadUntil ? _self.loadUntil : loadUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,matchId: freezed == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String?,stake: null == stake ? _self.stake : stake // ignore: cast_nullable_to_non_nullable
as int,pot: null == pot ? _self.pot : pot // ignore: cast_nullable_to_non_nullable
as int,isPublic: null == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool,state: null == state ? _self._state : state // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get rules {
  
  return $GameRulesCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}
}

/// @nodoc
mixin _$RoomPlayer {

 String get userId; String get name; int get seat; int get score;/// Left or was removed during the game.
 bool get forfeited;/// Turns in a row played for them because time ran out.
 int get missedTurns; DateTime? get seenAt;/// The game's own notes about this player, such as their rolls.
 Map<String, Object?> get state;
/// Create a copy of RoomPlayer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomPlayerCopyWith<RoomPlayer> get copyWith => _$RoomPlayerCopyWithImpl<RoomPlayer>(this as RoomPlayer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoomPlayer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomPlayer&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.seat, _this.seat) || other.seat == _this.seat)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.forfeited, _this.forfeited) || other.forfeited == _this.forfeited)&&(identical(other.missedTurns, _this.missedTurns) || other.missedTurns == _this.missedTurns)&&(identical(other.seenAt, _this.seenAt) || other.seenAt == _this.seenAt)&&const DeepCollectionEquality().equals(other.state, _this.state));
}


@override
int get hashCode {
  final _this = this as RoomPlayer;
  return Object.hash(runtimeType,_this.userId,_this.name,_this.seat,_this.score,_this.forfeited,_this.missedTurns,_this.seenAt,const DeepCollectionEquality().hash(_this.state));
}

@override
String toString() {
  final _this = this as RoomPlayer;
  return 'RoomPlayer(userId: ${_this.userId}, name: ${_this.name}, seat: ${_this.seat}, score: ${_this.score}, forfeited: ${_this.forfeited}, missedTurns: ${_this.missedTurns}, seenAt: ${_this.seenAt}, state: ${_this.state})';
}


}

/// @nodoc
abstract mixin class $RoomPlayerCopyWith<$Res>  {
  factory $RoomPlayerCopyWith(RoomPlayer value, $Res Function(RoomPlayer) _then) = _$RoomPlayerCopyWithImpl;
@useResult
$Res call({
 String userId, String name, int seat, int score, bool forfeited, int missedTurns, DateTime? seenAt, Map<String, Object?> state
});




}
/// @nodoc
class _$RoomPlayerCopyWithImpl<$Res>
    implements $RoomPlayerCopyWith<$Res> {
  _$RoomPlayerCopyWithImpl(this._self, this._then);

  final RoomPlayer _self;
  final $Res Function(RoomPlayer) _then;

/// Create a copy of RoomPlayer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? name = null,Object? seat = null,Object? score = null,Object? forfeited = null,Object? missedTurns = null,Object? seenAt = freezed,Object? state = null,}) {
  return _then(RoomPlayer(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,seat: null == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,forfeited: null == forfeited ? _self.forfeited : forfeited // ignore: cast_nullable_to_non_nullable
as bool,missedTurns: null == missedTurns ? _self.missedTurns : missedTurns // ignore: cast_nullable_to_non_nullable
as int,seenAt: freezed == seenAt ? _self.seenAt : seenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [RoomPlayer].
extension RoomPlayerPatterns on RoomPlayer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomPlayer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomPlayer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomPlayer value)  $default,){
final _that = this;
switch (_that) {
case _RoomPlayer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomPlayer value)?  $default,){
final _that = this;
switch (_that) {
case _RoomPlayer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String name,  int seat,  int score,  bool forfeited,  int missedTurns,  DateTime? seenAt,  Map<String, Object?> state)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomPlayer() when $default != null:
return $default(_that.userId,_that.name,_that.seat,_that.score,_that.forfeited,_that.missedTurns,_that.seenAt,_that.state);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String name,  int seat,  int score,  bool forfeited,  int missedTurns,  DateTime? seenAt,  Map<String, Object?> state)  $default,) {final _that = this;
switch (_that) {
case _RoomPlayer():
return $default(_that.userId,_that.name,_that.seat,_that.score,_that.forfeited,_that.missedTurns,_that.seenAt,_that.state);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String name,  int seat,  int score,  bool forfeited,  int missedTurns,  DateTime? seenAt,  Map<String, Object?> state)?  $default,) {final _that = this;
switch (_that) {
case _RoomPlayer() when $default != null:
return $default(_that.userId,_that.name,_that.seat,_that.score,_that.forfeited,_that.missedTurns,_that.seenAt,_that.state);case _:
  return null;

}
}

}

/// @nodoc


class _RoomPlayer extends RoomPlayer {
  const _RoomPlayer({required this.userId, required this.name, required this.seat, this.score = 0, this.forfeited = false, this.missedTurns = 0, this.seenAt,  Map<String, Object?> state = const <String, Object?>{}}): _state = state,super._();
  

@override final  String userId;
@override final  String name;
@override final  int seat;
@override@JsonKey() final  int score;
/// Left or was removed during the game.
@override@JsonKey() final  bool forfeited;
/// Turns in a row played for them because time ran out.
@override@JsonKey() final  int missedTurns;
@override final  DateTime? seenAt;
/// The game's own notes about this player, such as their rolls.
 final  Map<String, Object?> _state;
/// The game's own notes about this player, such as their rolls.
@override@JsonKey() Map<String, Object?> get state {
  if (_state is EqualUnmodifiableMapView) return _state;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_state);
}


/// Create a copy of RoomPlayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomPlayerCopyWith<_RoomPlayer> get copyWith => __$RoomPlayerCopyWithImpl<_RoomPlayer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomPlayer&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.seat, seat) || other.seat == seat)&&(identical(other.score, score) || other.score == score)&&(identical(other.forfeited, forfeited) || other.forfeited == forfeited)&&(identical(other.missedTurns, missedTurns) || other.missedTurns == missedTurns)&&(identical(other.seenAt, seenAt) || other.seenAt == seenAt)&&const DeepCollectionEquality().equals(other.state, _state));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,name,seat,score,forfeited,missedTurns,seenAt,const DeepCollectionEquality().hash(_state));
}

@override
String toString() {
    return 'RoomPlayer(userId: $userId, name: $name, seat: $seat, score: $score, forfeited: $forfeited, missedTurns: $missedTurns, seenAt: $seenAt, state: $state)';
}


}

/// @nodoc
abstract mixin class _$RoomPlayerCopyWith<$Res> implements $RoomPlayerCopyWith<$Res> {
  factory _$RoomPlayerCopyWith(_RoomPlayer value, $Res Function(_RoomPlayer) _then) = __$RoomPlayerCopyWithImpl;
@override @useResult
$Res call({
 String userId, String name, int seat, int score, bool forfeited, int missedTurns, DateTime? seenAt, Map<String, Object?> state
});




}
/// @nodoc
class __$RoomPlayerCopyWithImpl<$Res>
    implements _$RoomPlayerCopyWith<$Res> {
  __$RoomPlayerCopyWithImpl(this._self, this._then);

  final _RoomPlayer _self;
  final $Res Function(_RoomPlayer) _then;

/// Create a copy of RoomPlayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? name = null,Object? seat = null,Object? score = null,Object? forfeited = null,Object? missedTurns = null,Object? seenAt = freezed,Object? state = null,}) {
  return _then(_RoomPlayer(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,seat: null == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,forfeited: null == forfeited ? _self.forfeited : forfeited // ignore: cast_nullable_to_non_nullable
as bool,missedTurns: null == missedTurns ? _self.missedTurns : missedTurns // ignore: cast_nullable_to_non_nullable
as int,seenAt: freezed == seenAt ? _self.seenAt : seenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,state: null == state ? _self._state : state // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}


}

/// @nodoc
mixin _$RoomEvent {

 int get id; String get kind; int get round; DateTime get at; String? get userId; int? get seat; Map<String, Object?> get data;
/// Create a copy of RoomEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomEventCopyWith<RoomEvent> get copyWith => _$RoomEventCopyWithImpl<RoomEvent>(this as RoomEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoomEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.round, _this.round) || other.round == _this.round)&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.seat, _this.seat) || other.seat == _this.seat)&&const DeepCollectionEquality().equals(other.data, _this.data));
}


@override
int get hashCode {
  final _this = this as RoomEvent;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.round,_this.at,_this.userId,_this.seat,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as RoomEvent;
  return 'RoomEvent(id: ${_this.id}, kind: ${_this.kind}, round: ${_this.round}, at: ${_this.at}, userId: ${_this.userId}, seat: ${_this.seat}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $RoomEventCopyWith<$Res>  {
  factory $RoomEventCopyWith(RoomEvent value, $Res Function(RoomEvent) _then) = _$RoomEventCopyWithImpl;
@useResult
$Res call({
 int id, String kind, int round, DateTime at, String? userId, int? seat, Map<String, Object?> data
});




}
/// @nodoc
class _$RoomEventCopyWithImpl<$Res>
    implements $RoomEventCopyWith<$Res> {
  _$RoomEventCopyWithImpl(this._self, this._then);

  final RoomEvent _self;
  final $Res Function(RoomEvent) _then;

/// Create a copy of RoomEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? round = null,Object? at = null,Object? userId = freezed,Object? seat = freezed,Object? data = null,}) {
  return _then(RoomEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,seat: freezed == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as int?,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [RoomEvent].
extension RoomEventPatterns on RoomEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomEvent value)  $default,){
final _that = this;
switch (_that) {
case _RoomEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomEvent value)?  $default,){
final _that = this;
switch (_that) {
case _RoomEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String kind,  int round,  DateTime at,  String? userId,  int? seat,  Map<String, Object?> data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomEvent() when $default != null:
return $default(_that.id,_that.kind,_that.round,_that.at,_that.userId,_that.seat,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String kind,  int round,  DateTime at,  String? userId,  int? seat,  Map<String, Object?> data)  $default,) {final _that = this;
switch (_that) {
case _RoomEvent():
return $default(_that.id,_that.kind,_that.round,_that.at,_that.userId,_that.seat,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String kind,  int round,  DateTime at,  String? userId,  int? seat,  Map<String, Object?> data)?  $default,) {final _that = this;
switch (_that) {
case _RoomEvent() when $default != null:
return $default(_that.id,_that.kind,_that.round,_that.at,_that.userId,_that.seat,_that.data);case _:
  return null;

}
}

}

/// @nodoc


class _RoomEvent implements RoomEvent {
  const _RoomEvent({required this.id, required this.kind, required this.round, required this.at, this.userId, this.seat,  Map<String, Object?> data = const <String, Object?>{}}): _data = data;
  

@override final  int id;
@override final  String kind;
@override final  int round;
@override final  DateTime at;
@override final  String? userId;
@override final  int? seat;
 final  Map<String, Object?> _data;
@override@JsonKey() Map<String, Object?> get data {
  if (_data is EqualUnmodifiableMapView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_data);
}


/// Create a copy of RoomEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomEventCopyWith<_RoomEvent> get copyWith => __$RoomEventCopyWithImpl<_RoomEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.round, round) || other.round == round)&&(identical(other.at, at) || other.at == at)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.seat, seat) || other.seat == seat)&&const DeepCollectionEquality().equals(other.data, _data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,round,at,userId,seat,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'RoomEvent(id: $id, kind: $kind, round: $round, at: $at, userId: $userId, seat: $seat, data: $data)';
}


}

/// @nodoc
abstract mixin class _$RoomEventCopyWith<$Res> implements $RoomEventCopyWith<$Res> {
  factory _$RoomEventCopyWith(_RoomEvent value, $Res Function(_RoomEvent) _then) = __$RoomEventCopyWithImpl;
@override @useResult
$Res call({
 int id, String kind, int round, DateTime at, String? userId, int? seat, Map<String, Object?> data
});




}
/// @nodoc
class __$RoomEventCopyWithImpl<$Res>
    implements _$RoomEventCopyWith<$Res> {
  __$RoomEventCopyWithImpl(this._self, this._then);

  final _RoomEvent _self;
  final $Res Function(_RoomEvent) _then;

/// Create a copy of RoomEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? round = null,Object? at = null,Object? userId = freezed,Object? seat = freezed,Object? data = null,}) {
  return _then(_RoomEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,seat: freezed == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as int?,data: null == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}


}

/// @nodoc
mixin _$RoomSnapshot {

 Room get room;/// In seat order.
 List<RoomPlayer> get players;/// The newest roll, move or shot, to put the board where it left it.
 RoomEvent? get lastMove;/// Ids of the newest events, newest first. A phone that hasn't had one of
/// them has missed something.
 List<int> get newestEvents;
/// Create a copy of RoomSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomSnapshotCopyWith<RoomSnapshot> get copyWith => _$RoomSnapshotCopyWithImpl<RoomSnapshot>(this as RoomSnapshot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoomSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomSnapshot&&(identical(other.room, _this.room) || other.room == _this.room)&&const DeepCollectionEquality().equals(other.players, _this.players)&&(identical(other.lastMove, _this.lastMove) || other.lastMove == _this.lastMove)&&const DeepCollectionEquality().equals(other.newestEvents, _this.newestEvents));
}


@override
int get hashCode {
  final _this = this as RoomSnapshot;
  return Object.hash(runtimeType,_this.room,const DeepCollectionEquality().hash(_this.players),_this.lastMove,const DeepCollectionEquality().hash(_this.newestEvents));
}

@override
String toString() {
  final _this = this as RoomSnapshot;
  return 'RoomSnapshot(room: ${_this.room}, players: ${_this.players}, lastMove: ${_this.lastMove}, newestEvents: ${_this.newestEvents})';
}


}

/// @nodoc
abstract mixin class $RoomSnapshotCopyWith<$Res>  {
  factory $RoomSnapshotCopyWith(RoomSnapshot value, $Res Function(RoomSnapshot) _then) = _$RoomSnapshotCopyWithImpl;
@useResult
$Res call({
 Room room, List<RoomPlayer> players, RoomEvent? lastMove, List<int> newestEvents
});


$RoomCopyWith<$Res> get room;$RoomEventCopyWith<$Res>? get lastMove;

}
/// @nodoc
class _$RoomSnapshotCopyWithImpl<$Res>
    implements $RoomSnapshotCopyWith<$Res> {
  _$RoomSnapshotCopyWithImpl(this._self, this._then);

  final RoomSnapshot _self;
  final $Res Function(RoomSnapshot) _then;

/// Create a copy of RoomSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? room = null,Object? players = null,Object? lastMove = freezed,Object? newestEvents = null,}) {
  return _then(RoomSnapshot(
room: null == room ? _self.room : room // ignore: cast_nullable_to_non_nullable
as Room,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as List<RoomPlayer>,lastMove: freezed == lastMove ? _self.lastMove : lastMove // ignore: cast_nullable_to_non_nullable
as RoomEvent?,newestEvents: null == newestEvents ? _self.newestEvents : newestEvents // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}
/// Create a copy of RoomSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoomCopyWith<$Res> get room {
  
  return $RoomCopyWith<$Res>(_self.room, (value) {
    return _then(_self.copyWith(room: value));
  });
}/// Create a copy of RoomSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoomEventCopyWith<$Res>? get lastMove {
    if (_self.lastMove == null) {
    return null;
  }

  return $RoomEventCopyWith<$Res>(_self.lastMove!, (value) {
    return _then(_self.copyWith(lastMove: value));
  });
}
}


/// Adds pattern-matching-related methods to [RoomSnapshot].
extension RoomSnapshotPatterns on RoomSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _RoomSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _RoomSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Room room,  List<RoomPlayer> players,  RoomEvent? lastMove,  List<int> newestEvents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomSnapshot() when $default != null:
return $default(_that.room,_that.players,_that.lastMove,_that.newestEvents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Room room,  List<RoomPlayer> players,  RoomEvent? lastMove,  List<int> newestEvents)  $default,) {final _that = this;
switch (_that) {
case _RoomSnapshot():
return $default(_that.room,_that.players,_that.lastMove,_that.newestEvents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Room room,  List<RoomPlayer> players,  RoomEvent? lastMove,  List<int> newestEvents)?  $default,) {final _that = this;
switch (_that) {
case _RoomSnapshot() when $default != null:
return $default(_that.room,_that.players,_that.lastMove,_that.newestEvents);case _:
  return null;

}
}

}

/// @nodoc


class _RoomSnapshot extends RoomSnapshot {
  const _RoomSnapshot({required this.room, required  List<RoomPlayer> players, this.lastMove,  List<int> newestEvents = const <int>[]}): _players = players,_newestEvents = newestEvents,super._();
  

@override final  Room room;
/// In seat order.
 final  List<RoomPlayer> _players;
/// In seat order.
@override List<RoomPlayer> get players {
  if (_players is EqualUnmodifiableListView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_players);
}

/// The newest roll, move or shot, to put the board where it left it.
@override final  RoomEvent? lastMove;
/// Ids of the newest events, newest first. A phone that hasn't had one of
/// them has missed something.
 final  List<int> _newestEvents;
/// Ids of the newest events, newest first. A phone that hasn't had one of
/// them has missed something.
@override@JsonKey() List<int> get newestEvents {
  if (_newestEvents is EqualUnmodifiableListView) return _newestEvents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_newestEvents);
}


/// Create a copy of RoomSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomSnapshotCopyWith<_RoomSnapshot> get copyWith => __$RoomSnapshotCopyWithImpl<_RoomSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomSnapshot&&(identical(other.room, room) || other.room == room)&&const DeepCollectionEquality().equals(other.players, _players)&&(identical(other.lastMove, lastMove) || other.lastMove == lastMove)&&const DeepCollectionEquality().equals(other.newestEvents, _newestEvents));
}


@override
int get hashCode {
    return Object.hash(runtimeType,room,const DeepCollectionEquality().hash(_players),lastMove,const DeepCollectionEquality().hash(_newestEvents));
}

@override
String toString() {
    return 'RoomSnapshot(room: $room, players: $players, lastMove: $lastMove, newestEvents: $newestEvents)';
}


}

/// @nodoc
abstract mixin class _$RoomSnapshotCopyWith<$Res> implements $RoomSnapshotCopyWith<$Res> {
  factory _$RoomSnapshotCopyWith(_RoomSnapshot value, $Res Function(_RoomSnapshot) _then) = __$RoomSnapshotCopyWithImpl;
@override @useResult
$Res call({
 Room room, List<RoomPlayer> players, RoomEvent? lastMove, List<int> newestEvents
});


@override $RoomCopyWith<$Res> get room;@override $RoomEventCopyWith<$Res>? get lastMove;

}
/// @nodoc
class __$RoomSnapshotCopyWithImpl<$Res>
    implements _$RoomSnapshotCopyWith<$Res> {
  __$RoomSnapshotCopyWithImpl(this._self, this._then);

  final _RoomSnapshot _self;
  final $Res Function(_RoomSnapshot) _then;

/// Create a copy of RoomSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? room = null,Object? players = null,Object? lastMove = freezed,Object? newestEvents = null,}) {
  return _then(_RoomSnapshot(
room: null == room ? _self.room : room // ignore: cast_nullable_to_non_nullable
as Room,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as List<RoomPlayer>,lastMove: freezed == lastMove ? _self.lastMove : lastMove // ignore: cast_nullable_to_non_nullable
as RoomEvent?,newestEvents: null == newestEvents ? _self._newestEvents : newestEvents // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

/// Create a copy of RoomSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoomCopyWith<$Res> get room {
  
  return $RoomCopyWith<$Res>(_self.room, (value) {
    return _then(_self.copyWith(room: value));
  });
}/// Create a copy of RoomSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoomEventCopyWith<$Res>? get lastMove {
    if (_self.lastMove == null) {
    return null;
  }

  return $RoomEventCopyWith<$Res>(_self.lastMove!, (value) {
    return _then(_self.copyWith(lastMove: value));
  });
}
}

/// @nodoc
mixin _$RoomSummary {

 String get id; String get code; String get name; GameKind get game; RoomStatus get status; RoomKind get kind; String get hostId; int get players; DateTime get updatedAt; String? get matchId;
/// Create a copy of RoomSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomSummaryCopyWith<RoomSummary> get copyWith => _$RoomSummaryCopyWithImpl<RoomSummary>(this as RoomSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoomSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.game, _this.game) || other.game == _this.game)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.players, _this.players) || other.players == _this.players)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.matchId, _this.matchId) || other.matchId == _this.matchId));
}


@override
int get hashCode {
  final _this = this as RoomSummary;
  return Object.hash(runtimeType,_this.id,_this.code,_this.name,_this.game,_this.status,_this.kind,_this.hostId,_this.players,_this.updatedAt,_this.matchId);
}

@override
String toString() {
  final _this = this as RoomSummary;
  return 'RoomSummary(id: ${_this.id}, code: ${_this.code}, name: ${_this.name}, game: ${_this.game}, status: ${_this.status}, kind: ${_this.kind}, hostId: ${_this.hostId}, players: ${_this.players}, updatedAt: ${_this.updatedAt}, matchId: ${_this.matchId})';
}


}

/// @nodoc
abstract mixin class $RoomSummaryCopyWith<$Res>  {
  factory $RoomSummaryCopyWith(RoomSummary value, $Res Function(RoomSummary) _then) = _$RoomSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String code, String name, GameKind game, RoomStatus status, RoomKind kind, String hostId, int players, DateTime updatedAt, String? matchId
});




}
/// @nodoc
class _$RoomSummaryCopyWithImpl<$Res>
    implements $RoomSummaryCopyWith<$Res> {
  _$RoomSummaryCopyWithImpl(this._self, this._then);

  final RoomSummary _self;
  final $Res Function(RoomSummary) _then;

/// Create a copy of RoomSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? name = null,Object? game = null,Object? status = null,Object? kind = null,Object? hostId = null,Object? players = null,Object? updatedAt = null,Object? matchId = freezed,}) {
  return _then(RoomSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RoomStatus,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoomKind,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,matchId: freezed == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RoomSummary].
extension RoomSummaryPatterns on RoomSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomSummary value)  $default,){
final _that = this;
switch (_that) {
case _RoomSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomSummary value)?  $default,){
final _that = this;
switch (_that) {
case _RoomSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code,  String name,  GameKind game,  RoomStatus status,  RoomKind kind,  String hostId,  int players,  DateTime updatedAt,  String? matchId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomSummary() when $default != null:
return $default(_that.id,_that.code,_that.name,_that.game,_that.status,_that.kind,_that.hostId,_that.players,_that.updatedAt,_that.matchId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code,  String name,  GameKind game,  RoomStatus status,  RoomKind kind,  String hostId,  int players,  DateTime updatedAt,  String? matchId)  $default,) {final _that = this;
switch (_that) {
case _RoomSummary():
return $default(_that.id,_that.code,_that.name,_that.game,_that.status,_that.kind,_that.hostId,_that.players,_that.updatedAt,_that.matchId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code,  String name,  GameKind game,  RoomStatus status,  RoomKind kind,  String hostId,  int players,  DateTime updatedAt,  String? matchId)?  $default,) {final _that = this;
switch (_that) {
case _RoomSummary() when $default != null:
return $default(_that.id,_that.code,_that.name,_that.game,_that.status,_that.kind,_that.hostId,_that.players,_that.updatedAt,_that.matchId);case _:
  return null;

}
}

}

/// @nodoc


class _RoomSummary extends RoomSummary {
  const _RoomSummary({required this.id, required this.code, required this.name, required this.game, required this.status, required this.kind, required this.hostId, required this.players, required this.updatedAt, this.matchId}): super._();
  

@override final  String id;
@override final  String code;
@override final  String name;
@override final  GameKind game;
@override final  RoomStatus status;
@override final  RoomKind kind;
@override final  String hostId;
@override final  int players;
@override final  DateTime updatedAt;
@override final  String? matchId;

/// Create a copy of RoomSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomSummaryCopyWith<_RoomSummary> get copyWith => __$RoomSummaryCopyWithImpl<_RoomSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.game, game) || other.game == game)&&(identical(other.status, status) || other.status == status)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.players, players) || other.players == players)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.matchId, matchId) || other.matchId == matchId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,code,name,game,status,kind,hostId,players,updatedAt,matchId);
}

@override
String toString() {
    return 'RoomSummary(id: $id, code: $code, name: $name, game: $game, status: $status, kind: $kind, hostId: $hostId, players: $players, updatedAt: $updatedAt, matchId: $matchId)';
}


}

/// @nodoc
abstract mixin class _$RoomSummaryCopyWith<$Res> implements $RoomSummaryCopyWith<$Res> {
  factory _$RoomSummaryCopyWith(_RoomSummary value, $Res Function(_RoomSummary) _then) = __$RoomSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, String name, GameKind game, RoomStatus status, RoomKind kind, String hostId, int players, DateTime updatedAt, String? matchId
});




}
/// @nodoc
class __$RoomSummaryCopyWithImpl<$Res>
    implements _$RoomSummaryCopyWith<$Res> {
  __$RoomSummaryCopyWithImpl(this._self, this._then);

  final _RoomSummary _self;
  final $Res Function(_RoomSummary) _then;

/// Create a copy of RoomSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? name = null,Object? game = null,Object? status = null,Object? kind = null,Object? hostId = null,Object? players = null,Object? updatedAt = null,Object? matchId = freezed,}) {
  return _then(_RoomSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RoomStatus,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoomKind,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,matchId: freezed == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$OpenRoom {

 String get id; String get code; String get name; GameKind get game; GameRules get rules; String get hostId; String get hostName; int get players; int get maxPlayers; int get stake; DateTime get createdAt;/// The player already sits in it.
 bool get joined;
/// Create a copy of OpenRoom
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpenRoomCopyWith<OpenRoom> get copyWith => _$OpenRoomCopyWithImpl<OpenRoom>(this as OpenRoom, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OpenRoom;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpenRoom&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.game, _this.game) || other.game == _this.game)&&(identical(other.rules, _this.rules) || other.rules == _this.rules)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.hostName, _this.hostName) || other.hostName == _this.hostName)&&(identical(other.players, _this.players) || other.players == _this.players)&&(identical(other.maxPlayers, _this.maxPlayers) || other.maxPlayers == _this.maxPlayers)&&(identical(other.stake, _this.stake) || other.stake == _this.stake)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.joined, _this.joined) || other.joined == _this.joined));
}


@override
int get hashCode {
  final _this = this as OpenRoom;
  return Object.hash(runtimeType,_this.id,_this.code,_this.name,_this.game,_this.rules,_this.hostId,_this.hostName,_this.players,_this.maxPlayers,_this.stake,_this.createdAt,_this.joined);
}

@override
String toString() {
  final _this = this as OpenRoom;
  return 'OpenRoom(id: ${_this.id}, code: ${_this.code}, name: ${_this.name}, game: ${_this.game}, rules: ${_this.rules}, hostId: ${_this.hostId}, hostName: ${_this.hostName}, players: ${_this.players}, maxPlayers: ${_this.maxPlayers}, stake: ${_this.stake}, createdAt: ${_this.createdAt}, joined: ${_this.joined})';
}


}

/// @nodoc
abstract mixin class $OpenRoomCopyWith<$Res>  {
  factory $OpenRoomCopyWith(OpenRoom value, $Res Function(OpenRoom) _then) = _$OpenRoomCopyWithImpl;
@useResult
$Res call({
 String id, String code, String name, GameKind game, GameRules rules, String hostId, String hostName, int players, int maxPlayers, int stake, DateTime createdAt, bool joined
});


$GameRulesCopyWith<$Res> get rules;

}
/// @nodoc
class _$OpenRoomCopyWithImpl<$Res>
    implements $OpenRoomCopyWith<$Res> {
  _$OpenRoomCopyWithImpl(this._self, this._then);

  final OpenRoom _self;
  final $Res Function(OpenRoom) _then;

/// Create a copy of OpenRoom
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? name = null,Object? game = null,Object? rules = null,Object? hostId = null,Object? hostName = null,Object? players = null,Object? maxPlayers = null,Object? stake = null,Object? createdAt = null,Object? joined = null,}) {
  return _then(OpenRoom(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as GameRules,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,hostName: null == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,stake: null == stake ? _self.stake : stake // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of OpenRoom
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get rules {
  
  return $GameRulesCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}
}


/// Adds pattern-matching-related methods to [OpenRoom].
extension OpenRoomPatterns on OpenRoom {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpenRoom value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpenRoom() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpenRoom value)  $default,){
final _that = this;
switch (_that) {
case _OpenRoom():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpenRoom value)?  $default,){
final _that = this;
switch (_that) {
case _OpenRoom() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code,  String name,  GameKind game,  GameRules rules,  String hostId,  String hostName,  int players,  int maxPlayers,  int stake,  DateTime createdAt,  bool joined)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpenRoom() when $default != null:
return $default(_that.id,_that.code,_that.name,_that.game,_that.rules,_that.hostId,_that.hostName,_that.players,_that.maxPlayers,_that.stake,_that.createdAt,_that.joined);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code,  String name,  GameKind game,  GameRules rules,  String hostId,  String hostName,  int players,  int maxPlayers,  int stake,  DateTime createdAt,  bool joined)  $default,) {final _that = this;
switch (_that) {
case _OpenRoom():
return $default(_that.id,_that.code,_that.name,_that.game,_that.rules,_that.hostId,_that.hostName,_that.players,_that.maxPlayers,_that.stake,_that.createdAt,_that.joined);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code,  String name,  GameKind game,  GameRules rules,  String hostId,  String hostName,  int players,  int maxPlayers,  int stake,  DateTime createdAt,  bool joined)?  $default,) {final _that = this;
switch (_that) {
case _OpenRoom() when $default != null:
return $default(_that.id,_that.code,_that.name,_that.game,_that.rules,_that.hostId,_that.hostName,_that.players,_that.maxPlayers,_that.stake,_that.createdAt,_that.joined);case _:
  return null;

}
}

}

/// @nodoc


class _OpenRoom implements OpenRoom {
  const _OpenRoom({required this.id, required this.code, required this.name, required this.game, required this.rules, required this.hostId, required this.hostName, required this.players, required this.maxPlayers, required this.stake, required this.createdAt, required this.joined});
  

@override final  String id;
@override final  String code;
@override final  String name;
@override final  GameKind game;
@override final  GameRules rules;
@override final  String hostId;
@override final  String hostName;
@override final  int players;
@override final  int maxPlayers;
@override final  int stake;
@override final  DateTime createdAt;
/// The player already sits in it.
@override final  bool joined;

/// Create a copy of OpenRoom
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpenRoomCopyWith<_OpenRoom> get copyWith => __$OpenRoomCopyWithImpl<_OpenRoom>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenRoom&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.game, game) || other.game == game)&&(identical(other.rules, rules) || other.rules == rules)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.hostName, hostName) || other.hostName == hostName)&&(identical(other.players, players) || other.players == players)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.stake, stake) || other.stake == stake)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.joined, joined) || other.joined == joined));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,code,name,game,rules,hostId,hostName,players,maxPlayers,stake,createdAt,joined);
}

@override
String toString() {
    return 'OpenRoom(id: $id, code: $code, name: $name, game: $game, rules: $rules, hostId: $hostId, hostName: $hostName, players: $players, maxPlayers: $maxPlayers, stake: $stake, createdAt: $createdAt, joined: $joined)';
}


}

/// @nodoc
abstract mixin class _$OpenRoomCopyWith<$Res> implements $OpenRoomCopyWith<$Res> {
  factory _$OpenRoomCopyWith(_OpenRoom value, $Res Function(_OpenRoom) _then) = __$OpenRoomCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, String name, GameKind game, GameRules rules, String hostId, String hostName, int players, int maxPlayers, int stake, DateTime createdAt, bool joined
});


@override $GameRulesCopyWith<$Res> get rules;

}
/// @nodoc
class __$OpenRoomCopyWithImpl<$Res>
    implements _$OpenRoomCopyWith<$Res> {
  __$OpenRoomCopyWithImpl(this._self, this._then);

  final _OpenRoom _self;
  final $Res Function(_OpenRoom) _then;

/// Create a copy of OpenRoom
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? name = null,Object? game = null,Object? rules = null,Object? hostId = null,Object? hostName = null,Object? players = null,Object? maxPlayers = null,Object? stake = null,Object? createdAt = null,Object? joined = null,}) {
  return _then(_OpenRoom(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as GameRules,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,hostName: null == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,stake: null == stake ? _self.stake : stake // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of OpenRoom
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get rules {
  
  return $GameRulesCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}
}

/// @nodoc
mixin _$RoomPreview {

 String get code; String get name; GameKind get game; GameRules get rules; RoomStatus get status; int get players; int get maxPlayers; bool get joined; String? get hostName;
/// Create a copy of RoomPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomPreviewCopyWith<RoomPreview> get copyWith => _$RoomPreviewCopyWithImpl<RoomPreview>(this as RoomPreview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoomPreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomPreview&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.game, _this.game) || other.game == _this.game)&&(identical(other.rules, _this.rules) || other.rules == _this.rules)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.players, _this.players) || other.players == _this.players)&&(identical(other.maxPlayers, _this.maxPlayers) || other.maxPlayers == _this.maxPlayers)&&(identical(other.joined, _this.joined) || other.joined == _this.joined)&&(identical(other.hostName, _this.hostName) || other.hostName == _this.hostName));
}


@override
int get hashCode {
  final _this = this as RoomPreview;
  return Object.hash(runtimeType,_this.code,_this.name,_this.game,_this.rules,_this.status,_this.players,_this.maxPlayers,_this.joined,_this.hostName);
}

@override
String toString() {
  final _this = this as RoomPreview;
  return 'RoomPreview(code: ${_this.code}, name: ${_this.name}, game: ${_this.game}, rules: ${_this.rules}, status: ${_this.status}, players: ${_this.players}, maxPlayers: ${_this.maxPlayers}, joined: ${_this.joined}, hostName: ${_this.hostName})';
}


}

/// @nodoc
abstract mixin class $RoomPreviewCopyWith<$Res>  {
  factory $RoomPreviewCopyWith(RoomPreview value, $Res Function(RoomPreview) _then) = _$RoomPreviewCopyWithImpl;
@useResult
$Res call({
 String code, String name, GameKind game, GameRules rules, RoomStatus status, int players, int maxPlayers, bool joined, String? hostName
});


$GameRulesCopyWith<$Res> get rules;

}
/// @nodoc
class _$RoomPreviewCopyWithImpl<$Res>
    implements $RoomPreviewCopyWith<$Res> {
  _$RoomPreviewCopyWithImpl(this._self, this._then);

  final RoomPreview _self;
  final $Res Function(RoomPreview) _then;

/// Create a copy of RoomPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? name = null,Object? game = null,Object? rules = null,Object? status = null,Object? players = null,Object? maxPlayers = null,Object? joined = null,Object? hostName = freezed,}) {
  return _then(RoomPreview(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as GameRules,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RoomStatus,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,hostName: freezed == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of RoomPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get rules {
  
  return $GameRulesCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}
}


/// Adds pattern-matching-related methods to [RoomPreview].
extension RoomPreviewPatterns on RoomPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomPreview value)  $default,){
final _that = this;
switch (_that) {
case _RoomPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomPreview value)?  $default,){
final _that = this;
switch (_that) {
case _RoomPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String name,  GameKind game,  GameRules rules,  RoomStatus status,  int players,  int maxPlayers,  bool joined,  String? hostName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomPreview() when $default != null:
return $default(_that.code,_that.name,_that.game,_that.rules,_that.status,_that.players,_that.maxPlayers,_that.joined,_that.hostName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String name,  GameKind game,  GameRules rules,  RoomStatus status,  int players,  int maxPlayers,  bool joined,  String? hostName)  $default,) {final _that = this;
switch (_that) {
case _RoomPreview():
return $default(_that.code,_that.name,_that.game,_that.rules,_that.status,_that.players,_that.maxPlayers,_that.joined,_that.hostName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String name,  GameKind game,  GameRules rules,  RoomStatus status,  int players,  int maxPlayers,  bool joined,  String? hostName)?  $default,) {final _that = this;
switch (_that) {
case _RoomPreview() when $default != null:
return $default(_that.code,_that.name,_that.game,_that.rules,_that.status,_that.players,_that.maxPlayers,_that.joined,_that.hostName);case _:
  return null;

}
}

}

/// @nodoc


class _RoomPreview implements RoomPreview {
  const _RoomPreview({required this.code, required this.name, required this.game, required this.rules, required this.status, required this.players, required this.maxPlayers, required this.joined, this.hostName});
  

@override final  String code;
@override final  String name;
@override final  GameKind game;
@override final  GameRules rules;
@override final  RoomStatus status;
@override final  int players;
@override final  int maxPlayers;
@override final  bool joined;
@override final  String? hostName;

/// Create a copy of RoomPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomPreviewCopyWith<_RoomPreview> get copyWith => __$RoomPreviewCopyWithImpl<_RoomPreview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomPreview&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.game, game) || other.game == game)&&(identical(other.rules, rules) || other.rules == rules)&&(identical(other.status, status) || other.status == status)&&(identical(other.players, players) || other.players == players)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.joined, joined) || other.joined == joined)&&(identical(other.hostName, hostName) || other.hostName == hostName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,name,game,rules,status,players,maxPlayers,joined,hostName);
}

@override
String toString() {
    return 'RoomPreview(code: $code, name: $name, game: $game, rules: $rules, status: $status, players: $players, maxPlayers: $maxPlayers, joined: $joined, hostName: $hostName)';
}


}

/// @nodoc
abstract mixin class _$RoomPreviewCopyWith<$Res> implements $RoomPreviewCopyWith<$Res> {
  factory _$RoomPreviewCopyWith(_RoomPreview value, $Res Function(_RoomPreview) _then) = __$RoomPreviewCopyWithImpl;
@override @useResult
$Res call({
 String code, String name, GameKind game, GameRules rules, RoomStatus status, int players, int maxPlayers, bool joined, String? hostName
});


@override $GameRulesCopyWith<$Res> get rules;

}
/// @nodoc
class __$RoomPreviewCopyWithImpl<$Res>
    implements _$RoomPreviewCopyWith<$Res> {
  __$RoomPreviewCopyWithImpl(this._self, this._then);

  final _RoomPreview _self;
  final $Res Function(_RoomPreview) _then;

/// Create a copy of RoomPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? name = null,Object? game = null,Object? rules = null,Object? status = null,Object? players = null,Object? maxPlayers = null,Object? joined = null,Object? hostName = freezed,}) {
  return _then(_RoomPreview(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as GameRules,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RoomStatus,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,hostName: freezed == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of RoomPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get rules {
  
  return $GameRulesCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}
}

// dart format on
