// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tournament.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Tournament {

 String get id; String get name; GameKind get game; GameRules get rules; TournamentFormat get format; TournamentStatus get status; int get maxPlayers;/// Null to someone who only looks at a finished one.
 String? get code; String? get hostId;/// Null until it starts.
 int? get rounds; DateTime? get startsAt; DateTime? get startedAt; DateTime? get finishedAt; String? get championId; String? get championName; int get fee; int get pot; bool get isPublic; ClubMatchup? get clubs;
/// Create a copy of Tournament
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TournamentCopyWith<Tournament> get copyWith => _$TournamentCopyWithImpl<Tournament>(this as Tournament, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Tournament;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Tournament&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.game, _this.game) || other.game == _this.game)&&(identical(other.rules, _this.rules) || other.rules == _this.rules)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.maxPlayers, _this.maxPlayers) || other.maxPlayers == _this.maxPlayers)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.rounds, _this.rounds) || other.rounds == _this.rounds)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.finishedAt, _this.finishedAt) || other.finishedAt == _this.finishedAt)&&(identical(other.championId, _this.championId) || other.championId == _this.championId)&&(identical(other.championName, _this.championName) || other.championName == _this.championName)&&(identical(other.fee, _this.fee) || other.fee == _this.fee)&&(identical(other.pot, _this.pot) || other.pot == _this.pot)&&(identical(other.isPublic, _this.isPublic) || other.isPublic == _this.isPublic)&&(identical(other.clubs, _this.clubs) || other.clubs == _this.clubs));
}


@override
int get hashCode {
  final _this = this as Tournament;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.game,_this.rules,_this.format,_this.status,_this.maxPlayers,_this.code,_this.hostId,_this.rounds,_this.startsAt,_this.startedAt,_this.finishedAt,_this.championId,_this.championName,_this.fee,_this.pot,_this.isPublic,_this.clubs]);
}

@override
String toString() {
  final _this = this as Tournament;
  return 'Tournament(id: ${_this.id}, name: ${_this.name}, game: ${_this.game}, rules: ${_this.rules}, format: ${_this.format}, status: ${_this.status}, maxPlayers: ${_this.maxPlayers}, code: ${_this.code}, hostId: ${_this.hostId}, rounds: ${_this.rounds}, startsAt: ${_this.startsAt}, startedAt: ${_this.startedAt}, finishedAt: ${_this.finishedAt}, championId: ${_this.championId}, championName: ${_this.championName}, fee: ${_this.fee}, pot: ${_this.pot}, isPublic: ${_this.isPublic}, clubs: ${_this.clubs})';
}


}

/// @nodoc
abstract mixin class $TournamentCopyWith<$Res>  {
  factory $TournamentCopyWith(Tournament value, $Res Function(Tournament) _then) = _$TournamentCopyWithImpl;
@useResult
$Res call({
 String id, String name, GameKind game, GameRules rules, TournamentFormat format, TournamentStatus status, int maxPlayers, String? code, String? hostId, int? rounds, DateTime? startsAt, DateTime? startedAt, DateTime? finishedAt, String? championId, String? championName, int fee, int pot, bool isPublic, ClubMatchup? clubs
});


$GameRulesCopyWith<$Res> get rules;$ClubMatchupCopyWith<$Res>? get clubs;

}
/// @nodoc
class _$TournamentCopyWithImpl<$Res>
    implements $TournamentCopyWith<$Res> {
  _$TournamentCopyWithImpl(this._self, this._then);

  final Tournament _self;
  final $Res Function(Tournament) _then;

/// Create a copy of Tournament
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? game = null,Object? rules = null,Object? format = null,Object? status = null,Object? maxPlayers = null,Object? code = freezed,Object? hostId = freezed,Object? rounds = freezed,Object? startsAt = freezed,Object? startedAt = freezed,Object? finishedAt = freezed,Object? championId = freezed,Object? championName = freezed,Object? fee = null,Object? pot = null,Object? isPublic = null,Object? clubs = freezed,}) {
  return _then(Tournament(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as GameRules,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as TournamentFormat,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TournamentStatus,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,hostId: freezed == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String?,rounds: freezed == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,championId: freezed == championId ? _self.championId : championId // ignore: cast_nullable_to_non_nullable
as String?,championName: freezed == championName ? _self.championName : championName // ignore: cast_nullable_to_non_nullable
as String?,fee: null == fee ? _self.fee : fee // ignore: cast_nullable_to_non_nullable
as int,pot: null == pot ? _self.pot : pot // ignore: cast_nullable_to_non_nullable
as int,isPublic: null == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool,clubs: freezed == clubs ? _self.clubs : clubs // ignore: cast_nullable_to_non_nullable
as ClubMatchup?,
  ));
}
/// Create a copy of Tournament
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get rules {
  
  return $GameRulesCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}/// Create a copy of Tournament
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClubMatchupCopyWith<$Res>? get clubs {
    if (_self.clubs == null) {
    return null;
  }

  return $ClubMatchupCopyWith<$Res>(_self.clubs!, (value) {
    return _then(_self.copyWith(clubs: value));
  });
}
}


/// Adds pattern-matching-related methods to [Tournament].
extension TournamentPatterns on Tournament {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Tournament value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Tournament() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Tournament value)  $default,){
final _that = this;
switch (_that) {
case _Tournament():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Tournament value)?  $default,){
final _that = this;
switch (_that) {
case _Tournament() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  GameKind game,  GameRules rules,  TournamentFormat format,  TournamentStatus status,  int maxPlayers,  String? code,  String? hostId,  int? rounds,  DateTime? startsAt,  DateTime? startedAt,  DateTime? finishedAt,  String? championId,  String? championName,  int fee,  int pot,  bool isPublic,  ClubMatchup? clubs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Tournament() when $default != null:
return $default(_that.id,_that.name,_that.game,_that.rules,_that.format,_that.status,_that.maxPlayers,_that.code,_that.hostId,_that.rounds,_that.startsAt,_that.startedAt,_that.finishedAt,_that.championId,_that.championName,_that.fee,_that.pot,_that.isPublic,_that.clubs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  GameKind game,  GameRules rules,  TournamentFormat format,  TournamentStatus status,  int maxPlayers,  String? code,  String? hostId,  int? rounds,  DateTime? startsAt,  DateTime? startedAt,  DateTime? finishedAt,  String? championId,  String? championName,  int fee,  int pot,  bool isPublic,  ClubMatchup? clubs)  $default,) {final _that = this;
switch (_that) {
case _Tournament():
return $default(_that.id,_that.name,_that.game,_that.rules,_that.format,_that.status,_that.maxPlayers,_that.code,_that.hostId,_that.rounds,_that.startsAt,_that.startedAt,_that.finishedAt,_that.championId,_that.championName,_that.fee,_that.pot,_that.isPublic,_that.clubs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  GameKind game,  GameRules rules,  TournamentFormat format,  TournamentStatus status,  int maxPlayers,  String? code,  String? hostId,  int? rounds,  DateTime? startsAt,  DateTime? startedAt,  DateTime? finishedAt,  String? championId,  String? championName,  int fee,  int pot,  bool isPublic,  ClubMatchup? clubs)?  $default,) {final _that = this;
switch (_that) {
case _Tournament() when $default != null:
return $default(_that.id,_that.name,_that.game,_that.rules,_that.format,_that.status,_that.maxPlayers,_that.code,_that.hostId,_that.rounds,_that.startsAt,_that.startedAt,_that.finishedAt,_that.championId,_that.championName,_that.fee,_that.pot,_that.isPublic,_that.clubs);case _:
  return null;

}
}

}

/// @nodoc


class _Tournament implements Tournament {
  const _Tournament({required this.id, required this.name, required this.game, required this.rules, required this.format, required this.status, required this.maxPlayers, this.code, this.hostId, this.rounds, this.startsAt, this.startedAt, this.finishedAt, this.championId, this.championName, this.fee = 0, this.pot = 0, this.isPublic = false, this.clubs});
  

@override final  String id;
@override final  String name;
@override final  GameKind game;
@override final  GameRules rules;
@override final  TournamentFormat format;
@override final  TournamentStatus status;
@override final  int maxPlayers;
/// Null to someone who only looks at a finished one.
@override final  String? code;
@override final  String? hostId;
/// Null until it starts.
@override final  int? rounds;
@override final  DateTime? startsAt;
@override final  DateTime? startedAt;
@override final  DateTime? finishedAt;
@override final  String? championId;
@override final  String? championName;
@override@JsonKey() final  int fee;
@override@JsonKey() final  int pot;
@override@JsonKey() final  bool isPublic;
@override final  ClubMatchup? clubs;

/// Create a copy of Tournament
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TournamentCopyWith<_Tournament> get copyWith => __$TournamentCopyWithImpl<_Tournament>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Tournament&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.game, game) || other.game == game)&&(identical(other.rules, rules) || other.rules == rules)&&(identical(other.format, format) || other.format == format)&&(identical(other.status, status) || other.status == status)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.code, code) || other.code == code)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.rounds, rounds) || other.rounds == rounds)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.finishedAt, finishedAt) || other.finishedAt == finishedAt)&&(identical(other.championId, championId) || other.championId == championId)&&(identical(other.championName, championName) || other.championName == championName)&&(identical(other.fee, fee) || other.fee == fee)&&(identical(other.pot, pot) || other.pot == pot)&&(identical(other.isPublic, isPublic) || other.isPublic == isPublic)&&(identical(other.clubs, clubs) || other.clubs == clubs));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,game,rules,format,status,maxPlayers,code,hostId,rounds,startsAt,startedAt,finishedAt,championId,championName,fee,pot,isPublic,clubs]);
}

