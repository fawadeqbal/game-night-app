// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'game_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GameRecord {

 String get id; GameKind get game; String get roomName; int get round; GameRules get rules;/// Best first. Equal ranks are a tie, or partners in a team game.
 List<GameRecordPlayer> get players; DateTime get finishedAt; DateTime? get startedAt;/// Every move, for the replay. That game's engine reads them. Null for
/// games from before replays, and in lists.
 List<Object?>? get moves;/// The tournament match it was.
 GameRecordMatch? get match; int get stake;/// How it was set up. Null when nobody knows any more.
 RecordMode? get mode;
/// Create a copy of GameRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameRecordCopyWith<GameRecord> get copyWith => _$GameRecordCopyWithImpl<GameRecord>(this as GameRecord, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GameRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.game, _this.game) || other.game == _this.game)&&(identical(other.roomName, _this.roomName) || other.roomName == _this.roomName)&&(identical(other.round, _this.round) || other.round == _this.round)&&(identical(other.rules, _this.rules) || other.rules == _this.rules)&&const DeepCollectionEquality().equals(other.players, _this.players)&&(identical(other.finishedAt, _this.finishedAt) || other.finishedAt == _this.finishedAt)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&const DeepCollectionEquality().equals(other.moves, _this.moves)&&(identical(other.match, _this.match) || other.match == _this.match)&&(identical(other.stake, _this.stake) || other.stake == _this.stake)&&(identical(other.mode, _this.mode) || other.mode == _this.mode));
}


@override
int get hashCode {
  final _this = this as GameRecord;
  return Object.hash(runtimeType,_this.id,_this.game,_this.roomName,_this.round,_this.rules,const DeepCollectionEquality().hash(_this.players),_this.finishedAt,_this.startedAt,const DeepCollectionEquality().hash(_this.moves),_this.match,_this.stake,_this.mode);
}

@override
String toString() {
  final _this = this as GameRecord;
  return 'GameRecord(id: ${_this.id}, game: ${_this.game}, roomName: ${_this.roomName}, round: ${_this.round}, rules: ${_this.rules}, players: ${_this.players}, finishedAt: ${_this.finishedAt}, startedAt: ${_this.startedAt}, moves: ${_this.moves}, match: ${_this.match}, stake: ${_this.stake}, mode: ${_this.mode})';
}


}

/// @nodoc
abstract mixin class $GameRecordCopyWith<$Res>  {
  factory $GameRecordCopyWith(GameRecord value, $Res Function(GameRecord) _then) = _$GameRecordCopyWithImpl;
@useResult
$Res call({
 String id, GameKind game, String roomName, int round, GameRules rules, List<GameRecordPlayer> players, DateTime finishedAt, DateTime? startedAt, List<Object?>? moves, GameRecordMatch? match, int stake, RecordMode? mode
});


$GameRulesCopyWith<$Res> get rules;$GameRecordMatchCopyWith<$Res>? get match;

}
/// @nodoc
class _$GameRecordCopyWithImpl<$Res>
    implements $GameRecordCopyWith<$Res> {
  _$GameRecordCopyWithImpl(this._self, this._then);

  final GameRecord _self;
  final $Res Function(GameRecord) _then;

/// Create a copy of GameRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? game = null,Object? roomName = null,Object? round = null,Object? rules = null,Object? players = null,Object? finishedAt = null,Object? startedAt = freezed,Object? moves = freezed,Object? match = freezed,Object? stake = null,Object? mode = freezed,}) {
  return _then(GameRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,roomName: null == roomName ? _self.roomName : roomName // ignore: cast_nullable_to_non_nullable
as String,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as GameRules,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as List<GameRecordPlayer>,finishedAt: null == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,moves: freezed == moves ? _self.moves : moves // ignore: cast_nullable_to_non_nullable
as List<Object?>?,match: freezed == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as GameRecordMatch?,stake: null == stake ? _self.stake : stake // ignore: cast_nullable_to_non_nullable
as int,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as RecordMode?,
  ));
}
/// Create a copy of GameRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get rules {
  
  return $GameRulesCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}/// Create a copy of GameRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRecordMatchCopyWith<$Res>? get match {
    if (_self.match == null) {
    return null;
  }

  return $GameRecordMatchCopyWith<$Res>(_self.match!, (value) {
    return _then(_self.copyWith(match: value));
  });
}
}