@override
String toString() {
    return 'Tournament(id: $id, name: $name, game: $game, rules: $rules, format: $format, status: $status, maxPlayers: $maxPlayers, code: $code, hostId: $hostId, rounds: $rounds, startsAt: $startsAt, startedAt: $startedAt, finishedAt: $finishedAt, championId: $championId, championName: $championName, fee: $fee, pot: $pot, isPublic: $isPublic, clubs: $clubs)';
}


}

/// @nodoc
abstract mixin class _$TournamentCopyWith<$Res> implements $TournamentCopyWith<$Res> {
  factory _$TournamentCopyWith(_Tournament value, $Res Function(_Tournament) _then) = __$TournamentCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, GameKind game, GameRules rules, TournamentFormat format, TournamentStatus status, int maxPlayers, String? code, String? hostId, int? rounds, DateTime? startsAt, DateTime? startedAt, DateTime? finishedAt, String? championId, String? championName, int fee, int pot, bool isPublic, ClubMatchup? clubs
});


@override $GameRulesCopyWith<$Res> get rules;@override $ClubMatchupCopyWith<$Res>? get clubs;

}
/// @nodoc
class __$TournamentCopyWithImpl<$Res>
    implements _$TournamentCopyWith<$Res> {
  __$TournamentCopyWithImpl(this._self, this._then);

  final _Tournament _self;
  final $Res Function(_Tournament) _then;

/// Create a copy of Tournament
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? game = null,Object? rules = null,Object? format = null,Object? status = null,Object? maxPlayers = null,Object? code = freezed,Object? hostId = freezed,Object? rounds = freezed,Object? startsAt = freezed,Object? startedAt = freezed,Object? finishedAt = freezed,Object? championId = freezed,Object? championName = freezed,Object? fee = null,Object? pot = null,Object? isPublic = null,Object? clubs = freezed,}) {
  return _then(_Tournament(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as GameRules,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as TournamentFormat,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TournamentStatus,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,hostId: freezed == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String?,rounds: freezed == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,championId: freezed == championId ? _self.championId : championId // ignore: cast_nullable_to_non_nullable
as String?,championName: freezed == championName ? _self.championName : championName // ignore: cast_nullable_to_non_nullable
as String?,fee: null == fee ? _self.fee : fee // ignore: cast_nullable_to_non_nullable
as int,pot: null == pot ? _self.pot : pot // ignore: cast_nullable_to_non_nullable
as int,isPublic: null == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool,clubs: freezed == clubs ? _self.clubs : clubs // ignore: cast_nullable_to_non_nullable
as ClubMatchup?,
  ));
}

/// Create a copy of Tournament
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get rules {
  
  return $GameRulesCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}/// Create a copy of Tournament
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClubMatchupCopyWith<$Res>? get clubs {
    if (_self.clubs == null) {
    return null;
  }

  return $ClubMatchupCopyWith<$Res>(_self.clubs!, (value) {
    return _then(_self.copyWith(clubs: value));
  });
}
}

/// @nodoc
mixin _$ClubMatchup {

 String get clubAId; String get clubBId; String get clubAName; String get clubBName; String? get winnerId;
/// Create a copy of ClubMatchup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClubMatchupCopyWith<ClubMatchup> get copyWith => _$ClubMatchupCopyWithImpl<ClubMatchup>(this as ClubMatchup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClubMatchup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClubMatchup&&(identical(other.clubAId, _this.clubAId) || other.clubAId == _this.clubAId)&&(identical(other.clubBId, _this.clubBId) || other.clubBId == _this.clubBId)&&(identical(other.clubAName, _this.clubAName) || other.clubAName == _this.clubAName)&&(identical(other.clubBName, _this.clubBName) || other.clubBName == _this.clubBName)&&(identical(other.winnerId, _this.winnerId) || other.winnerId == _this.winnerId));
}


@override
int get hashCode {
  final _this = this as ClubMatchup;
  return Object.hash(runtimeType,_this.clubAId,_this.clubBId,_this.clubAName,_this.clubBName,_this.winnerId);
}

@override
String toString() {
  final _this = this as ClubMatchup;
  return 'ClubMatchup(clubAId: ${_this.clubAId}, clubBId: ${_this.clubBId}, clubAName: ${_this.clubAName}, clubBName: ${_this.clubBName}, winnerId: ${_this.winnerId})';
}


}

/// @nodoc
abstract mixin class $ClubMatchupCopyWith<$Res>  {
  factory $ClubMatchupCopyWith(ClubMatchup value, $Res Function(ClubMatchup) _then) = _$ClubMatchupCopyWithImpl;
@useResult
$Res call({
 String clubAId, String clubBId, String clubAName, String clubBName, String? winnerId
});




}
/// @nodoc
class _$ClubMatchupCopyWithImpl<$Res>
    implements $ClubMatchupCopyWith<$Res> {
  _$ClubMatchupCopyWithImpl(this._self, this._then);

  final ClubMatchup _self;
  final $Res Function(ClubMatchup) _then;

/// Create a copy of ClubMatchup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clubAId = null,Object? clubBId = null,Object? clubAName = null,Object? clubBName = null,Object? winnerId = freezed,}) {
  return _then(ClubMatchup(
clubAId: null == clubAId ? _self.clubAId : clubAId // ignore: cast_nullable_to_non_nullable
as String,clubBId: null == clubBId ? _self.clubBId : clubBId // ignore: cast_nullable_to_non_nullable
as String,clubAName: null == clubAName ? _self.clubAName : clubAName // ignore: cast_nullable_to_non_nullable
as String,clubBName: null == clubBName ? _self.clubBName : clubBName // ignore: cast_nullable_to_non_nullable
as String,winnerId: freezed == winnerId ? _self.winnerId : winnerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClubMatchup].
extension ClubMatchupPatterns on ClubMatchup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClubMatchup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClubMatchup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClubMatchup value)  $default,){
final _that = this;
switch (_that) {
case _ClubMatchup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClubMatchup value)?  $default,){
final _that = this;
switch (_that) {
case _ClubMatchup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String clubAId,  String clubBId,  String clubAName,  String clubBName,  String? winnerId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClubMatchup() when $default != null:
return $default(_that.clubAId,_that.clubBId,_that.clubAName,_that.clubBName,_that.winnerId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String clubAId,  String clubBId,  String clubAName,  String clubBName,  String? winnerId)  $default,) {final _that = this;
switch (_that) {
case _ClubMatchup():
return $default(_that.clubAId,_that.clubBId,_that.clubAName,_that.clubBName,_that.winnerId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String clubAId,  String clubBId,  String clubAName,  String clubBName,  String? winnerId)?  $default,) {final _that = this;
switch (_that) {
case _ClubMatchup() when $default != null:
return $default(_that.clubAId,_that.clubBId,_that.clubAName,_that.clubBName,_that.winnerId);case _:
  return null;

}
}

}

/// @nodoc


class _ClubMatchup implements ClubMatchup {
  const _ClubMatchup({required this.clubAId, required this.clubBId, required this.clubAName, required this.clubBName, this.winnerId});
  

@override final  String clubAId;
@override final  String clubBId;
@override final  String clubAName;
@override final  String clubBName;
@override final  String? winnerId;

/// Create a copy of ClubMatchup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClubMatchupCopyWith<_ClubMatchup> get copyWith => __$ClubMatchupCopyWithImpl<_ClubMatchup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClubMatchup&&(identical(other.clubAId, clubAId) || other.clubAId == clubAId)&&(identical(other.clubBId, clubBId) || other.clubBId == clubBId)&&(identical(other.clubAName, clubAName) || other.clubAName == clubAName)&&(identical(other.clubBName, clubBName) || other.clubBName == clubBName)&&(identical(other.winnerId, winnerId) || other.winnerId == winnerId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,clubAId,clubBId,clubAName,clubBName,winnerId);
}

@override
String toString() {
    return 'ClubMatchup(clubAId: $clubAId, clubBId: $clubBId, clubAName: $clubAName, clubBName: $clubBName, winnerId: $winnerId)';
}


}

/// @nodoc
abstract mixin class _$ClubMatchupCopyWith<$Res> implements $ClubMatchupCopyWith<$Res> {
  factory _$ClubMatchupCopyWith(_ClubMatchup value, $Res Function(_ClubMatchup) _then) = __$ClubMatchupCopyWithImpl;
@override @useResult
$Res call({
 String clubAId, String clubBId, String clubAName, String clubBName, String? winnerId
});




}
/// @nodoc
class __$ClubMatchupCopyWithImpl<$Res>
    implements _$ClubMatchupCopyWith<$Res> {
  __$ClubMatchupCopyWithImpl(this._self, this._then);

  final _ClubMatchup _self;
  final $Res Function(_ClubMatchup) _then;

/// Create a copy of ClubMatchup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clubAId = null,Object? clubBId = null,Object? clubAName = null,Object? clubBName = null,Object? winnerId = freezed,}) {
  return _then(_ClubMatchup(
clubAId: null == clubAId ? _self.clubAId : clubAId // ignore: cast_nullable_to_non_nullable
as String,clubBId: null == clubBId ? _self.clubBId : clubBId // ignore: cast_nullable_to_non_nullable
as String,clubAName: null == clubAName ? _self.clubAName : clubAName // ignore: cast_nullable_to_non_nullable
as String,clubBName: null == clubBName ? _self.clubBName : clubBName // ignore: cast_nullable_to_non_nullable
as String,winnerId: freezed == winnerId ? _self.winnerId : winnerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$TournamentDetail {

 Tournament get tournament;/// In the order they joined.
 List<TournamentPlayer> get players;/// By round, then place in the bracket.
 List<TournamentMatch> get matches;
/// Create a copy of TournamentDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TournamentDetailCopyWith<TournamentDetail> get copyWith => _$TournamentDetailCopyWithImpl<TournamentDetail>(this as TournamentDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TournamentDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TournamentDetail&&(identical(other.tournament, _this.tournament) || other.tournament == _this.tournament)&&const DeepCollectionEquality().equals(other.players, _this.players)&&const DeepCollectionEquality().equals(other.matches, _this.matches));
}


@override
int get hashCode {
  final _this = this as TournamentDetail;
  return Object.hash(runtimeType,_this.tournament,const DeepCollectionEquality().hash(_this.players),const DeepCollectionEquality().hash(_this.matches));
}

@override
String toString() {
  final _this = this as TournamentDetail;
  return 'TournamentDetail(tournament: ${_this.tournament}, players: ${_this.players}, matches: ${_this.matches})';
}


}

/// @nodoc
abstract mixin class $TournamentDetailCopyWith<$Res>  {
  factory $TournamentDetailCopyWith(TournamentDetail value, $Res Function(TournamentDetail) _then) = _$TournamentDetailCopyWithImpl;
@useResult
$Res call({
 Tournament tournament, List<TournamentPlayer> players, List<TournamentMatch> matches
});


$TournamentCopyWith<$Res> get tournament;

}
/// @nodoc
class _$TournamentDetailCopyWithImpl<$Res>
    implements $TournamentDetailCopyWith<$Res> {
  _$TournamentDetailCopyWithImpl(this._self, this._then);

  final TournamentDetail _self;
  final $Res Function(TournamentDetail) _then;

/// Create a copy of TournamentDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tournament = null,Object? players = null,Object? matches = null,}) {
  return _then(TournamentDetail(
tournament: null == tournament ? _self.tournament : tournament // ignore: cast_nullable_to_non_nullable
as Tournament,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as List<TournamentPlayer>,matches: null == matches ? _self.matches : matches // ignore: cast_nullable_to_non_nullable
as List<TournamentMatch>,
  ));
}
/// Create a copy of TournamentDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TournamentCopyWith<$Res> get tournament {
  
  return $TournamentCopyWith<$Res>(_self.tournament, (value) {
    return _then(_self.copyWith(tournament: value));
  });
}
}


/// Adds pattern-matching-related methods to [TournamentDetail].
extension TournamentDetailPatterns on TournamentDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TournamentDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TournamentDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TournamentDetail value)  $default,){
final _that = this;
switch (_that) {
case _TournamentDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TournamentDetail value)?  $default,){
final _that = this;
switch (_that) {
case _TournamentDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Tournament tournament,  List<TournamentPlayer> players,  List<TournamentMatch> matches)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TournamentDetail() when $default != null:
return $default(_that.tournament,_that.players,_that.matches);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Tournament tournament,  List<TournamentPlayer> players,  List<TournamentMatch> matches)  $default,) {final _that = this;
switch (_that) {
case _TournamentDetail():
return $default(_that.tournament,_that.players,_that.matches);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Tournament tournament,  List<TournamentPlayer> players,  List<TournamentMatch> matches)?  $default,) {final _that = this;
switch (_that) {
case _TournamentDetail() when $default != null:
return $default(_that.tournament,_that.players,_that.matches);case _:
  return null;

}
}

}

/// @nodoc


class _TournamentDetail extends TournamentDetail {
  const _TournamentDetail({required this.tournament, required  List<TournamentPlayer> players, required  List<TournamentMatch> matches}): _players = players,_matches = matches,super._();
  

@override final  Tournament tournament;
/// In the order they joined.
 final  List<TournamentPlayer> _players;
/// In the order they joined.
@override List<TournamentPlayer> get players {
  if (_players is EqualUnmodifiableListView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_players);
}

/// By round, then place in the bracket.
 final  List<TournamentMatch> _matches;
/// By round, then place in the bracket.
@override List<TournamentMatch> get matches {
  if (_matches is EqualUnmodifiableListView) return _matches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_matches);
}