/// Adds pattern-matching-related methods to [GameRecord].
extension GameRecordPatterns on GameRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameRecord value)  $default,){
final _that = this;
switch (_that) {
case _GameRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameRecord value)?  $default,){
final _that = this;
switch (_that) {
case _GameRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  GameKind game,  String roomName,  int round,  GameRules rules,  List<GameRecordPlayer> players,  DateTime finishedAt,  DateTime? startedAt,  List<Object?>? moves,  GameRecordMatch? match,  int stake,  RecordMode? mode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameRecord() when $default != null:
return $default(_that.id,_that.game,_that.roomName,_that.round,_that.rules,_that.players,_that.finishedAt,_that.startedAt,_that.moves,_that.match,_that.stake,_that.mode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  GameKind game,  String roomName,  int round,  GameRules rules,  List<GameRecordPlayer> players,  DateTime finishedAt,  DateTime? startedAt,  List<Object?>? moves,  GameRecordMatch? match,  int stake,  RecordMode? mode)  $default,) {final _that = this;
switch (_that) {
case _GameRecord():
return $default(_that.id,_that.game,_that.roomName,_that.round,_that.rules,_that.players,_that.finishedAt,_that.startedAt,_that.moves,_that.match,_that.stake,_that.mode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  GameKind game,  String roomName,  int round,  GameRules rules,  List<GameRecordPlayer> players,  DateTime finishedAt,  DateTime? startedAt,  List<Object?>? moves,  GameRecordMatch? match,  int stake,  RecordMode? mode)?  $default,) {final _that = this;
switch (_that) {
case _GameRecord() when $default != null:
return $default(_that.id,_that.game,_that.roomName,_that.round,_that.rules,_that.players,_that.finishedAt,_that.startedAt,_that.moves,_that.match,_that.stake,_that.mode);case _:
  return null;

}
}

}

/// @nodoc


class _GameRecord extends GameRecord {
  const _GameRecord({required this.id, required this.game, required this.roomName, required this.round, required this.rules, required  List<GameRecordPlayer> players, required this.finishedAt, this.startedAt,  List<Object?>? moves, this.match, this.stake = 0, this.mode}): _players = players,_moves = moves,super._();
  

@override final  String id;
@override final  GameKind game;
@override final  String roomName;
@override final  int round;
@override final  GameRules rules;
/// Best first. Equal ranks are a tie, or partners in a team game.
 final  List<GameRecordPlayer> _players;
/// Best first. Equal ranks are a tie, or partners in a team game.
@override List<GameRecordPlayer> get players {
  if (_players is EqualUnmodifiableListView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_players);
}

@override final  DateTime finishedAt;
@override final  DateTime? startedAt;
/// Every move, for the replay. That game's engine reads them. Null for
/// games from before replays, and in lists.
 final  List<Object?>? _moves;
/// Every move, for the replay. That game's engine reads them. Null for
/// games from before replays, and in lists.
@override List<Object?>? get moves {
  final value = _moves;
  if (value == null) return null;
  if (_moves is EqualUnmodifiableListView) return _moves;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The tournament match it was.
@override final  GameRecordMatch? match;
@override@JsonKey() final  int stake;
/// How it was set up. Null when nobody knows any more.
@override final  RecordMode? mode;

/// Create a copy of GameRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameRecordCopyWith<_GameRecord> get copyWith => __$GameRecordCopyWithImpl<_GameRecord>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.game, game) || other.game == game)&&(identical(other.roomName, roomName) || other.roomName == roomName)&&(identical(other.round, round) || other.round == round)&&(identical(other.rules, rules) || other.rules == rules)&&const DeepCollectionEquality().equals(other.players, _players)&&(identical(other.finishedAt, finishedAt) || other.finishedAt == finishedAt)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&const DeepCollectionEquality().equals(other.moves, _moves)&&(identical(other.match, match) || other.match == match)&&(identical(other.stake, stake) || other.stake == stake)&&(identical(other.mode, mode) || other.mode == mode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,game,roomName,round,rules,const DeepCollectionEquality().hash(_players),finishedAt,startedAt,const DeepCollectionEquality().hash(_moves),match,stake,mode);
}

@override
String toString() {
    return 'GameRecord(id: $id, game: $game, roomName: $roomName, round: $round, rules: $rules, players: $players, finishedAt: $finishedAt, startedAt: $startedAt, moves: $moves, match: $match, stake: $stake, mode: $mode)';
}


}

/// @nodoc
abstract mixin class _$GameRecordCopyWith<$Res> implements $GameRecordCopyWith<$Res> {
  factory _$GameRecordCopyWith(_GameRecord value, $Res Function(_GameRecord) _then) = __$GameRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, GameKind game, String roomName, int round, GameRules rules, List<GameRecordPlayer> players, DateTime finishedAt, DateTime? startedAt, List<Object?>? moves, GameRecordMatch? match, int stake, RecordMode? mode
});


@override $GameRulesCopyWith<$Res> get rules;@override $GameRecordMatchCopyWith<$Res>? get match;

}
/// @nodoc
class __$GameRecordCopyWithImpl<$Res>
    implements _$GameRecordCopyWith<$Res> {
  __$GameRecordCopyWithImpl(this._self, this._then);

  final _GameRecord _self;
  final $Res Function(_GameRecord) _then;

/// Create a copy of GameRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? game = null,Object? roomName = null,Object? round = null,Object? rules = null,Object? players = null,Object? finishedAt = null,Object? startedAt = freezed,Object? moves = freezed,Object? match = freezed,Object? stake = null,Object? mode = freezed,}) {
  return _then(_GameRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,roomName: null == roomName ? _self.roomName : roomName // ignore: cast_nullable_to_non_nullable
as String,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as GameRules,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as List<GameRecordPlayer>,finishedAt: null == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,moves: freezed == moves ? _self._moves : moves // ignore: cast_nullable_to_non_nullable
as List<Object?>?,match: freezed == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as GameRecordMatch?,stake: null == stake ? _self.stake : stake // ignore: cast_nullable_to_non_nullable
as int,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as RecordMode?,
  ));
}

/// Create a copy of GameRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get rules {
  
  return $GameRulesCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}/// Create a copy of GameRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRecordMatchCopyWith<$Res>? get match {
    if (_self.match == null) {
    return null;
  }

  return $GameRecordMatchCopyWith<$Res>(_self.match!, (value) {
    return _then(_self.copyWith(match: value));
  });
}
}

/// @nodoc
mixin _$GameRecordPlayer {

 String get userId; String get name; int get seat; int get score; int get rank;/// Left or was removed before the end.
 bool get hasLeft;/// The game's own score lines, for the scorecard.
 List<Object?> get results;
/// Create a copy of GameRecordPlayer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameRecordPlayerCopyWith<GameRecordPlayer> get copyWith => _$GameRecordPlayerCopyWithImpl<GameRecordPlayer>(this as GameRecordPlayer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GameRecordPlayer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameRecordPlayer&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.seat, _this.seat) || other.seat == _this.seat)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.rank, _this.rank) || other.rank == _this.rank)&&(identical(other.hasLeft, _this.hasLeft) || other.hasLeft == _this.hasLeft)&&const DeepCollectionEquality().equals(other.results, _this.results));
}


@override
int get hashCode {
  final _this = this as GameRecordPlayer;
  return Object.hash(runtimeType,_this.userId,_this.name,_this.seat,_this.score,_this.rank,_this.hasLeft,const DeepCollectionEquality().hash(_this.results));
}