/// Create a copy of TournamentDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TournamentDetailCopyWith<_TournamentDetail> get copyWith => __$TournamentDetailCopyWithImpl<_TournamentDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TournamentDetail&&(identical(other.tournament, tournament) || other.tournament == tournament)&&const DeepCollectionEquality().equals(other.players, _players)&&const DeepCollectionEquality().equals(other.matches, _matches));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tournament,const DeepCollectionEquality().hash(_players),const DeepCollectionEquality().hash(_matches));
}

@override
String toString() {
    return 'TournamentDetail(tournament: $tournament, players: $players, matches: $matches)';
}


}

/// @nodoc
abstract mixin class _$TournamentDetailCopyWith<$Res> implements $TournamentDetailCopyWith<$Res> {
  factory _$TournamentDetailCopyWith(_TournamentDetail value, $Res Function(_TournamentDetail) _then) = __$TournamentDetailCopyWithImpl;
@override @useResult
$Res call({
 Tournament tournament, List<TournamentPlayer> players, List<TournamentMatch> matches
});


@override $TournamentCopyWith<$Res> get tournament;

}
/// @nodoc
class __$TournamentDetailCopyWithImpl<$Res>
    implements _$TournamentDetailCopyWith<$Res> {
  __$TournamentDetailCopyWithImpl(this._self, this._then);

  final _TournamentDetail _self;
  final $Res Function(_TournamentDetail) _then;

/// Create a copy of TournamentDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tournament = null,Object? players = null,Object? matches = null,}) {
  return _then(_TournamentDetail(
tournament: null == tournament ? _self.tournament : tournament // ignore: cast_nullable_to_non_nullable
as Tournament,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as List<TournamentPlayer>,matches: null == matches ? _self._matches : matches // ignore: cast_nullable_to_non_nullable
as List<TournamentMatch>,
  ));
}

/// Create a copy of TournamentDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TournamentCopyWith<$Res> get tournament {
  
  return $TournamentCopyWith<$Res>(_self.tournament, (value) {
    return _then(_self.copyWith(tournament: value));
  });
}
}

/// @nodoc
mixin _$TournamentPlayer {

 String get userId; String get name;/// The round they went out in. Null while they are in it.
 int? get outInRound; String? get clubId;
/// Create a copy of TournamentPlayer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TournamentPlayerCopyWith<TournamentPlayer> get copyWith => _$TournamentPlayerCopyWithImpl<TournamentPlayer>(this as TournamentPlayer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TournamentPlayer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TournamentPlayer&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.outInRound, _this.outInRound) || other.outInRound == _this.outInRound)&&(identical(other.clubId, _this.clubId) || other.clubId == _this.clubId));
}


@override
int get hashCode {
  final _this = this as TournamentPlayer;
  return Object.hash(runtimeType,_this.userId,_this.name,_this.outInRound,_this.clubId);
}

@override
String toString() {
  final _this = this as TournamentPlayer;
  return 'TournamentPlayer(userId: ${_this.userId}, name: ${_this.name}, outInRound: ${_this.outInRound}, clubId: ${_this.clubId})';
}


}

/// @nodoc
abstract mixin class $TournamentPlayerCopyWith<$Res>  {
  factory $TournamentPlayerCopyWith(TournamentPlayer value, $Res Function(TournamentPlayer) _then) = _$TournamentPlayerCopyWithImpl;
@useResult
$Res call({
 String userId, String name, int? outInRound, String? clubId
});




}
/// @nodoc
class _$TournamentPlayerCopyWithImpl<$Res>
    implements $TournamentPlayerCopyWith<$Res> {
  _$TournamentPlayerCopyWithImpl(this._self, this._then);

  final TournamentPlayer _self;
  final $Res Function(TournamentPlayer) _then;

/// Create a copy of TournamentPlayer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? name = null,Object? outInRound = freezed,Object? clubId = freezed,}) {
  return _then(TournamentPlayer(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,outInRound: freezed == outInRound ? _self.outInRound : outInRound // ignore: cast_nullable_to_non_nullable
as int?,clubId: freezed == clubId ? _self.clubId : clubId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TournamentPlayer].
extension TournamentPlayerPatterns on TournamentPlayer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TournamentPlayer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TournamentPlayer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TournamentPlayer value)  $default,){
final _that = this;
switch (_that) {
case _TournamentPlayer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TournamentPlayer value)?  $default,){
final _that = this;
switch (_that) {
case _TournamentPlayer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String name,  int? outInRound,  String? clubId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TournamentPlayer() when $default != null:
return $default(_that.userId,_that.name,_that.outInRound,_that.clubId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String name,  int? outInRound,  String? clubId)  $default,) {final _that = this;
switch (_that) {
case _TournamentPlayer():
return $default(_that.userId,_that.name,_that.outInRound,_that.clubId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String name,  int? outInRound,  String? clubId)?  $default,) {final _that = this;
switch (_that) {
case _TournamentPlayer() when $default != null:
return $default(_that.userId,_that.name,_that.outInRound,_that.clubId);case _:
  return null;

}
}

}

/// @nodoc


class _TournamentPlayer implements TournamentPlayer {
  const _TournamentPlayer({required this.userId, required this.name, this.outInRound, this.clubId});
  

@override final  String userId;
@override final  String name;
/// The round they went out in. Null while they are in it.
@override final  int? outInRound;
@override final  String? clubId;

/// Create a copy of TournamentPlayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TournamentPlayerCopyWith<_TournamentPlayer> get copyWith => __$TournamentPlayerCopyWithImpl<_TournamentPlayer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TournamentPlayer&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.outInRound, outInRound) || other.outInRound == outInRound)&&(identical(other.clubId, clubId) || other.clubId == clubId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,name,outInRound,clubId);
}

@override
String toString() {
    return 'TournamentPlayer(userId: $userId, name: $name, outInRound: $outInRound, clubId: $clubId)';
}


}