@override
String toString() {
  final _this = this as GameRecordPlayer;
  return 'GameRecordPlayer(userId: ${_this.userId}, name: ${_this.name}, seat: ${_this.seat}, score: ${_this.score}, rank: ${_this.rank}, hasLeft: ${_this.hasLeft}, results: ${_this.results})';
}


}

/// @nodoc
abstract mixin class $GameRecordPlayerCopyWith<$Res>  {
  factory $GameRecordPlayerCopyWith(GameRecordPlayer value, $Res Function(GameRecordPlayer) _then) = _$GameRecordPlayerCopyWithImpl;
@useResult
$Res call({
 String userId, String name, int seat, int score, int rank, bool hasLeft, List<Object?> results
});




}
/// @nodoc
class _$GameRecordPlayerCopyWithImpl<$Res>
    implements $GameRecordPlayerCopyWith<$Res> {
  _$GameRecordPlayerCopyWithImpl(this._self, this._then);

  final GameRecordPlayer _self;
  final $Res Function(GameRecordPlayer) _then;

/// Create a copy of GameRecordPlayer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? name = null,Object? seat = null,Object? score = null,Object? rank = null,Object? hasLeft = null,Object? results = null,}) {
  return _then(GameRecordPlayer(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,seat: null == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,hasLeft: null == hasLeft ? _self.hasLeft : hasLeft // ignore: cast_nullable_to_non_nullable
as bool,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [GameRecordPlayer].
extension GameRecordPlayerPatterns on GameRecordPlayer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameRecordPlayer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameRecordPlayer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameRecordPlayer value)  $default,){
final _that = this;
switch (_that) {
case _GameRecordPlayer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameRecordPlayer value)?  $default,){
final _that = this;
switch (_that) {
case _GameRecordPlayer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String name,  int seat,  int score,  int rank,  bool hasLeft,  List<Object?> results)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameRecordPlayer() when $default != null:
return $default(_that.userId,_that.name,_that.seat,_that.score,_that.rank,_that.hasLeft,_that.results);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String name,  int seat,  int score,  int rank,  bool hasLeft,  List<Object?> results)  $default,) {final _that = this;
switch (_that) {
case _GameRecordPlayer():
return $default(_that.userId,_that.name,_that.seat,_that.score,_that.rank,_that.hasLeft,_that.results);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String name,  int seat,  int score,  int rank,  bool hasLeft,  List<Object?> results)?  $default,) {final _that = this;
switch (_that) {
case _GameRecordPlayer() when $default != null:
return $default(_that.userId,_that.name,_that.seat,_that.score,_that.rank,_that.hasLeft,_that.results);case _:
  return null;

}
}

}

/// @nodoc


class _GameRecordPlayer implements GameRecordPlayer {
  const _GameRecordPlayer({required this.userId, required this.name, required this.seat, required this.score, required this.rank, this.hasLeft = false,  List<Object?> results = const <Object?>[]}): _results = results;
  

@override final  String userId;
@override final  String name;
@override final  int seat;
@override final  int score;
@override final  int rank;
/// Left or was removed before the end.
@override@JsonKey() final  bool hasLeft;
/// The game's own score lines, for the scorecard.
 final  List<Object?> _results;
/// The game's own score lines, for the scorecard.
@override@JsonKey() List<Object?> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}


/// Create a copy of GameRecordPlayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameRecordPlayerCopyWith<_GameRecordPlayer> get copyWith => __$GameRecordPlayerCopyWithImpl<_GameRecordPlayer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameRecordPlayer&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.seat, seat) || other.seat == seat)&&(identical(other.score, score) || other.score == score)&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.hasLeft, hasLeft) || other.hasLeft == hasLeft)&&const DeepCollectionEquality().equals(other.results, _results));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,name,seat,score,rank,hasLeft,const DeepCollectionEquality().hash(_results));
}

@override
String toString() {
    return 'GameRecordPlayer(userId: $userId, name: $name, seat: $seat, score: $score, rank: $rank, hasLeft: $hasLeft, results: $results)';
}


}

/// @nodoc
abstract mixin class _$GameRecordPlayerCopyWith<$Res> implements $GameRecordPlayerCopyWith<$Res> {
  factory _$GameRecordPlayerCopyWith(_GameRecordPlayer value, $Res Function(_GameRecordPlayer) _then) = __$GameRecordPlayerCopyWithImpl;
@override @useResult
$Res call({
 String userId, String name, int seat, int score, int rank, bool hasLeft, List<Object?> results
});




}
/// @nodoc
class __$GameRecordPlayerCopyWithImpl<$Res>
    implements _$GameRecordPlayerCopyWith<$Res> {
  __$GameRecordPlayerCopyWithImpl(this._self, this._then);

  final _GameRecordPlayer _self;
  final $Res Function(_GameRecordPlayer) _then;

/// Create a copy of GameRecordPlayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? name = null,Object? seat = null,Object? score = null,Object? rank = null,Object? hasLeft = null,Object? results = null,}) {
  return _then(_GameRecordPlayer(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,seat: null == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,hasLeft: null == hasLeft ? _self.hasLeft : hasLeft // ignore: cast_nullable_to_non_nullable
as bool,results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<Object?>,
  ));
}


}

/// @nodoc
mixin _$GameRecordMatch {

 String get tournamentId; String get tournament; int get round; int get rounds; TournamentFormat get format;
/// Create a copy of GameRecordMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameRecordMatchCopyWith<GameRecordMatch> get copyWith => _$GameRecordMatchCopyWithImpl<GameRecordMatch>(this as GameRecordMatch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GameRecordMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameRecordMatch&&(identical(other.tournamentId, _this.tournamentId) || other.tournamentId == _this.tournamentId)&&(identical(other.tournament, _this.tournament) || other.tournament == _this.tournament)&&(identical(other.round, _this.round) || other.round == _this.round)&&(identical(other.rounds, _this.rounds) || other.rounds == _this.rounds)&&(identical(other.format, _this.format) || other.format == _this.format));
}


@override
int get hashCode {
  final _this = this as GameRecordMatch;
  return Object.hash(runtimeType,_this.tournamentId,_this.tournament,_this.round,_this.rounds,_this.format);
}

@override
String toString() {
  final _this = this as GameRecordMatch;
  return 'GameRecordMatch(tournamentId: ${_this.tournamentId}, tournament: ${_this.tournament}, round: ${_this.round}, rounds: ${_this.rounds}, format: ${_this.format})';
}


}

/// @nodoc
abstract mixin class $GameRecordMatchCopyWith<$Res>  {
  factory $GameRecordMatchCopyWith(GameRecordMatch value, $Res Function(GameRecordMatch) _then) = _$GameRecordMatchCopyWithImpl;
@useResult
$Res call({
 String tournamentId, String tournament, int round, int rounds, TournamentFormat format
});




}
/// @nodoc
class _$GameRecordMatchCopyWithImpl<$Res>
    implements $GameRecordMatchCopyWith<$Res> {
  _$GameRecordMatchCopyWithImpl(this._self, this._then);

  final GameRecordMatch _self;
  final $Res Function(GameRecordMatch) _then;

/// Create a copy of GameRecordMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tournamentId = null,Object? tournament = null,Object? round = null,Object? rounds = null,Object? format = null,}) {
  return _then(GameRecordMatch(
tournamentId: null == tournamentId ? _self.tournamentId : tournamentId // ignore: cast_nullable_to_non_nullable
as String,tournament: null == tournament ? _self.tournament : tournament // ignore: cast_nullable_to_non_nullable
as String,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,rounds: null == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as TournamentFormat,
  ));
}

}