/// @nodoc
abstract mixin class _$TournamentPlayerCopyWith<$Res> implements $TournamentPlayerCopyWith<$Res> {
  factory _$TournamentPlayerCopyWith(_TournamentPlayer value, $Res Function(_TournamentPlayer) _then) = __$TournamentPlayerCopyWithImpl;
@override @useResult
$Res call({
 String userId, String name, int? outInRound, String? clubId
});




}
/// @nodoc
class __$TournamentPlayerCopyWithImpl<$Res>
    implements _$TournamentPlayerCopyWith<$Res> {
  __$TournamentPlayerCopyWithImpl(this._self, this._then);

  final _TournamentPlayer _self;
  final $Res Function(_TournamentPlayer) _then;

/// Create a copy of TournamentPlayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? name = null,Object? outInRound = freezed,Object? clubId = freezed,}) {
  return _then(_TournamentPlayer(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,outInRound: freezed == outInRound ? _self.outInRound : outInRound // ignore: cast_nullable_to_non_nullable
as int?,clubId: freezed == clubId ? _self.clubId : clubId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$TournamentMatch {

 int get round; int get slot; MatchStatus get status; MatchSide get first; MatchSide get second;/// Null to someone who only looks at a finished tournament.
 String? get id; String? get winnerId;/// Decided without a game.
 bool get walkover;/// Times it was played again after a tie.
 int get replays; String? get roomId;/// The finished game, for the scorecard.
 String? get gameId;
/// Create a copy of TournamentMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TournamentMatchCopyWith<TournamentMatch> get copyWith => _$TournamentMatchCopyWithImpl<TournamentMatch>(this as TournamentMatch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TournamentMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TournamentMatch&&(identical(other.round, _this.round) || other.round == _this.round)&&(identical(other.slot, _this.slot) || other.slot == _this.slot)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.first, _this.first) || other.first == _this.first)&&(identical(other.second, _this.second) || other.second == _this.second)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.winnerId, _this.winnerId) || other.winnerId == _this.winnerId)&&(identical(other.walkover, _this.walkover) || other.walkover == _this.walkover)&&(identical(other.replays, _this.replays) || other.replays == _this.replays)&&(identical(other.roomId, _this.roomId) || other.roomId == _this.roomId)&&(identical(other.gameId, _this.gameId) || other.gameId == _this.gameId));
}


@override
int get hashCode {
  final _this = this as TournamentMatch;
  return Object.hash(runtimeType,_this.round,_this.slot,_this.status,_this.first,_this.second,_this.id,_this.winnerId,_this.walkover,_this.replays,_this.roomId,_this.gameId);
}

@override
String toString() {
  final _this = this as TournamentMatch;
  return 'TournamentMatch(round: ${_this.round}, slot: ${_this.slot}, status: ${_this.status}, first: ${_this.first}, second: ${_this.second}, id: ${_this.id}, winnerId: ${_this.winnerId}, walkover: ${_this.walkover}, replays: ${_this.replays}, roomId: ${_this.roomId}, gameId: ${_this.gameId})';
}


}

/// @nodoc
abstract mixin class $TournamentMatchCopyWith<$Res>  {
  factory $TournamentMatchCopyWith(TournamentMatch value, $Res Function(TournamentMatch) _then) = _$TournamentMatchCopyWithImpl;
@useResult
$Res call({
 int round, int slot, MatchStatus status, MatchSide first, MatchSide second, String? id, String? winnerId, bool walkover, int replays, String? roomId, String? gameId
});


$MatchSideCopyWith<$Res> get first;$MatchSideCopyWith<$Res> get second;

}
/// @nodoc
class _$TournamentMatchCopyWithImpl<$Res>
    implements $TournamentMatchCopyWith<$Res> {
  _$TournamentMatchCopyWithImpl(this._self, this._then);

  final TournamentMatch _self;
  final $Res Function(TournamentMatch) _then;

/// Create a copy of TournamentMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? round = null,Object? slot = null,Object? status = null,Object? first = null,Object? second = null,Object? id = freezed,Object? winnerId = freezed,Object? walkover = null,Object? replays = null,Object? roomId = freezed,Object? gameId = freezed,}) {
  return _then(TournamentMatch(
round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MatchStatus,first: null == first ? _self.first : first // ignore: cast_nullable_to_non_nullable
as MatchSide,second: null == second ? _self.second : second // ignore: cast_nullable_to_non_nullable
as MatchSide,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,winnerId: freezed == winnerId ? _self.winnerId : winnerId // ignore: cast_nullable_to_non_nullable
as String?,walkover: null == walkover ? _self.walkover : walkover // ignore: cast_nullable_to_non_nullable
as bool,replays: null == replays ? _self.replays : replays // ignore: cast_nullable_to_non_nullable
as int,roomId: freezed == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String?,gameId: freezed == gameId ? _self.gameId : gameId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of TournamentMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchSideCopyWith<$Res> get first {
  
  return $MatchSideCopyWith<$Res>(_self.first, (value) {
    return _then(_self.copyWith(first: value));
  });
}/// Create a copy of TournamentMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchSideCopyWith<$Res> get second {
  
  return $MatchSideCopyWith<$Res>(_self.second, (value) {
    return _then(_self.copyWith(second: value));
  });
}
}


/// Adds pattern-matching-related methods to [TournamentMatch].
extension TournamentMatchPatterns on TournamentMatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TournamentMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TournamentMatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TournamentMatch value)  $default,){
final _that = this;
switch (_that) {
case _TournamentMatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TournamentMatch value)?  $default,){
final _that = this;
switch (_that) {
case _TournamentMatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int round,  int slot,  MatchStatus status,  MatchSide first,  MatchSide second,  String? id,  String? winnerId,  bool walkover,  int replays,  String? roomId,  String? gameId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TournamentMatch() when $default != null:
return $default(_that.round,_that.slot,_that.status,_that.first,_that.second,_that.id,_that.winnerId,_that.walkover,_that.replays,_that.roomId,_that.gameId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int round,  int slot,  MatchStatus status,  MatchSide first,  MatchSide second,  String? id,  String? winnerId,  bool walkover,  int replays,  String? roomId,  String? gameId)  $default,) {final _that = this;
switch (_that) {
case _TournamentMatch():
return $default(_that.round,_that.slot,_that.status,_that.first,_that.second,_that.id,_that.winnerId,_that.walkover,_that.replays,_that.roomId,_that.gameId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int round,  int slot,  MatchStatus status,  MatchSide first,  MatchSide second,  String? id,  String? winnerId,  bool walkover,  int replays,  String? roomId,  String? gameId)?  $default,) {final _that = this;
switch (_that) {
case _TournamentMatch() when $default != null:
return $default(_that.round,_that.slot,_that.status,_that.first,_that.second,_that.id,_that.winnerId,_that.walkover,_that.replays,_that.roomId,_that.gameId);case _:
  return null;

}
}

}

/// @nodoc


class _TournamentMatch extends TournamentMatch {
  const _TournamentMatch({required this.round, required this.slot, required this.status, required this.first, required this.second, this.id, this.winnerId, this.walkover = false, this.replays = 0, this.roomId, this.gameId}): super._();
  

@override final  int round;
@override final  int slot;
@override final  MatchStatus status;
@override final  MatchSide first;
@override final  MatchSide second;
/// Null to someone who only looks at a finished tournament.
@override final  String? id;
@override final  String? winnerId;
/// Decided without a game.
@override@JsonKey() final  bool walkover;
/// Times it was played again after a tie.
@override@JsonKey() final  int replays;
@override final  String? roomId;
/// The finished game, for the scorecard.
@override final  String? gameId;

/// Create a copy of TournamentMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TournamentMatchCopyWith<_TournamentMatch> get copyWith => __$TournamentMatchCopyWithImpl<_TournamentMatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TournamentMatch&&(identical(other.round, round) || other.round == round)&&(identical(other.slot, slot) || other.slot == slot)&&(identical(other.status, status) || other.status == status)&&(identical(other.first, first) || other.first == first)&&(identical(other.second, second) || other.second == second)&&(identical(other.id, id) || other.id == id)&&(identical(other.winnerId, winnerId) || other.winnerId == winnerId)&&(identical(other.walkover, walkover) || other.walkover == walkover)&&(identical(other.replays, replays) || other.replays == replays)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.gameId, gameId) || other.gameId == gameId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,round,slot,status,first,second,id,winnerId,walkover,replays,roomId,gameId);
}

@override
String toString() {
    return 'TournamentMatch(round: $round, slot: $slot, status: $status, first: $first, second: $second, id: $id, winnerId: $winnerId, walkover: $walkover, replays: $replays, roomId: $roomId, gameId: $gameId)';
}


}

/// @nodoc
abstract mixin class _$TournamentMatchCopyWith<$Res> implements $TournamentMatchCopyWith<$Res> {
  factory _$TournamentMatchCopyWith(_TournamentMatch value, $Res Function(_TournamentMatch) _then) = __$TournamentMatchCopyWithImpl;
@override @useResult
$Res call({
 int round, int slot, MatchStatus status, MatchSide first, MatchSide second, String? id, String? winnerId, bool walkover, int replays, String? roomId, String? gameId
});


@override $MatchSideCopyWith<$Res> get first;@override $MatchSideCopyWith<$Res> get second;

}
/// @nodoc
class __$TournamentMatchCopyWithImpl<$Res>
    implements _$TournamentMatchCopyWith<$Res> {
  __$TournamentMatchCopyWithImpl(this._self, this._then);

  final _TournamentMatch _self;
  final $Res Function(_TournamentMatch) _then;

/// Create a copy of TournamentMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? round = null,Object? slot = null,Object? status = null,Object? first = null,Object? second = null,Object? id = freezed,Object? winnerId = freezed,Object? walkover = null,Object? replays = null,Object? roomId = freezed,Object? gameId = freezed,}) {
  return _then(_TournamentMatch(
round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MatchStatus,first: null == first ? _self.first : first // ignore: cast_nullable_to_non_nullable
as MatchSide,second: null == second ? _self.second : second // ignore: cast_nullable_to_non_nullable
as MatchSide,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,winnerId: freezed == winnerId ? _self.winnerId : winnerId // ignore: cast_nullable_to_non_nullable
as String?,walkover: null == walkover ? _self.walkover : walkover // ignore: cast_nullable_to_non_nullable
as bool,replays: null == replays ? _self.replays : replays // ignore: cast_nullable_to_non_nullable
as int,roomId: freezed == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String?,gameId: freezed == gameId ? _self.gameId : gameId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of TournamentMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchSideCopyWith<$Res> get first {
  
  return $MatchSideCopyWith<$Res>(_self.first, (value) {
    return _then(_self.copyWith(first: value));
  });
}/// Create a copy of TournamentMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchSideCopyWith<$Res> get second {
  
  return $MatchSideCopyWith<$Res>(_self.second, (value) {
    return _then(_self.copyWith(second: value));
  });
}
}

/// @nodoc
mixin _$MatchSide {

 String? get userId; String? get name; int? get score;
/// Create a copy of MatchSide
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchSideCopyWith<MatchSide> get copyWith => _$MatchSideCopyWithImpl<MatchSide>(this as MatchSide, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MatchSide;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchSide&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.score, _this.score) || other.score == _this.score));
}