/// Adds pattern-matching-related methods to [GameRecordMatch].
extension GameRecordMatchPatterns on GameRecordMatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameRecordMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameRecordMatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameRecordMatch value)  $default,){
final _that = this;
switch (_that) {
case _GameRecordMatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameRecordMatch value)?  $default,){
final _that = this;
switch (_that) {
case _GameRecordMatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tournamentId,  String tournament,  int round,  int rounds,  TournamentFormat format)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameRecordMatch() when $default != null:
return $default(_that.tournamentId,_that.tournament,_that.round,_that.rounds,_that.format);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tournamentId,  String tournament,  int round,  int rounds,  TournamentFormat format)  $default,) {final _that = this;
switch (_that) {
case _GameRecordMatch():
return $default(_that.tournamentId,_that.tournament,_that.round,_that.rounds,_that.format);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tournamentId,  String tournament,  int round,  int rounds,  TournamentFormat format)?  $default,) {final _that = this;
switch (_that) {
case _GameRecordMatch() when $default != null:
return $default(_that.tournamentId,_that.tournament,_that.round,_that.rounds,_that.format);case _:
  return null;

}
}

}

/// @nodoc


class _GameRecordMatch extends GameRecordMatch {
  const _GameRecordMatch({required this.tournamentId, required this.tournament, required this.round, required this.rounds, this.format = TournamentFormat.knockout}): super._();
  

@override final  String tournamentId;
@override final  String tournament;
@override final  int round;
@override final  int rounds;
@override@JsonKey() final  TournamentFormat format;

/// Create a copy of GameRecordMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameRecordMatchCopyWith<_GameRecordMatch> get copyWith => __$GameRecordMatchCopyWithImpl<_GameRecordMatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameRecordMatch&&(identical(other.tournamentId, tournamentId) || other.tournamentId == tournamentId)&&(identical(other.tournament, tournament) || other.tournament == tournament)&&(identical(other.round, round) || other.round == round)&&(identical(other.rounds, rounds) || other.rounds == rounds)&&(identical(other.format, format) || other.format == format));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tournamentId,tournament,round,rounds,format);
}

@override
String toString() {
    return 'GameRecordMatch(tournamentId: $tournamentId, tournament: $tournament, round: $round, rounds: $rounds, format: $format)';
}


}

/// @nodoc
abstract mixin class _$GameRecordMatchCopyWith<$Res> implements $GameRecordMatchCopyWith<$Res> {
  factory _$GameRecordMatchCopyWith(_GameRecordMatch value, $Res Function(_GameRecordMatch) _then) = __$GameRecordMatchCopyWithImpl;
@override @useResult
$Res call({
 String tournamentId, String tournament, int round, int rounds, TournamentFormat format
});




}
/// @nodoc
class __$GameRecordMatchCopyWithImpl<$Res>
    implements _$GameRecordMatchCopyWith<$Res> {
  __$GameRecordMatchCopyWithImpl(this._self, this._then);

  final _GameRecordMatch _self;
  final $Res Function(_GameRecordMatch) _then;

/// Create a copy of GameRecordMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tournamentId = null,Object? tournament = null,Object? round = null,Object? rounds = null,Object? format = null,}) {
  return _then(_GameRecordMatch(
tournamentId: null == tournamentId ? _self.tournamentId : tournamentId // ignore: cast_nullable_to_non_nullable
as String,tournament: null == tournament ? _self.tournament : tournament // ignore: cast_nullable_to_non_nullable
as String,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,rounds: null == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as TournamentFormat,
  ));
}


}

/// @nodoc
mixin _$DiceFairness {

 List<int> get everyone; List<int> get mine; int get days;
/// Create a copy of DiceFairness
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiceFairnessCopyWith<DiceFairness> get copyWith => _$DiceFairnessCopyWithImpl<DiceFairness>(this as DiceFairness, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DiceFairness;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiceFairness&&const DeepCollectionEquality().equals(other.everyone, _this.everyone)&&const DeepCollectionEquality().equals(other.mine, _this.mine)&&(identical(other.days, _this.days) || other.days == _this.days));
}


@override
int get hashCode {
  final _this = this as DiceFairness;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.everyone),const DeepCollectionEquality().hash(_this.mine),_this.days);
}

@override
String toString() {
  final _this = this as DiceFairness;
  return 'DiceFairness(everyone: ${_this.everyone}, mine: ${_this.mine}, days: ${_this.days})';
}


}

/// @nodoc
abstract mixin class $DiceFairnessCopyWith<$Res>  {
  factory $DiceFairnessCopyWith(DiceFairness value, $Res Function(DiceFairness) _then) = _$DiceFairnessCopyWithImpl;
@useResult
$Res call({
 List<int> everyone, List<int> mine, int days
});




}
/// @nodoc
class _$DiceFairnessCopyWithImpl<$Res>
    implements $DiceFairnessCopyWith<$Res> {
  _$DiceFairnessCopyWithImpl(this._self, this._then);

  final DiceFairness _self;
  final $Res Function(DiceFairness) _then;

/// Create a copy of DiceFairness
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? everyone = null,Object? mine = null,Object? days = null,}) {
  return _then(DiceFairness(
everyone: null == everyone ? _self.everyone : everyone // ignore: cast_nullable_to_non_nullable
as List<int>,mine: null == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as List<int>,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DiceFairness].
extension DiceFairnessPatterns on DiceFairness {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiceFairness value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiceFairness() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiceFairness value)  $default,){
final _that = this;
switch (_that) {
case _DiceFairness():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiceFairness value)?  $default,){
final _that = this;
switch (_that) {
case _DiceFairness() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<int> everyone,  List<int> mine,  int days)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiceFairness() when $default != null:
return $default(_that.everyone,_that.mine,_that.days);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<int> everyone,  List<int> mine,  int days)  $default,) {final _that = this;
switch (_that) {
case _DiceFairness():
return $default(_that.everyone,_that.mine,_that.days);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<int> everyone,  List<int> mine,  int days)?  $default,) {final _that = this;
switch (_that) {
case _DiceFairness() when $default != null:
return $default(_that.everyone,_that.mine,_that.days);case _:
  return null;

}
}

}

/// @nodoc


class _DiceFairness implements DiceFairness {
  const _DiceFairness({required  List<int> everyone, required  List<int> mine, required this.days}): _everyone = everyone,_mine = mine;
  

 final  List<int> _everyone;
@override List<int> get everyone {
  if (_everyone is EqualUnmodifiableListView) return _everyone;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_everyone);
}

 final  List<int> _mine;
@override List<int> get mine {
  if (_mine is EqualUnmodifiableListView) return _mine;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mine);
}

@override final  int days;

/// Create a copy of DiceFairness
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiceFairnessCopyWith<_DiceFairness> get copyWith => __$DiceFairnessCopyWithImpl<_DiceFairness>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiceFairness&&const DeepCollectionEquality().equals(other.everyone, _everyone)&&const DeepCollectionEquality().equals(other.mine, _mine)&&(identical(other.days, days) || other.days == days));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_everyone),const DeepCollectionEquality().hash(_mine),days);
}

@override
String toString() {
    return 'DiceFairness(everyone: $everyone, mine: $mine, days: $days)';
}


}

/// @nodoc
abstract mixin class _$DiceFairnessCopyWith<$Res> implements $DiceFairnessCopyWith<$Res> {
  factory _$DiceFairnessCopyWith(_DiceFairness value, $Res Function(_DiceFairness) _then) = __$DiceFairnessCopyWithImpl;
@override @useResult
$Res call({
 List<int> everyone, List<int> mine, int days
});




}
/// @nodoc
class __$DiceFairnessCopyWithImpl<$Res>
    implements _$DiceFairnessCopyWith<$Res> {
  __$DiceFairnessCopyWithImpl(this._self, this._then);

  final _DiceFairness _self;
  final $Res Function(_DiceFairness) _then;

/// Create a copy of DiceFairness
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? everyone = null,Object? mine = null,Object? days = null,}) {
  return _then(_DiceFairness(
everyone: null == everyone ? _self._everyone : everyone // ignore: cast_nullable_to_non_nullable
as List<int>,mine: null == mine ? _self._mine : mine // ignore: cast_nullable_to_non_nullable
as List<int>,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