@override
int get hashCode {
  final _this = this as MatchSide;
  return Object.hash(runtimeType,_this.userId,_this.name,_this.score);
}

@override
String toString() {
  final _this = this as MatchSide;
  return 'MatchSide(userId: ${_this.userId}, name: ${_this.name}, score: ${_this.score})';
}


}

/// @nodoc
abstract mixin class $MatchSideCopyWith<$Res>  {
  factory $MatchSideCopyWith(MatchSide value, $Res Function(MatchSide) _then) = _$MatchSideCopyWithImpl;
@useResult
$Res call({
 String? userId, String? name, int? score
});




}
/// @nodoc
class _$MatchSideCopyWithImpl<$Res>
    implements $MatchSideCopyWith<$Res> {
  _$MatchSideCopyWithImpl(this._self, this._then);

  final MatchSide _self;
  final $Res Function(MatchSide) _then;

/// Create a copy of MatchSide
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = freezed,Object? name = freezed,Object? score = freezed,}) {
  return _then(MatchSide(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchSide].
extension MatchSidePatterns on MatchSide {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchSide value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchSide() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchSide value)  $default,){
final _that = this;
switch (_that) {
case _MatchSide():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchSide value)?  $default,){
final _that = this;
switch (_that) {
case _MatchSide() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? userId,  String? name,  int? score)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchSide() when $default != null:
return $default(_that.userId,_that.name,_that.score);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? userId,  String? name,  int? score)  $default,) {final _that = this;
switch (_that) {
case _MatchSide():
return $default(_that.userId,_that.name,_that.score);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? userId,  String? name,  int? score)?  $default,) {final _that = this;
switch (_that) {
case _MatchSide() when $default != null:
return $default(_that.userId,_that.name,_that.score);case _:
  return null;

}
}

}

/// @nodoc


class _MatchSide implements MatchSide {
  const _MatchSide({this.userId, this.name, this.score});
  

@override final  String? userId;
@override final  String? name;
@override final  int? score;

/// Create a copy of MatchSide
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchSideCopyWith<_MatchSide> get copyWith => __$MatchSideCopyWithImpl<_MatchSide>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchSide&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.score, score) || other.score == score));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,name,score);
}

@override
String toString() {
    return 'MatchSide(userId: $userId, name: $name, score: $score)';
}


}

/// @nodoc
abstract mixin class _$MatchSideCopyWith<$Res> implements $MatchSideCopyWith<$Res> {
  factory _$MatchSideCopyWith(_MatchSide value, $Res Function(_MatchSide) _then) = __$MatchSideCopyWithImpl;
@override @useResult
$Res call({
 String? userId, String? name, int? score
});




}
/// @nodoc
class __$MatchSideCopyWithImpl<$Res>
    implements _$MatchSideCopyWith<$Res> {
  __$MatchSideCopyWithImpl(this._self, this._then);

  final _MatchSide _self;
  final $Res Function(_MatchSide) _then;

/// Create a copy of MatchSide
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = freezed,Object? name = freezed,Object? score = freezed,}) {
  return _then(_MatchSide(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$TournamentSummary {

 Tournament get tournament; int get players;/// This player is in it.
 bool get joined;/// This player has a match to play now.
 bool get isMyTurn;/// The round being played.
 int? get liveRound;/// The round this player went out in.
 int? get outInRound; String? get hostName;
/// Create a copy of TournamentSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TournamentSummaryCopyWith<TournamentSummary> get copyWith => _$TournamentSummaryCopyWithImpl<TournamentSummary>(this as TournamentSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TournamentSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TournamentSummary&&(identical(other.tournament, _this.tournament) || other.tournament == _this.tournament)&&(identical(other.players, _this.players) || other.players == _this.players)&&(identical(other.joined, _this.joined) || other.joined == _this.joined)&&(identical(other.isMyTurn, _this.isMyTurn) || other.isMyTurn == _this.isMyTurn)&&(identical(other.liveRound, _this.liveRound) || other.liveRound == _this.liveRound)&&(identical(other.outInRound, _this.outInRound) || other.outInRound == _this.outInRound)&&(identical(other.hostName, _this.hostName) || other.hostName == _this.hostName));
}


@override
int get hashCode {
  final _this = this as TournamentSummary;
  return Object.hash(runtimeType,_this.tournament,_this.players,_this.joined,_this.isMyTurn,_this.liveRound,_this.outInRound,_this.hostName);
}

@override
String toString() {
  final _this = this as TournamentSummary;
  return 'TournamentSummary(tournament: ${_this.tournament}, players: ${_this.players}, joined: ${_this.joined}, isMyTurn: ${_this.isMyTurn}, liveRound: ${_this.liveRound}, outInRound: ${_this.outInRound}, hostName: ${_this.hostName})';
}


}

/// @nodoc
abstract mixin class $TournamentSummaryCopyWith<$Res>  {
  factory $TournamentSummaryCopyWith(TournamentSummary value, $Res Function(TournamentSummary) _then) = _$TournamentSummaryCopyWithImpl;
@useResult
$Res call({
 Tournament tournament, int players, bool joined, bool isMyTurn, int? liveRound, int? outInRound, String? hostName
});


$TournamentCopyWith<$Res> get tournament;

}
/// @nodoc
class _$TournamentSummaryCopyWithImpl<$Res>
    implements $TournamentSummaryCopyWith<$Res> {
  _$TournamentSummaryCopyWithImpl(this._self, this._then);

  final TournamentSummary _self;
  final $Res Function(TournamentSummary) _then;

/// Create a copy of TournamentSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tournament = null,Object? players = null,Object? joined = null,Object? isMyTurn = null,Object? liveRound = freezed,Object? outInRound = freezed,Object? hostName = freezed,}) {
  return _then(TournamentSummary(
tournament: null == tournament ? _self.tournament : tournament // ignore: cast_nullable_to_non_nullable
as Tournament,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,isMyTurn: null == isMyTurn ? _self.isMyTurn : isMyTurn // ignore: cast_nullable_to_non_nullable
as bool,liveRound: freezed == liveRound ? _self.liveRound : liveRound // ignore: cast_nullable_to_non_nullable
as int?,outInRound: freezed == outInRound ? _self.outInRound : outInRound // ignore: cast_nullable_to_non_nullable
as int?,hostName: freezed == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of TournamentSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TournamentCopyWith<$Res> get tournament {
  
  return $TournamentCopyWith<$Res>(_self.tournament, (value) {
    return _then(_self.copyWith(tournament: value));
  });
}
}


/// Adds pattern-matching-related methods to [TournamentSummary].
extension TournamentSummaryPatterns on TournamentSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TournamentSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TournamentSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TournamentSummary value)  $default,){
final _that = this;
switch (_that) {
case _TournamentSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TournamentSummary value)?  $default,){
final _that = this;
switch (_that) {
case _TournamentSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Tournament tournament,  int players,  bool joined,  bool isMyTurn,  int? liveRound,  int? outInRound,  String? hostName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TournamentSummary() when $default != null:
return $default(_that.tournament,_that.players,_that.joined,_that.isMyTurn,_that.liveRound,_that.outInRound,_that.hostName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Tournament tournament,  int players,  bool joined,  bool isMyTurn,  int? liveRound,  int? outInRound,  String? hostName)  $default,) {final _that = this;
switch (_that) {
case _TournamentSummary():
return $default(_that.tournament,_that.players,_that.joined,_that.isMyTurn,_that.liveRound,_that.outInRound,_that.hostName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Tournament tournament,  int players,  bool joined,  bool isMyTurn,  int? liveRound,  int? outInRound,  String? hostName)?  $default,) {final _that = this;
switch (_that) {
case _TournamentSummary() when $default != null:
return $default(_that.tournament,_that.players,_that.joined,_that.isMyTurn,_that.liveRound,_that.outInRound,_that.hostName);case _:
  return null;

}
}

}

/// @nodoc


class _TournamentSummary implements TournamentSummary {
  const _TournamentSummary({required this.tournament, required this.players, required this.joined, this.isMyTurn = false, this.liveRound, this.outInRound, this.hostName});
  

@override final  Tournament tournament;
@override final  int players;
/// This player is in it.
@override final  bool joined;
/// This player has a match to play now.
@override@JsonKey() final  bool isMyTurn;
/// The round being played.
@override final  int? liveRound;
/// The round this player went out in.
@override final  int? outInRound;
@override final  String? hostName;

/// Create a copy of TournamentSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TournamentSummaryCopyWith<_TournamentSummary> get copyWith => __$TournamentSummaryCopyWithImpl<_TournamentSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TournamentSummary&&(identical(other.tournament, tournament) || other.tournament == tournament)&&(identical(other.players, players) || other.players == players)&&(identical(other.joined, joined) || other.joined == joined)&&(identical(other.isMyTurn, isMyTurn) || other.isMyTurn == isMyTurn)&&(identical(other.liveRound, liveRound) || other.liveRound == liveRound)&&(identical(other.outInRound, outInRound) || other.outInRound == outInRound)&&(identical(other.hostName, hostName) || other.hostName == hostName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tournament,players,joined,isMyTurn,liveRound,outInRound,hostName);
}

@override
String toString() {
    return 'TournamentSummary(tournament: $tournament, players: $players, joined: $joined, isMyTurn: $isMyTurn, liveRound: $liveRound, outInRound: $outInRound, hostName: $hostName)';
}


}

/// @nodoc
abstract mixin class _$TournamentSummaryCopyWith<$Res> implements $TournamentSummaryCopyWith<$Res> {
  factory _$TournamentSummaryCopyWith(_TournamentSummary value, $Res Function(_TournamentSummary) _then) = __$TournamentSummaryCopyWithImpl;
@override @useResult
$Res call({
 Tournament tournament, int players, bool joined, bool isMyTurn, int? liveRound, int? outInRound, String? hostName
});


@override $TournamentCopyWith<$Res> get tournament;

}
/// @nodoc
class __$TournamentSummaryCopyWithImpl<$Res>
    implements _$TournamentSummaryCopyWith<$Res> {
  __$TournamentSummaryCopyWithImpl(this._self, this._then);

  final _TournamentSummary _self;
  final $Res Function(_TournamentSummary) _then;

/// Create a copy of TournamentSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tournament = null,Object? players = null,Object? joined = null,Object? isMyTurn = null,Object? liveRound = freezed,Object? outInRound = freezed,Object? hostName = freezed,}) {
  return _then(_TournamentSummary(
tournament: null == tournament ? _self.tournament : tournament // ignore: cast_nullable_to_non_nullable
as Tournament,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,isMyTurn: null == isMyTurn ? _self.isMyTurn : isMyTurn // ignore: cast_nullable_to_non_nullable
as bool,liveRound: freezed == liveRound ? _self.liveRound : liveRound // ignore: cast_nullable_to_non_nullable
as int?,outInRound: freezed == outInRound ? _self.outInRound : outInRound // ignore: cast_nullable_to_non_nullable
as int?,hostName: freezed == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of TournamentSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TournamentCopyWith<$Res> get tournament {
  
  return $TournamentCopyWith<$Res>(_self.tournament, (value) {
    return _then(_self.copyWith(tournament: value));
  });
}
}

/// @nodoc
mixin _$TournamentPreview {

 String get code; String get name; GameKind get game; GameRules get rules; TournamentFormat get format; TournamentStatus get status; int get players; int get maxPlayers; int get fee; int get pot; bool get joined;/// False for a club tournament between other clubs.
 bool get canJoin; String? get hostName; String? get championName; String? get clubAName; String? get clubBName;
/// Create a copy of TournamentPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TournamentPreviewCopyWith<TournamentPreview> get copyWith => _$TournamentPreviewCopyWithImpl<TournamentPreview>(this as TournamentPreview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TournamentPreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TournamentPreview&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.game, _this.game) || other.game == _this.game)&&(identical(other.rules, _this.rules) || other.rules == _this.rules)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.players, _this.players) || other.players == _this.players)&&(identical(other.maxPlayers, _this.maxPlayers) || other.maxPlayers == _this.maxPlayers)&&(identical(other.fee, _this.fee) || other.fee == _this.fee)&&(identical(other.pot, _this.pot) || other.pot == _this.pot)&&(identical(other.joined, _this.joined) || other.joined == _this.joined)&&(identical(other.canJoin, _this.canJoin) || other.canJoin == _this.canJoin)&&(identical(other.hostName, _this.hostName) || other.hostName == _this.hostName)&&(identical(other.championName, _this.championName) || other.championName == _this.championName)&&(identical(other.clubAName, _this.clubAName) || other.clubAName == _this.clubAName)&&(identical(other.clubBName, _this.clubBName) || other.clubBName == _this.clubBName));
}


@override
int get hashCode {
  final _this = this as TournamentPreview;
  return Object.hash(runtimeType,_this.code,_this.name,_this.game,_this.rules,_this.format,_this.status,_this.players,_this.maxPlayers,_this.fee,_this.pot,_this.joined,_this.canJoin,_this.hostName,_this.championName,_this.clubAName,_this.clubBName);
}

@override
String toString() {
  final _this = this as TournamentPreview;
  return 'TournamentPreview(code: ${_this.code}, name: ${_this.name}, game: ${_this.game}, rules: ${_this.rules}, format: ${_this.format}, status: ${_this.status}, players: ${_this.players}, maxPlayers: ${_this.maxPlayers}, fee: ${_this.fee}, pot: ${_this.pot}, joined: ${_this.joined}, canJoin: ${_this.canJoin}, hostName: ${_this.hostName}, championName: ${_this.championName}, clubAName: ${_this.clubAName}, clubBName: ${_this.clubBName})';
}


}

/// @nodoc
abstract mixin class $TournamentPreviewCopyWith<$Res>  {
  factory $TournamentPreviewCopyWith(TournamentPreview value, $Res Function(TournamentPreview) _then) = _$TournamentPreviewCopyWithImpl;
@useResult
$Res call({
 String code, String name, GameKind game, GameRules rules, TournamentFormat format, TournamentStatus status, int players, int maxPlayers, int fee, int pot, bool joined, bool canJoin, String? hostName, String? championName, String? clubAName, String? clubBName
});


$GameRulesCopyWith<$Res> get rules;

}
/// @nodoc
class _$TournamentPreviewCopyWithImpl<$Res>
    implements $TournamentPreviewCopyWith<$Res> {
  _$TournamentPreviewCopyWithImpl(this._self, this._then);

  final TournamentPreview _self;
  final $Res Function(TournamentPreview) _then;

/// Create a copy of TournamentPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? name = null,Object? game = null,Object? rules = null,Object? format = null,Object? status = null,Object? players = null,Object? maxPlayers = null,Object? fee = null,Object? pot = null,Object? joined = null,Object? canJoin = null,Object? hostName = freezed,Object? championName = freezed,Object? clubAName = freezed,Object? clubBName = freezed,}) {
  return _then(TournamentPreview(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as GameRules,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as TournamentFormat,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TournamentStatus,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,fee: null == fee ? _self.fee : fee // ignore: cast_nullable_to_non_nullable
as int,pot: null == pot ? _self.pot : pot // ignore: cast_nullable_to_non_nullable
as int,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,canJoin: null == canJoin ? _self.canJoin : canJoin // ignore: cast_nullable_to_non_nullable
as bool,hostName: freezed == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String?,championName: freezed == championName ? _self.championName : championName // ignore: cast_nullable_to_non_nullable
as String?,clubAName: freezed == clubAName ? _self.clubAName : clubAName // ignore: cast_nullable_to_non_nullable
as String?,clubBName: freezed == clubBName ? _self.clubBName : clubBName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of TournamentPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get rules {
  
  return $GameRulesCopyWith<$Res>(_self.rules, (value) {
    return _then(_self.copyWith(rules: value));
  });
}
}


/// Adds pattern-matching-related methods to [TournamentPreview].
extension TournamentPreviewPatterns on TournamentPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TournamentPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TournamentPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TournamentPreview value)  $default,){
final _that = this;
switch (_that) {
case _TournamentPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TournamentPreview value)?  $default,){
final _that = this;
switch (_that) {
case _TournamentPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String name,  GameKind game,  GameRules rules,  TournamentFormat format,  TournamentStatus status,  int players,  int maxPlayers,  int fee,  int pot,  bool joined,  bool canJoin,  String? hostName,  String? championName,  String? clubAName,  String? clubBName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TournamentPreview() when $default != null:
return $default(_that.code,_that.name,_that.game,_that.rules,_that.format,_that.status,_that.players,_that.maxPlayers,_that.fee,_that.pot,_that.joined,_that.canJoin,_that.hostName,_that.championName,_that.clubAName,_that.clubBName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String name,  GameKind game,  GameRules rules,  TournamentFormat format,  TournamentStatus status,  int players,  int maxPlayers,  int fee,  int pot,  bool joined,  bool canJoin,  String? hostName,  String? championName,  String? clubAName,  String? clubBName)  $default,) {final _that = this;
switch (_that) {
case _TournamentPreview():
return $default(_that.code,_that.name,_that.game,_that.rules,_that.format,_that.status,_that.players,_that.maxPlayers,_that.fee,_that.pot,_that.joined,_that.canJoin,_that.hostName,_that.championName,_that.clubAName,_that.clubBName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String name,  GameKind game,  GameRules rules,  TournamentFormat format,  TournamentStatus status,  int players,  int maxPlayers,  int fee,  int pot,  bool joined,  bool canJoin,  String? hostName,  String? championName,  String? clubAName,  String? clubBName)?  $default,) {final _that = this;
switch (_that) {
case _TournamentPreview() when $default != null:
return $default(_that.code,_that.name,_that.game,_that.rules,_that.format,_that.status,_that.players,_that.maxPlayers,_that.fee,_that.pot,_that.joined,_that.canJoin,_that.hostName,_that.championName,_that.clubAName,_that.clubBName);case _:
  return null;

}
}

}

/// @nodoc


class _TournamentPreview implements TournamentPreview {
  const _TournamentPreview({required this.code, required this.name, required this.game, required this.rules, required this.format, required this.status, required this.players, required this.maxPlayers, required this.fee, required this.pot, required this.joined, required this.canJoin, this.hostName, this.championName, this.clubAName, this.clubBName});
  

@override final  String code;
@override final  String name;
@override final  GameKind game;
@override final  GameRules rules;
@override final  TournamentFormat format;
@override final  TournamentStatus status;
@override final  int players;
@override final  int maxPlayers;
@override final  int fee;
@override final  int pot;
@override final  bool joined;
/// False for a club tournament between other clubs.
@override final  bool canJoin;
@override final  String? hostName;
@override final  String? championName;
@override final  String? clubAName;
@override final  String? clubBName;

/// Create a copy of TournamentPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TournamentPreviewCopyWith<_TournamentPreview> get copyWith => __$TournamentPreviewCopyWithImpl<_TournamentPreview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TournamentPreview&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.game, game) || other.game == game)&&(identical(other.rules, rules) || other.rules == rules)&&(identical(other.format, format) || other.format == format)&&(identical(other.status, status) || other.status == status)&&(identical(other.players, players) || other.players == players)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.fee, fee) || other.fee == fee)&&(identical(other.pot, pot) || other.pot == pot)&&(identical(other.joined, joined) || other.joined == joined)&&(identical(other.canJoin, canJoin) || other.canJoin == canJoin)&&(identical(other.hostName, hostName) || other.hostName == hostName)&&(identical(other.championName, championName) || other.championName == championName)&&(identical(other.clubAName, clubAName) || other.clubAName == clubAName)&&(identical(other.clubBName, clubBName) || other.clubBName == clubBName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,name,game,rules,format,status,players,maxPlayers,fee,pot,joined,canJoin,hostName,championName,clubAName,clubBName);
}

@override
String toString() {
    return 'TournamentPreview(code: $code, name: $name, game: $game, rules: $rules, format: $format, status: $status, players: $players, maxPlayers: $maxPlayers, fee: $fee, pot: $pot, joined: $joined, canJoin: $canJoin, hostName: $hostName, championName: $championName, clubAName: $clubAName, clubBName: $clubBName)';
}


}

/// @nodoc
abstract mixin class _$TournamentPreviewCopyWith<$Res> implements $TournamentPreviewCopyWith<$Res> {
  factory _$TournamentPreviewCopyWith(_TournamentPreview value, $Res Function(_TournamentPreview) _then) = __$TournamentPreviewCopyWithImpl;
@override @useResult
$Res call({
 String code, String name, GameKind game, GameRules rules, TournamentFormat format, TournamentStatus status, int players, int maxPlayers, int fee, int pot, bool joined, bool canJoin, String? hostName, String? championName, String? clubAName, String? clubBName
});


@override $GameRulesCopyWith<$Res> get rules;

}
/// @nodoc
class __$TournamentPreviewCopyWithImpl<$Res>
    implements _$TournamentPreviewCopyWith<$Res> {
  __$TournamentPreviewCopyWithImpl(this._self, this._then);

  final _TournamentPreview _self;
  final $Res Function(_TournamentPreview) _then;

/// Create a copy of TournamentPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? name = null,Object? game = null,Object? rules = null,Object? format = null,Object? status = null,Object? players = null,Object? maxPlayers = null,Object? fee = null,Object? pot = null,Object? joined = null,Object? canJoin = null,Object? hostName = freezed,Object? championName = freezed,Object? clubAName = freezed,Object? clubBName = freezed,}) {
  return _then(_TournamentPreview(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as GameRules,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as TournamentFormat,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TournamentStatus,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,fee: null == fee ? _self.fee : fee // ignore: cast_nullable_to_non_nullable
as int,pot: null == pot ? _self.pot : pot // ignore: cast_nullable_to_non_nullable
as int,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,canJoin: null == canJoin ? _self.canJoin : canJoin // ignore: cast_nullable_to_non_nullable
as bool,hostName: freezed == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String?,championName: freezed == championName ? _self.championName : championName // ignore: cast_nullable_to_non_nullable
as String?,clubAName: freezed == clubAName ? _self.clubAName : clubAName // ignore: cast_nullable_to_non_nullable
as String?,clubBName: freezed == clubBName ? _self.clubBName : clubBName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of TournamentPreview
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
