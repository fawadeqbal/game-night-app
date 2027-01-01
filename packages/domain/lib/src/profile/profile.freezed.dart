// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Profile {

 String get userId; String get name; String get friendCode;/// Where the photo is stored. `ProfileRepository.photoUrl` makes a link.
 String? get photo;
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileCopyWith<Profile> get copyWith => _$ProfileCopyWithImpl<Profile>(this as Profile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Profile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Profile&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.friendCode, _this.friendCode) || other.friendCode == _this.friendCode)&&(identical(other.photo, _this.photo) || other.photo == _this.photo));
}


@override
int get hashCode {
  final _this = this as Profile;
  return Object.hash(runtimeType,_this.userId,_this.name,_this.friendCode,_this.photo);
}

@override
String toString() {
  final _this = this as Profile;
  return 'Profile(userId: ${_this.userId}, name: ${_this.name}, friendCode: ${_this.friendCode}, photo: ${_this.photo})';
}


}

/// @nodoc
abstract mixin class $ProfileCopyWith<$Res>  {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) _then) = _$ProfileCopyWithImpl;
@useResult
$Res call({
 String userId, String name, String friendCode, String? photo
});




}
/// @nodoc
class _$ProfileCopyWithImpl<$Res>
    implements $ProfileCopyWith<$Res> {
  _$ProfileCopyWithImpl(this._self, this._then);

  final Profile _self;
  final $Res Function(Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? name = null,Object? friendCode = null,Object? photo = freezed,}) {
  return _then(Profile(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,friendCode: null == friendCode ? _self.friendCode : friendCode // ignore: cast_nullable_to_non_nullable
as String,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Profile].
extension ProfilePatterns on Profile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Profile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Profile value)  $default,){
final _that = this;
switch (_that) {
case _Profile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Profile value)?  $default,){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String name,  String friendCode,  String? photo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.userId,_that.name,_that.friendCode,_that.photo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String name,  String friendCode,  String? photo)  $default,) {final _that = this;
switch (_that) {
case _Profile():
return $default(_that.userId,_that.name,_that.friendCode,_that.photo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String name,  String friendCode,  String? photo)?  $default,) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.userId,_that.name,_that.friendCode,_that.photo);case _:
  return null;

}
}

}

/// @nodoc


class _Profile implements Profile {
  const _Profile({required this.userId, required this.name, required this.friendCode, this.photo});
  

@override final  String userId;
@override final  String name;
@override final  String friendCode;
/// Where the photo is stored. `ProfileRepository.photoUrl` makes a link.
@override final  String? photo;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileCopyWith<_Profile> get copyWith => __$ProfileCopyWithImpl<_Profile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Profile&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.friendCode, friendCode) || other.friendCode == friendCode)&&(identical(other.photo, photo) || other.photo == photo));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,name,friendCode,photo);
}

@override
String toString() {
    return 'Profile(userId: $userId, name: $name, friendCode: $friendCode, photo: $photo)';
}


}

/// @nodoc
abstract mixin class _$ProfileCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$ProfileCopyWith(_Profile value, $Res Function(_Profile) _then) = __$ProfileCopyWithImpl;
@override @useResult
$Res call({
 String userId, String name, String friendCode, String? photo
});




}
/// @nodoc
class __$ProfileCopyWithImpl<$Res>
    implements _$ProfileCopyWith<$Res> {
  __$ProfileCopyWithImpl(this._self, this._then);

  final _Profile _self;
  final $Res Function(_Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? name = null,Object? friendCode = null,Object? photo = freezed,}) {
  return _then(_Profile(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,friendCode: null == friendCode ? _self.friendCode : friendCode // ignore: cast_nullable_to_non_nullable
as String,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$PlayRecord {

 int get games; int get wins;
/// Create a copy of PlayRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlayRecordCopyWith<PlayRecord> get copyWith => _$PlayRecordCopyWithImpl<PlayRecord>(this as PlayRecord, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlayRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlayRecord&&(identical(other.games, _this.games) || other.games == _this.games)&&(identical(other.wins, _this.wins) || other.wins == _this.wins));
}


@override
int get hashCode {
  final _this = this as PlayRecord;
  return Object.hash(runtimeType,_this.games,_this.wins);
}

@override
String toString() {
  final _this = this as PlayRecord;
  return 'PlayRecord(games: ${_this.games}, wins: ${_this.wins})';
}


}

/// @nodoc
abstract mixin class $PlayRecordCopyWith<$Res>  {
  factory $PlayRecordCopyWith(PlayRecord value, $Res Function(PlayRecord) _then) = _$PlayRecordCopyWithImpl;
@useResult
$Res call({
 int games, int wins
});




}
/// @nodoc
class _$PlayRecordCopyWithImpl<$Res>
    implements $PlayRecordCopyWith<$Res> {
  _$PlayRecordCopyWithImpl(this._self, this._then);

  final PlayRecord _self;
  final $Res Function(PlayRecord) _then;

/// Create a copy of PlayRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? games = null,Object? wins = null,}) {
  return _then(PlayRecord(
games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,wins: null == wins ? _self.wins : wins // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PlayRecord].
extension PlayRecordPatterns on PlayRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlayRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlayRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlayRecord value)  $default,){
final _that = this;
switch (_that) {
case _PlayRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlayRecord value)?  $default,){
final _that = this;
switch (_that) {
case _PlayRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int games,  int wins)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlayRecord() when $default != null:
return $default(_that.games,_that.wins);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int games,  int wins)  $default,) {final _that = this;
switch (_that) {
case _PlayRecord():
return $default(_that.games,_that.wins);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int games,  int wins)?  $default,) {final _that = this;
switch (_that) {
case _PlayRecord() when $default != null:
return $default(_that.games,_that.wins);case _:
  return null;

}
}

}

/// @nodoc


class _PlayRecord implements PlayRecord {
  const _PlayRecord({this.games = 0, this.wins = 0});
  

@override@JsonKey() final  int games;
@override@JsonKey() final  int wins;

/// Create a copy of PlayRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlayRecordCopyWith<_PlayRecord> get copyWith => __$PlayRecordCopyWithImpl<_PlayRecord>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlayRecord&&(identical(other.games, games) || other.games == games)&&(identical(other.wins, wins) || other.wins == wins));
}


@override
int get hashCode {
    return Object.hash(runtimeType,games,wins);
}

@override
String toString() {
    return 'PlayRecord(games: $games, wins: $wins)';
}


}

/// @nodoc
abstract mixin class _$PlayRecordCopyWith<$Res> implements $PlayRecordCopyWith<$Res> {
  factory _$PlayRecordCopyWith(_PlayRecord value, $Res Function(_PlayRecord) _then) = __$PlayRecordCopyWithImpl;
@override @useResult
$Res call({
 int games, int wins
});




}
/// @nodoc
class __$PlayRecordCopyWithImpl<$Res>
    implements _$PlayRecordCopyWith<$Res> {
  __$PlayRecordCopyWithImpl(this._self, this._then);

  final _PlayRecord _self;
  final $Res Function(_PlayRecord) _then;

/// Create a copy of PlayRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? games = null,Object? wins = null,}) {
  return _then(_PlayRecord(
games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,wins: null == wins ? _self.wins : wins // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$PlayerProfile {

 String get userId; String get name; DateTime get since; Relation get relation;/// Games these two have played in together.
 int get gamesTogether;/// Every game, including those against the computer.
 PlayRecord get all;/// Games with at least one other player. Everything below counts these.
 PlayRecord get withOthers; Map<GameKind, GameStats> get byGame; DiceRecords get dice;/// The longest run of wins, and the games in it.
 int get winStreak; List<String> get winStreakGames; List<RecentGame> get recent; TournamentRecord get tournaments; DateTime? get lastPlayed; String? get photo;
/// Create a copy of PlayerProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlayerProfileCopyWith<PlayerProfile> get copyWith => _$PlayerProfileCopyWithImpl<PlayerProfile>(this as PlayerProfile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlayerProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlayerProfile&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.since, _this.since) || other.since == _this.since)&&(identical(other.relation, _this.relation) || other.relation == _this.relation)&&(identical(other.gamesTogether, _this.gamesTogether) || other.gamesTogether == _this.gamesTogether)&&(identical(other.all, _this.all) || other.all == _this.all)&&(identical(other.withOthers, _this.withOthers) || other.withOthers == _this.withOthers)&&const DeepCollectionEquality().equals(other.byGame, _this.byGame)&&(identical(other.dice, _this.dice) || other.dice == _this.dice)&&(identical(other.winStreak, _this.winStreak) || other.winStreak == _this.winStreak)&&const DeepCollectionEquality().equals(other.winStreakGames, _this.winStreakGames)&&const DeepCollectionEquality().equals(other.recent, _this.recent)&&(identical(other.tournaments, _this.tournaments) || other.tournaments == _this.tournaments)&&(identical(other.lastPlayed, _this.lastPlayed) || other.lastPlayed == _this.lastPlayed)&&(identical(other.photo, _this.photo) || other.photo == _this.photo));
}


@override
int get hashCode {
  final _this = this as PlayerProfile;
  return Object.hash(runtimeType,_this.userId,_this.name,_this.since,_this.relation,_this.gamesTogether,_this.all,_this.withOthers,const DeepCollectionEquality().hash(_this.byGame),_this.dice,_this.winStreak,const DeepCollectionEquality().hash(_this.winStreakGames),const DeepCollectionEquality().hash(_this.recent),_this.tournaments,_this.lastPlayed,_this.photo);
}

@override
String toString() {
  final _this = this as PlayerProfile;
  return 'PlayerProfile(userId: ${_this.userId}, name: ${_this.name}, since: ${_this.since}, relation: ${_this.relation}, gamesTogether: ${_this.gamesTogether}, all: ${_this.all}, withOthers: ${_this.withOthers}, byGame: ${_this.byGame}, dice: ${_this.dice}, winStreak: ${_this.winStreak}, winStreakGames: ${_this.winStreakGames}, recent: ${_this.recent}, tournaments: ${_this.tournaments}, lastPlayed: ${_this.lastPlayed}, photo: ${_this.photo})';
}


}

/// @nodoc
abstract mixin class $PlayerProfileCopyWith<$Res>  {
  factory $PlayerProfileCopyWith(PlayerProfile value, $Res Function(PlayerProfile) _then) = _$PlayerProfileCopyWithImpl;
@useResult
$Res call({
 String userId, String name, DateTime since, Relation relation, int gamesTogether, PlayRecord all, PlayRecord withOthers, Map<GameKind, GameStats> byGame, DiceRecords dice, int winStreak, List<String> winStreakGames, List<RecentGame> recent, TournamentRecord tournaments, DateTime? lastPlayed, String? photo
});


$PlayRecordCopyWith<$Res> get all;$PlayRecordCopyWith<$Res> get withOthers;$DiceRecordsCopyWith<$Res> get dice;$TournamentRecordCopyWith<$Res> get tournaments;

}
/// @nodoc
class _$PlayerProfileCopyWithImpl<$Res>
    implements $PlayerProfileCopyWith<$Res> {
  _$PlayerProfileCopyWithImpl(this._self, this._then);

  final PlayerProfile _self;
  final $Res Function(PlayerProfile) _then;

/// Create a copy of PlayerProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? name = null,Object? since = null,Object? relation = null,Object? gamesTogether = null,Object? all = null,Object? withOthers = null,Object? byGame = null,Object? dice = null,Object? winStreak = null,Object? winStreakGames = null,Object? recent = null,Object? tournaments = null,Object? lastPlayed = freezed,Object? photo = freezed,}) {
  return _then(PlayerProfile(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,since: null == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime,relation: null == relation ? _self.relation : relation // ignore: cast_nullable_to_non_nullable
as Relation,gamesTogether: null == gamesTogether ? _self.gamesTogether : gamesTogether // ignore: cast_nullable_to_non_nullable
as int,all: null == all ? _self.all : all // ignore: cast_nullable_to_non_nullable
as PlayRecord,withOthers: null == withOthers ? _self.withOthers : withOthers // ignore: cast_nullable_to_non_nullable
as PlayRecord,byGame: null == byGame ? _self.byGame : byGame // ignore: cast_nullable_to_non_nullable
as Map<GameKind, GameStats>,dice: null == dice ? _self.dice : dice // ignore: cast_nullable_to_non_nullable
as DiceRecords,winStreak: null == winStreak ? _self.winStreak : winStreak // ignore: cast_nullable_to_non_nullable
as int,winStreakGames: null == winStreakGames ? _self.winStreakGames : winStreakGames // ignore: cast_nullable_to_non_nullable
as List<String>,recent: null == recent ? _self.recent : recent // ignore: cast_nullable_to_non_nullable
as List<RecentGame>,tournaments: null == tournaments ? _self.tournaments : tournaments // ignore: cast_nullable_to_non_nullable
as TournamentRecord,lastPlayed: freezed == lastPlayed ? _self.lastPlayed : lastPlayed // ignore: cast_nullable_to_non_nullable
as DateTime?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PlayerProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlayRecordCopyWith<$Res> get all {
  
  return $PlayRecordCopyWith<$Res>(_self.all, (value) {
    return _then(_self.copyWith(all: value));
  });
}/// Create a copy of PlayerProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlayRecordCopyWith<$Res> get withOthers {
  
  return $PlayRecordCopyWith<$Res>(_self.withOthers, (value) {
    return _then(_self.copyWith(withOthers: value));
  });
}/// Create a copy of PlayerProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiceRecordsCopyWith<$Res> get dice {
  
  return $DiceRecordsCopyWith<$Res>(_self.dice, (value) {
    return _then(_self.copyWith(dice: value));
  });
}/// Create a copy of PlayerProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TournamentRecordCopyWith<$Res> get tournaments {
  
  return $TournamentRecordCopyWith<$Res>(_self.tournaments, (value) {
    return _then(_self.copyWith(tournaments: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlayerProfile].
extension PlayerProfilePatterns on PlayerProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlayerProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlayerProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlayerProfile value)  $default,){
final _that = this;
switch (_that) {
case _PlayerProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlayerProfile value)?  $default,){
final _that = this;
switch (_that) {
case _PlayerProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String name,  DateTime since,  Relation relation,  int gamesTogether,  PlayRecord all,  PlayRecord withOthers,  Map<GameKind, GameStats> byGame,  DiceRecords dice,  int winStreak,  List<String> winStreakGames,  List<RecentGame> recent,  TournamentRecord tournaments,  DateTime? lastPlayed,  String? photo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlayerProfile() when $default != null:
return $default(_that.userId,_that.name,_that.since,_that.relation,_that.gamesTogether,_that.all,_that.withOthers,_that.byGame,_that.dice,_that.winStreak,_that.winStreakGames,_that.recent,_that.tournaments,_that.lastPlayed,_that.photo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String name,  DateTime since,  Relation relation,  int gamesTogether,  PlayRecord all,  PlayRecord withOthers,  Map<GameKind, GameStats> byGame,  DiceRecords dice,  int winStreak,  List<String> winStreakGames,  List<RecentGame> recent,  TournamentRecord tournaments,  DateTime? lastPlayed,  String? photo)  $default,) {final _that = this;
switch (_that) {
case _PlayerProfile():
return $default(_that.userId,_that.name,_that.since,_that.relation,_that.gamesTogether,_that.all,_that.withOthers,_that.byGame,_that.dice,_that.winStreak,_that.winStreakGames,_that.recent,_that.tournaments,_that.lastPlayed,_that.photo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String name,  DateTime since,  Relation relation,  int gamesTogether,  PlayRecord all,  PlayRecord withOthers,  Map<GameKind, GameStats> byGame,  DiceRecords dice,  int winStreak,  List<String> winStreakGames,  List<RecentGame> recent,  TournamentRecord tournaments,  DateTime? lastPlayed,  String? photo)?  $default,) {final _that = this;
switch (_that) {
case _PlayerProfile() when $default != null:
return $default(_that.userId,_that.name,_that.since,_that.relation,_that.gamesTogether,_that.all,_that.withOthers,_that.byGame,_that.dice,_that.winStreak,_that.winStreakGames,_that.recent,_that.tournaments,_that.lastPlayed,_that.photo);case _:
  return null;

}
}

}

/// @nodoc


class _PlayerProfile implements PlayerProfile {
  const _PlayerProfile({required this.userId, required this.name, required this.since, required this.relation, required this.gamesTogether, required this.all, required this.withOthers, required  Map<GameKind, GameStats> byGame, required this.dice, required this.winStreak, required  List<String> winStreakGames, required  List<RecentGame> recent, required this.tournaments, this.lastPlayed, this.photo}): _byGame = byGame,_winStreakGames = winStreakGames,_recent = recent;
  

@override final  String userId;
@override final  String name;
@override final  DateTime since;
@override final  Relation relation;
/// Games these two have played in together.
@override final  int gamesTogether;
/// Every game, including those against the computer.
@override final  PlayRecord all;
/// Games with at least one other player. Everything below counts these.
@override final  PlayRecord withOthers;
 final  Map<GameKind, GameStats> _byGame;
@override Map<GameKind, GameStats> get byGame {
  if (_byGame is EqualUnmodifiableMapView) return _byGame;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_byGame);
}

@override final  DiceRecords dice;
/// The longest run of wins, and the games in it.
@override final  int winStreak;
 final  List<String> _winStreakGames;
@override List<String> get winStreakGames {
  if (_winStreakGames is EqualUnmodifiableListView) return _winStreakGames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_winStreakGames);
}

 final  List<RecentGame> _recent;
@override List<RecentGame> get recent {
  if (_recent is EqualUnmodifiableListView) return _recent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recent);
}

@override final  TournamentRecord tournaments;
@override final  DateTime? lastPlayed;
@override final  String? photo;

/// Create a copy of PlayerProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlayerProfileCopyWith<_PlayerProfile> get copyWith => __$PlayerProfileCopyWithImpl<_PlayerProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlayerProfile&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.since, since) || other.since == since)&&(identical(other.relation, relation) || other.relation == relation)&&(identical(other.gamesTogether, gamesTogether) || other.gamesTogether == gamesTogether)&&(identical(other.all, all) || other.all == all)&&(identical(other.withOthers, withOthers) || other.withOthers == withOthers)&&const DeepCollectionEquality().equals(other.byGame, _byGame)&&(identical(other.dice, dice) || other.dice == dice)&&(identical(other.winStreak, winStreak) || other.winStreak == winStreak)&&const DeepCollectionEquality().equals(other.winStreakGames, _winStreakGames)&&const DeepCollectionEquality().equals(other.recent, _recent)&&(identical(other.tournaments, tournaments) || other.tournaments == tournaments)&&(identical(other.lastPlayed, lastPlayed) || other.lastPlayed == lastPlayed)&&(identical(other.photo, photo) || other.photo == photo));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,name,since,relation,gamesTogether,all,withOthers,const DeepCollectionEquality().hash(_byGame),dice,winStreak,const DeepCollectionEquality().hash(_winStreakGames),const DeepCollectionEquality().hash(_recent),tournaments,lastPlayed,photo);
}

@override
String toString() {
    return 'PlayerProfile(userId: $userId, name: $name, since: $since, relation: $relation, gamesTogether: $gamesTogether, all: $all, withOthers: $withOthers, byGame: $byGame, dice: $dice, winStreak: $winStreak, winStreakGames: $winStreakGames, recent: $recent, tournaments: $tournaments, lastPlayed: $lastPlayed, photo: $photo)';
}


}

/// @nodoc
abstract mixin class _$PlayerProfileCopyWith<$Res> implements $PlayerProfileCopyWith<$Res> {
  factory _$PlayerProfileCopyWith(_PlayerProfile value, $Res Function(_PlayerProfile) _then) = __$PlayerProfileCopyWithImpl;
@override @useResult
$Res call({
 String userId, String name, DateTime since, Relation relation, int gamesTogether, PlayRecord all, PlayRecord withOthers, Map<GameKind, GameStats> byGame, DiceRecords dice, int winStreak, List<String> winStreakGames, List<RecentGame> recent, TournamentRecord tournaments, DateTime? lastPlayed, String? photo
});


@override $PlayRecordCopyWith<$Res> get all;@override $PlayRecordCopyWith<$Res> get withOthers;@override $DiceRecordsCopyWith<$Res> get dice;@override $TournamentRecordCopyWith<$Res> get tournaments;

}
/// @nodoc
class __$PlayerProfileCopyWithImpl<$Res>
    implements _$PlayerProfileCopyWith<$Res> {
  __$PlayerProfileCopyWithImpl(this._self, this._then);

  final _PlayerProfile _self;
  final $Res Function(_PlayerProfile) _then;

/// Create a copy of PlayerProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? name = null,Object? since = null,Object? relation = null,Object? gamesTogether = null,Object? all = null,Object? withOthers = null,Object? byGame = null,Object? dice = null,Object? winStreak = null,Object? winStreakGames = null,Object? recent = null,Object? tournaments = null,Object? lastPlayed = freezed,Object? photo = freezed,}) {
  return _then(_PlayerProfile(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,since: null == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime,relation: null == relation ? _self.relation : relation // ignore: cast_nullable_to_non_nullable
as Relation,gamesTogether: null == gamesTogether ? _self.gamesTogether : gamesTogether // ignore: cast_nullable_to_non_nullable
as int,all: null == all ? _self.all : all // ignore: cast_nullable_to_non_nullable
as PlayRecord,withOthers: null == withOthers ? _self.withOthers : withOthers // ignore: cast_nullable_to_non_nullable
as PlayRecord,byGame: null == byGame ? _self._byGame : byGame // ignore: cast_nullable_to_non_nullable
as Map<GameKind, GameStats>,dice: null == dice ? _self.dice : dice // ignore: cast_nullable_to_non_nullable
as DiceRecords,winStreak: null == winStreak ? _self.winStreak : winStreak // ignore: cast_nullable_to_non_nullable
as int,winStreakGames: null == winStreakGames ? _self._winStreakGames : winStreakGames // ignore: cast_nullable_to_non_nullable
as List<String>,recent: null == recent ? _self._recent : recent // ignore: cast_nullable_to_non_nullable
as List<RecentGame>,tournaments: null == tournaments ? _self.tournaments : tournaments // ignore: cast_nullable_to_non_nullable
as TournamentRecord,lastPlayed: freezed == lastPlayed ? _self.lastPlayed : lastPlayed // ignore: cast_nullable_to_non_nullable
as DateTime?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PlayerProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlayRecordCopyWith<$Res> get all {
  
  return $PlayRecordCopyWith<$Res>(_self.all, (value) {
    return _then(_self.copyWith(all: value));
  });
}/// Create a copy of PlayerProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlayRecordCopyWith<$Res> get withOthers {
  
  return $PlayRecordCopyWith<$Res>(_self.withOthers, (value) {
    return _then(_self.copyWith(withOthers: value));
  });
}/// Create a copy of PlayerProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiceRecordsCopyWith<$Res> get dice {
  
  return $DiceRecordsCopyWith<$Res>(_self.dice, (value) {
    return _then(_self.copyWith(dice: value));
  });
}/// Create a copy of PlayerProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TournamentRecordCopyWith<$Res> get tournaments {
  
  return $TournamentRecordCopyWith<$Res>(_self.tournaments, (value) {
    return _then(_self.copyWith(tournaments: value));
  });
}
}

/// @nodoc
mixin _$GameStats {

 PlayRecord get record; int get best; double get average; int get points; String? get bestGameId;
/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameStatsCopyWith<GameStats> get copyWith => _$GameStatsCopyWithImpl<GameStats>(this as GameStats, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GameStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameStats&&(identical(other.record, _this.record) || other.record == _this.record)&&(identical(other.best, _this.best) || other.best == _this.best)&&(identical(other.average, _this.average) || other.average == _this.average)&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.bestGameId, _this.bestGameId) || other.bestGameId == _this.bestGameId));
}


@override
int get hashCode {
  final _this = this as GameStats;
  return Object.hash(runtimeType,_this.record,_this.best,_this.average,_this.points,_this.bestGameId);
}

@override
String toString() {
  final _this = this as GameStats;
  return 'GameStats(record: ${_this.record}, best: ${_this.best}, average: ${_this.average}, points: ${_this.points}, bestGameId: ${_this.bestGameId})';
}


}

/// @nodoc
abstract mixin class $GameStatsCopyWith<$Res>  {
  factory $GameStatsCopyWith(GameStats value, $Res Function(GameStats) _then) = _$GameStatsCopyWithImpl;
@useResult
$Res call({
 PlayRecord record, int best, double average, int points, String? bestGameId
});


$PlayRecordCopyWith<$Res> get record;

}
/// @nodoc
class _$GameStatsCopyWithImpl<$Res>
    implements $GameStatsCopyWith<$Res> {
  _$GameStatsCopyWithImpl(this._self, this._then);

  final GameStats _self;
  final $Res Function(GameStats) _then;

/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? record = null,Object? best = null,Object? average = null,Object? points = null,Object? bestGameId = freezed,}) {
  return _then(GameStats(
record: null == record ? _self.record : record // ignore: cast_nullable_to_non_nullable
as PlayRecord,best: null == best ? _self.best : best // ignore: cast_nullable_to_non_nullable
as int,average: null == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,bestGameId: freezed == bestGameId ? _self.bestGameId : bestGameId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlayRecordCopyWith<$Res> get record {
  
  return $PlayRecordCopyWith<$Res>(_self.record, (value) {
    return _then(_self.copyWith(record: value));
  });
}
}


/// Adds pattern-matching-related methods to [GameStats].
extension GameStatsPatterns on GameStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameStats value)  $default,){
final _that = this;
switch (_that) {
case _GameStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameStats value)?  $default,){
final _that = this;
switch (_that) {
case _GameStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PlayRecord record,  int best,  double average,  int points,  String? bestGameId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameStats() when $default != null:
return $default(_that.record,_that.best,_that.average,_that.points,_that.bestGameId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PlayRecord record,  int best,  double average,  int points,  String? bestGameId)  $default,) {final _that = this;
switch (_that) {
case _GameStats():
return $default(_that.record,_that.best,_that.average,_that.points,_that.bestGameId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PlayRecord record,  int best,  double average,  int points,  String? bestGameId)?  $default,) {final _that = this;
switch (_that) {
case _GameStats() when $default != null:
return $default(_that.record,_that.best,_that.average,_that.points,_that.bestGameId);case _:
  return null;

}
}

}

/// @nodoc


class _GameStats implements GameStats {
  const _GameStats({required this.record, required this.best, required this.average, required this.points, this.bestGameId});
  

@override final  PlayRecord record;
@override final  int best;
@override final  double average;
@override final  int points;
@override final  String? bestGameId;

/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameStatsCopyWith<_GameStats> get copyWith => __$GameStatsCopyWithImpl<_GameStats>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameStats&&(identical(other.record, record) || other.record == record)&&(identical(other.best, best) || other.best == best)&&(identical(other.average, average) || other.average == average)&&(identical(other.points, points) || other.points == points)&&(identical(other.bestGameId, bestGameId) || other.bestGameId == bestGameId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,record,best,average,points,bestGameId);
}

@override
String toString() {
    return 'GameStats(record: $record, best: $best, average: $average, points: $points, bestGameId: $bestGameId)';
}


}

/// @nodoc
abstract mixin class _$GameStatsCopyWith<$Res> implements $GameStatsCopyWith<$Res> {
  factory _$GameStatsCopyWith(_GameStats value, $Res Function(_GameStats) _then) = __$GameStatsCopyWithImpl;
@override @useResult
$Res call({
 PlayRecord record, int best, double average, int points, String? bestGameId
});


@override $PlayRecordCopyWith<$Res> get record;

}
/// @nodoc
class __$GameStatsCopyWithImpl<$Res>
    implements _$GameStatsCopyWith<$Res> {
  __$GameStatsCopyWithImpl(this._self, this._then);

  final _GameStats _self;
  final $Res Function(_GameStats) _then;

/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? record = null,Object? best = null,Object? average = null,Object? points = null,Object? bestGameId = freezed,}) {
  return _then(_GameStats(
record: null == record ? _self.record : record // ignore: cast_nullable_to_non_nullable
as PlayRecord,best: null == best ? _self.best : best // ignore: cast_nullable_to_non_nullable
as int,average: null == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,bestGameId: freezed == bestGameId ? _self.bestGameId : bestGameId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlayRecordCopyWith<$Res> get record {
  
  return $PlayRecordCopyWith<$Res>(_self.record, (value) {
    return _then(_self.copyWith(record: value));
  });
}
}

/// @nodoc
mixin _$DiceRecords {

 int get bestResult; int get longestChain; int get chains; int get cancels; String? get bestResultGameId;
/// Create a copy of DiceRecords
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiceRecordsCopyWith<DiceRecords> get copyWith => _$DiceRecordsCopyWithImpl<DiceRecords>(this as DiceRecords, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DiceRecords;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiceRecords&&(identical(other.bestResult, _this.bestResult) || other.bestResult == _this.bestResult)&&(identical(other.longestChain, _this.longestChain) || other.longestChain == _this.longestChain)&&(identical(other.chains, _this.chains) || other.chains == _this.chains)&&(identical(other.cancels, _this.cancels) || other.cancels == _this.cancels)&&(identical(other.bestResultGameId, _this.bestResultGameId) || other.bestResultGameId == _this.bestResultGameId));
}


@override
int get hashCode {
  final _this = this as DiceRecords;
  return Object.hash(runtimeType,_this.bestResult,_this.longestChain,_this.chains,_this.cancels,_this.bestResultGameId);
}

@override
String toString() {
  final _this = this as DiceRecords;
  return 'DiceRecords(bestResult: ${_this.bestResult}, longestChain: ${_this.longestChain}, chains: ${_this.chains}, cancels: ${_this.cancels}, bestResultGameId: ${_this.bestResultGameId})';
}


}

/// @nodoc
abstract mixin class $DiceRecordsCopyWith<$Res>  {
  factory $DiceRecordsCopyWith(DiceRecords value, $Res Function(DiceRecords) _then) = _$DiceRecordsCopyWithImpl;
@useResult
$Res call({
 int bestResult, int longestChain, int chains, int cancels, String? bestResultGameId
});




}
/// @nodoc
class _$DiceRecordsCopyWithImpl<$Res>
    implements $DiceRecordsCopyWith<$Res> {
  _$DiceRecordsCopyWithImpl(this._self, this._then);

  final DiceRecords _self;
  final $Res Function(DiceRecords) _then;

/// Create a copy of DiceRecords
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bestResult = null,Object? longestChain = null,Object? chains = null,Object? cancels = null,Object? bestResultGameId = freezed,}) {
  return _then(DiceRecords(
bestResult: null == bestResult ? _self.bestResult : bestResult // ignore: cast_nullable_to_non_nullable
as int,longestChain: null == longestChain ? _self.longestChain : longestChain // ignore: cast_nullable_to_non_nullable
as int,chains: null == chains ? _self.chains : chains // ignore: cast_nullable_to_non_nullable
as int,cancels: null == cancels ? _self.cancels : cancels // ignore: cast_nullable_to_non_nullable
as int,bestResultGameId: freezed == bestResultGameId ? _self.bestResultGameId : bestResultGameId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DiceRecords].
extension DiceRecordsPatterns on DiceRecords {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiceRecords value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiceRecords() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiceRecords value)  $default,){
final _that = this;
switch (_that) {
case _DiceRecords():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiceRecords value)?  $default,){
final _that = this;
switch (_that) {
case _DiceRecords() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int bestResult,  int longestChain,  int chains,  int cancels,  String? bestResultGameId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiceRecords() when $default != null:
return $default(_that.bestResult,_that.longestChain,_that.chains,_that.cancels,_that.bestResultGameId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int bestResult,  int longestChain,  int chains,  int cancels,  String? bestResultGameId)  $default,) {final _that = this;
switch (_that) {
case _DiceRecords():
return $default(_that.bestResult,_that.longestChain,_that.chains,_that.cancels,_that.bestResultGameId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int bestResult,  int longestChain,  int chains,  int cancels,  String? bestResultGameId)?  $default,) {final _that = this;
switch (_that) {
case _DiceRecords() when $default != null:
return $default(_that.bestResult,_that.longestChain,_that.chains,_that.cancels,_that.bestResultGameId);case _:
  return null;

}
}

}

/// @nodoc


class _DiceRecords implements DiceRecords {
  const _DiceRecords({this.bestResult = 0, this.longestChain = 0, this.chains = 0, this.cancels = 0, this.bestResultGameId});
  

@override@JsonKey() final  int bestResult;
@override@JsonKey() final  int longestChain;
@override@JsonKey() final  int chains;
@override@JsonKey() final  int cancels;
@override final  String? bestResultGameId;

/// Create a copy of DiceRecords
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiceRecordsCopyWith<_DiceRecords> get copyWith => __$DiceRecordsCopyWithImpl<_DiceRecords>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiceRecords&&(identical(other.bestResult, bestResult) || other.bestResult == bestResult)&&(identical(other.longestChain, longestChain) || other.longestChain == longestChain)&&(identical(other.chains, chains) || other.chains == chains)&&(identical(other.cancels, cancels) || other.cancels == cancels)&&(identical(other.bestResultGameId, bestResultGameId) || other.bestResultGameId == bestResultGameId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,bestResult,longestChain,chains,cancels,bestResultGameId);
}

@override
String toString() {
    return 'DiceRecords(bestResult: $bestResult, longestChain: $longestChain, chains: $chains, cancels: $cancels, bestResultGameId: $bestResultGameId)';
}


}

/// @nodoc
abstract mixin class _$DiceRecordsCopyWith<$Res> implements $DiceRecordsCopyWith<$Res> {
  factory _$DiceRecordsCopyWith(_DiceRecords value, $Res Function(_DiceRecords) _then) = __$DiceRecordsCopyWithImpl;
@override @useResult
$Res call({
 int bestResult, int longestChain, int chains, int cancels, String? bestResultGameId
});




}
/// @nodoc
class __$DiceRecordsCopyWithImpl<$Res>
    implements _$DiceRecordsCopyWith<$Res> {
  __$DiceRecordsCopyWithImpl(this._self, this._then);

  final _DiceRecords _self;
  final $Res Function(_DiceRecords) _then;

/// Create a copy of DiceRecords
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bestResult = null,Object? longestChain = null,Object? chains = null,Object? cancels = null,Object? bestResultGameId = freezed,}) {
  return _then(_DiceRecords(
bestResult: null == bestResult ? _self.bestResult : bestResult // ignore: cast_nullable_to_non_nullable
as int,longestChain: null == longestChain ? _self.longestChain : longestChain // ignore: cast_nullable_to_non_nullable
as int,chains: null == chains ? _self.chains : chains // ignore: cast_nullable_to_non_nullable
as int,cancels: null == cancels ? _self.cancels : cancels // ignore: cast_nullable_to_non_nullable
as int,bestResultGameId: freezed == bestResultGameId ? _self.bestResultGameId : bestResultGameId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$RecentGame {

 String get id; GameKind get game; int get rank; int get players; int get score; DateTime get at;
/// Create a copy of RecentGame
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecentGameCopyWith<RecentGame> get copyWith => _$RecentGameCopyWithImpl<RecentGame>(this as RecentGame, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecentGame;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecentGame&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.game, _this.game) || other.game == _this.game)&&(identical(other.rank, _this.rank) || other.rank == _this.rank)&&(identical(other.players, _this.players) || other.players == _this.players)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.at, _this.at) || other.at == _this.at));
}


@override
int get hashCode {
  final _this = this as RecentGame;
  return Object.hash(runtimeType,_this.id,_this.game,_this.rank,_this.players,_this.score,_this.at);
}

@override
String toString() {
  final _this = this as RecentGame;
  return 'RecentGame(id: ${_this.id}, game: ${_this.game}, rank: ${_this.rank}, players: ${_this.players}, score: ${_this.score}, at: ${_this.at})';
}


}

/// @nodoc
abstract mixin class $RecentGameCopyWith<$Res>  {
  factory $RecentGameCopyWith(RecentGame value, $Res Function(RecentGame) _then) = _$RecentGameCopyWithImpl;
@useResult
$Res call({
 String id, GameKind game, int rank, int players, int score, DateTime at
});




}
/// @nodoc
class _$RecentGameCopyWithImpl<$Res>
    implements $RecentGameCopyWith<$Res> {
  _$RecentGameCopyWithImpl(this._self, this._then);

  final RecentGame _self;
  final $Res Function(RecentGame) _then;

/// Create a copy of RecentGame
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? game = null,Object? rank = null,Object? players = null,Object? score = null,Object? at = null,}) {
  return _then(RecentGame(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [RecentGame].
extension RecentGamePatterns on RecentGame {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecentGame value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecentGame() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecentGame value)  $default,){
final _that = this;
switch (_that) {
case _RecentGame():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecentGame value)?  $default,){
final _that = this;
switch (_that) {
case _RecentGame() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  GameKind game,  int rank,  int players,  int score,  DateTime at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecentGame() when $default != null:
return $default(_that.id,_that.game,_that.rank,_that.players,_that.score,_that.at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  GameKind game,  int rank,  int players,  int score,  DateTime at)  $default,) {final _that = this;
switch (_that) {
case _RecentGame():
return $default(_that.id,_that.game,_that.rank,_that.players,_that.score,_that.at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  GameKind game,  int rank,  int players,  int score,  DateTime at)?  $default,) {final _that = this;
switch (_that) {
case _RecentGame() when $default != null:
return $default(_that.id,_that.game,_that.rank,_that.players,_that.score,_that.at);case _:
  return null;

}
}

}

/// @nodoc


class _RecentGame extends RecentGame {
  const _RecentGame({required this.id, required this.game, required this.rank, required this.players, required this.score, required this.at}): super._();
  

@override final  String id;
@override final  GameKind game;
@override final  int rank;
@override final  int players;
@override final  int score;
@override final  DateTime at;

/// Create a copy of RecentGame
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecentGameCopyWith<_RecentGame> get copyWith => __$RecentGameCopyWithImpl<_RecentGame>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecentGame&&(identical(other.id, id) || other.id == id)&&(identical(other.game, game) || other.game == game)&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.players, players) || other.players == players)&&(identical(other.score, score) || other.score == score)&&(identical(other.at, at) || other.at == at));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,game,rank,players,score,at);
}

@override
String toString() {
    return 'RecentGame(id: $id, game: $game, rank: $rank, players: $players, score: $score, at: $at)';
}


}

/// @nodoc
abstract mixin class _$RecentGameCopyWith<$Res> implements $RecentGameCopyWith<$Res> {
  factory _$RecentGameCopyWith(_RecentGame value, $Res Function(_RecentGame) _then) = __$RecentGameCopyWithImpl;
@override @useResult
$Res call({
 String id, GameKind game, int rank, int players, int score, DateTime at
});




}
/// @nodoc
class __$RecentGameCopyWithImpl<$Res>
    implements _$RecentGameCopyWith<$Res> {
  __$RecentGameCopyWithImpl(this._self, this._then);

  final _RecentGame _self;
  final $Res Function(_RecentGame) _then;

/// Create a copy of RecentGame
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? game = null,Object? rank = null,Object? players = null,Object? score = null,Object? at = null,}) {
  return _then(_RecentGame(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$TournamentRecord {

 int get played; List<PastTournament> get won;/// Finals lost.
 List<PastTournament> get finals; List<PastTournament> get semifinals; List<PastTournament> get all;
/// Create a copy of TournamentRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TournamentRecordCopyWith<TournamentRecord> get copyWith => _$TournamentRecordCopyWithImpl<TournamentRecord>(this as TournamentRecord, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TournamentRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TournamentRecord&&(identical(other.played, _this.played) || other.played == _this.played)&&const DeepCollectionEquality().equals(other.won, _this.won)&&const DeepCollectionEquality().equals(other.finals, _this.finals)&&const DeepCollectionEquality().equals(other.semifinals, _this.semifinals)&&const DeepCollectionEquality().equals(other.all, _this.all));
}


@override
int get hashCode {
  final _this = this as TournamentRecord;
  return Object.hash(runtimeType,_this.played,const DeepCollectionEquality().hash(_this.won),const DeepCollectionEquality().hash(_this.finals),const DeepCollectionEquality().hash(_this.semifinals),const DeepCollectionEquality().hash(_this.all));
}

@override
String toString() {
  final _this = this as TournamentRecord;
  return 'TournamentRecord(played: ${_this.played}, won: ${_this.won}, finals: ${_this.finals}, semifinals: ${_this.semifinals}, all: ${_this.all})';
}


}

/// @nodoc
abstract mixin class $TournamentRecordCopyWith<$Res>  {
  factory $TournamentRecordCopyWith(TournamentRecord value, $Res Function(TournamentRecord) _then) = _$TournamentRecordCopyWithImpl;
@useResult
$Res call({
 int played, List<PastTournament> won, List<PastTournament> finals, List<PastTournament> semifinals, List<PastTournament> all
});




}
/// @nodoc
class _$TournamentRecordCopyWithImpl<$Res>
    implements $TournamentRecordCopyWith<$Res> {
  _$TournamentRecordCopyWithImpl(this._self, this._then);

  final TournamentRecord _self;
  final $Res Function(TournamentRecord) _then;

/// Create a copy of TournamentRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? played = null,Object? won = null,Object? finals = null,Object? semifinals = null,Object? all = null,}) {
  return _then(TournamentRecord(
played: null == played ? _self.played : played // ignore: cast_nullable_to_non_nullable
as int,won: null == won ? _self.won : won // ignore: cast_nullable_to_non_nullable
as List<PastTournament>,finals: null == finals ? _self.finals : finals // ignore: cast_nullable_to_non_nullable
as List<PastTournament>,semifinals: null == semifinals ? _self.semifinals : semifinals // ignore: cast_nullable_to_non_nullable
as List<PastTournament>,all: null == all ? _self.all : all // ignore: cast_nullable_to_non_nullable
as List<PastTournament>,
  ));
}

}


/// Adds pattern-matching-related methods to [TournamentRecord].
extension TournamentRecordPatterns on TournamentRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TournamentRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TournamentRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TournamentRecord value)  $default,){
final _that = this;
switch (_that) {
case _TournamentRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TournamentRecord value)?  $default,){
final _that = this;
switch (_that) {
case _TournamentRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int played,  List<PastTournament> won,  List<PastTournament> finals,  List<PastTournament> semifinals,  List<PastTournament> all)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TournamentRecord() when $default != null:
return $default(_that.played,_that.won,_that.finals,_that.semifinals,_that.all);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int played,  List<PastTournament> won,  List<PastTournament> finals,  List<PastTournament> semifinals,  List<PastTournament> all)  $default,) {final _that = this;
switch (_that) {
case _TournamentRecord():
return $default(_that.played,_that.won,_that.finals,_that.semifinals,_that.all);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int played,  List<PastTournament> won,  List<PastTournament> finals,  List<PastTournament> semifinals,  List<PastTournament> all)?  $default,) {final _that = this;
switch (_that) {
case _TournamentRecord() when $default != null:
return $default(_that.played,_that.won,_that.finals,_that.semifinals,_that.all);case _:
  return null;

}
}

}

/// @nodoc


class _TournamentRecord implements TournamentRecord {
  const _TournamentRecord({this.played = 0,  List<PastTournament> won = const <PastTournament>[],  List<PastTournament> finals = const <PastTournament>[],  List<PastTournament> semifinals = const <PastTournament>[],  List<PastTournament> all = const <PastTournament>[]}): _won = won,_finals = finals,_semifinals = semifinals,_all = all;
  

@override@JsonKey() final  int played;
 final  List<PastTournament> _won;
@override@JsonKey() List<PastTournament> get won {
  if (_won is EqualUnmodifiableListView) return _won;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_won);
}

/// Finals lost.
 final  List<PastTournament> _finals;
/// Finals lost.
@override@JsonKey() List<PastTournament> get finals {
  if (_finals is EqualUnmodifiableListView) return _finals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_finals);
}

 final  List<PastTournament> _semifinals;
@override@JsonKey() List<PastTournament> get semifinals {
  if (_semifinals is EqualUnmodifiableListView) return _semifinals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_semifinals);
}

 final  List<PastTournament> _all;
@override@JsonKey() List<PastTournament> get all {
  if (_all is EqualUnmodifiableListView) return _all;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_all);
}


/// Create a copy of TournamentRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TournamentRecordCopyWith<_TournamentRecord> get copyWith => __$TournamentRecordCopyWithImpl<_TournamentRecord>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TournamentRecord&&(identical(other.played, played) || other.played == played)&&const DeepCollectionEquality().equals(other.won, _won)&&const DeepCollectionEquality().equals(other.finals, _finals)&&const DeepCollectionEquality().equals(other.semifinals, _semifinals)&&const DeepCollectionEquality().equals(other.all, _all));
}


@override
int get hashCode {
    return Object.hash(runtimeType,played,const DeepCollectionEquality().hash(_won),const DeepCollectionEquality().hash(_finals),const DeepCollectionEquality().hash(_semifinals),const DeepCollectionEquality().hash(_all));
}

@override
String toString() {
    return 'TournamentRecord(played: $played, won: $won, finals: $finals, semifinals: $semifinals, all: $all)';
}


}

/// @nodoc
abstract mixin class _$TournamentRecordCopyWith<$Res> implements $TournamentRecordCopyWith<$Res> {
  factory _$TournamentRecordCopyWith(_TournamentRecord value, $Res Function(_TournamentRecord) _then) = __$TournamentRecordCopyWithImpl;
@override @useResult
$Res call({
 int played, List<PastTournament> won, List<PastTournament> finals, List<PastTournament> semifinals, List<PastTournament> all
});




}
/// @nodoc
class __$TournamentRecordCopyWithImpl<$Res>
    implements _$TournamentRecordCopyWith<$Res> {
  __$TournamentRecordCopyWithImpl(this._self, this._then);

  final _TournamentRecord _self;
  final $Res Function(_TournamentRecord) _then;

/// Create a copy of TournamentRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? played = null,Object? won = null,Object? finals = null,Object? semifinals = null,Object? all = null,}) {
  return _then(_TournamentRecord(
played: null == played ? _self.played : played // ignore: cast_nullable_to_non_nullable
as int,won: null == won ? _self._won : won // ignore: cast_nullable_to_non_nullable
as List<PastTournament>,finals: null == finals ? _self._finals : finals // ignore: cast_nullable_to_non_nullable
as List<PastTournament>,semifinals: null == semifinals ? _self._semifinals : semifinals // ignore: cast_nullable_to_non_nullable
as List<PastTournament>,all: null == all ? _self._all : all // ignore: cast_nullable_to_non_nullable
as List<PastTournament>,
  ));
}


}

/// @nodoc
mixin _$PastTournament {

 String get id; String get name; int get players; DateTime? get at; String? get champion;/// The round this player went out in, of [rounds].
 int? get outInRound; int? get rounds; TournamentFormat get format;/// Still being played.
 bool get isRunning;
/// Create a copy of PastTournament
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PastTournamentCopyWith<PastTournament> get copyWith => _$PastTournamentCopyWithImpl<PastTournament>(this as PastTournament, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PastTournament;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PastTournament&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.players, _this.players) || other.players == _this.players)&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.champion, _this.champion) || other.champion == _this.champion)&&(identical(other.outInRound, _this.outInRound) || other.outInRound == _this.outInRound)&&(identical(other.rounds, _this.rounds) || other.rounds == _this.rounds)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.isRunning, _this.isRunning) || other.isRunning == _this.isRunning));
}


@override
int get hashCode {
  final _this = this as PastTournament;
  return Object.hash(runtimeType,_this.id,_this.name,_this.players,_this.at,_this.champion,_this.outInRound,_this.rounds,_this.format,_this.isRunning);
}

@override
String toString() {
  final _this = this as PastTournament;
  return 'PastTournament(id: ${_this.id}, name: ${_this.name}, players: ${_this.players}, at: ${_this.at}, champion: ${_this.champion}, outInRound: ${_this.outInRound}, rounds: ${_this.rounds}, format: ${_this.format}, isRunning: ${_this.isRunning})';
}


}

/// @nodoc
abstract mixin class $PastTournamentCopyWith<$Res>  {
  factory $PastTournamentCopyWith(PastTournament value, $Res Function(PastTournament) _then) = _$PastTournamentCopyWithImpl;
@useResult
$Res call({
 String id, String name, int players, DateTime? at, String? champion, int? outInRound, int? rounds, TournamentFormat format, bool isRunning
});




}
/// @nodoc
class _$PastTournamentCopyWithImpl<$Res>
    implements $PastTournamentCopyWith<$Res> {
  _$PastTournamentCopyWithImpl(this._self, this._then);

  final PastTournament _self;
  final $Res Function(PastTournament) _then;

/// Create a copy of PastTournament
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? players = null,Object? at = freezed,Object? champion = freezed,Object? outInRound = freezed,Object? rounds = freezed,Object? format = null,Object? isRunning = null,}) {
  return _then(PastTournament(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,champion: freezed == champion ? _self.champion : champion // ignore: cast_nullable_to_non_nullable
as String?,outInRound: freezed == outInRound ? _self.outInRound : outInRound // ignore: cast_nullable_to_non_nullable
as int?,rounds: freezed == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int?,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as TournamentFormat,isRunning: null == isRunning ? _self.isRunning : isRunning // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PastTournament].
extension PastTournamentPatterns on PastTournament {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PastTournament value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PastTournament() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PastTournament value)  $default,){
final _that = this;
switch (_that) {
case _PastTournament():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PastTournament value)?  $default,){
final _that = this;
switch (_that) {
case _PastTournament() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int players,  DateTime? at,  String? champion,  int? outInRound,  int? rounds,  TournamentFormat format,  bool isRunning)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PastTournament() when $default != null:
return $default(_that.id,_that.name,_that.players,_that.at,_that.champion,_that.outInRound,_that.rounds,_that.format,_that.isRunning);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int players,  DateTime? at,  String? champion,  int? outInRound,  int? rounds,  TournamentFormat format,  bool isRunning)  $default,) {final _that = this;
switch (_that) {
case _PastTournament():
return $default(_that.id,_that.name,_that.players,_that.at,_that.champion,_that.outInRound,_that.rounds,_that.format,_that.isRunning);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int players,  DateTime? at,  String? champion,  int? outInRound,  int? rounds,  TournamentFormat format,  bool isRunning)?  $default,) {final _that = this;
switch (_that) {
case _PastTournament() when $default != null:
return $default(_that.id,_that.name,_that.players,_that.at,_that.champion,_that.outInRound,_that.rounds,_that.format,_that.isRunning);case _:
  return null;

}
}

}

/// @nodoc


class _PastTournament extends PastTournament {
  const _PastTournament({required this.id, required this.name, required this.players, this.at, this.champion, this.outInRound, this.rounds, this.format = TournamentFormat.knockout, this.isRunning = false}): super._();
  

@override final  String id;
@override final  String name;
@override final  int players;
@override final  DateTime? at;
@override final  String? champion;
/// The round this player went out in, of [rounds].
@override final  int? outInRound;
@override final  int? rounds;
@override@JsonKey() final  TournamentFormat format;
/// Still being played.
@override@JsonKey() final  bool isRunning;

/// Create a copy of PastTournament
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PastTournamentCopyWith<_PastTournament> get copyWith => __$PastTournamentCopyWithImpl<_PastTournament>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PastTournament&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.players, players) || other.players == players)&&(identical(other.at, at) || other.at == at)&&(identical(other.champion, champion) || other.champion == champion)&&(identical(other.outInRound, outInRound) || other.outInRound == outInRound)&&(identical(other.rounds, rounds) || other.rounds == rounds)&&(identical(other.format, format) || other.format == format)&&(identical(other.isRunning, isRunning) || other.isRunning == isRunning));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,players,at,champion,outInRound,rounds,format,isRunning);
}

@override
String toString() {
    return 'PastTournament(id: $id, name: $name, players: $players, at: $at, champion: $champion, outInRound: $outInRound, rounds: $rounds, format: $format, isRunning: $isRunning)';
}


}

/// @nodoc
abstract mixin class _$PastTournamentCopyWith<$Res> implements $PastTournamentCopyWith<$Res> {
  factory _$PastTournamentCopyWith(_PastTournament value, $Res Function(_PastTournament) _then) = __$PastTournamentCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int players, DateTime? at, String? champion, int? outInRound, int? rounds, TournamentFormat format, bool isRunning
});




}
/// @nodoc
class __$PastTournamentCopyWithImpl<$Res>
    implements _$PastTournamentCopyWith<$Res> {
  __$PastTournamentCopyWithImpl(this._self, this._then);

  final _PastTournament _self;
  final $Res Function(_PastTournament) _then;

/// Create a copy of PastTournament
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? players = null,Object? at = freezed,Object? champion = freezed,Object? outInRound = freezed,Object? rounds = freezed,Object? format = null,Object? isRunning = null,}) {
  return _then(_PastTournament(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,champion: freezed == champion ? _self.champion : champion // ignore: cast_nullable_to_non_nullable
as String?,outInRound: freezed == outInRound ? _self.outInRound : outInRound // ignore: cast_nullable_to_non_nullable
as int?,rounds: freezed == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int?,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as TournamentFormat,isRunning: null == isRunning ? _self.isRunning : isRunning // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$PlayerLook {

 String get userId; String get frame; String get title; String get dice; int get level;/// Tournaments won.
 int get championships;/// This season's ranked tier, once they have played ranked.
 RankTier? get tier; List<SeasonMedal> get medals; String? get clubTag;
/// Create a copy of PlayerLook
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlayerLookCopyWith<PlayerLook> get copyWith => _$PlayerLookCopyWithImpl<PlayerLook>(this as PlayerLook, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlayerLook;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlayerLook&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.frame, _this.frame) || other.frame == _this.frame)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.dice, _this.dice) || other.dice == _this.dice)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.championships, _this.championships) || other.championships == _this.championships)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&const DeepCollectionEquality().equals(other.medals, _this.medals)&&(identical(other.clubTag, _this.clubTag) || other.clubTag == _this.clubTag));
}


@override
int get hashCode {
  final _this = this as PlayerLook;
  return Object.hash(runtimeType,_this.userId,_this.frame,_this.title,_this.dice,_this.level,_this.championships,_this.tier,const DeepCollectionEquality().hash(_this.medals),_this.clubTag);
}

@override
String toString() {
  final _this = this as PlayerLook;
  return 'PlayerLook(userId: ${_this.userId}, frame: ${_this.frame}, title: ${_this.title}, dice: ${_this.dice}, level: ${_this.level}, championships: ${_this.championships}, tier: ${_this.tier}, medals: ${_this.medals}, clubTag: ${_this.clubTag})';
}


}

/// @nodoc
abstract mixin class $PlayerLookCopyWith<$Res>  {
  factory $PlayerLookCopyWith(PlayerLook value, $Res Function(PlayerLook) _then) = _$PlayerLookCopyWithImpl;
@useResult
$Res call({
 String userId, String frame, String title, String dice, int level, int championships, RankTier? tier, List<SeasonMedal> medals, String? clubTag
});




}
/// @nodoc
class _$PlayerLookCopyWithImpl<$Res>
    implements $PlayerLookCopyWith<$Res> {
  _$PlayerLookCopyWithImpl(this._self, this._then);

  final PlayerLook _self;
  final $Res Function(PlayerLook) _then;

/// Create a copy of PlayerLook
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? frame = null,Object? title = null,Object? dice = null,Object? level = null,Object? championships = null,Object? tier = freezed,Object? medals = null,Object? clubTag = freezed,}) {
  return _then(PlayerLook(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,frame: null == frame ? _self.frame : frame // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,dice: null == dice ? _self.dice : dice // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,championships: null == championships ? _self.championships : championships // ignore: cast_nullable_to_non_nullable
as int,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as RankTier?,medals: null == medals ? _self.medals : medals // ignore: cast_nullable_to_non_nullable
as List<SeasonMedal>,clubTag: freezed == clubTag ? _self.clubTag : clubTag // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlayerLook].
extension PlayerLookPatterns on PlayerLook {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlayerLook value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlayerLook() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlayerLook value)  $default,){
final _that = this;
switch (_that) {
case _PlayerLook():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlayerLook value)?  $default,){
final _that = this;
switch (_that) {
case _PlayerLook() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String frame,  String title,  String dice,  int level,  int championships,  RankTier? tier,  List<SeasonMedal> medals,  String? clubTag)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlayerLook() when $default != null:
return $default(_that.userId,_that.frame,_that.title,_that.dice,_that.level,_that.championships,_that.tier,_that.medals,_that.clubTag);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String frame,  String title,  String dice,  int level,  int championships,  RankTier? tier,  List<SeasonMedal> medals,  String? clubTag)  $default,) {final _that = this;
switch (_that) {
case _PlayerLook():
return $default(_that.userId,_that.frame,_that.title,_that.dice,_that.level,_that.championships,_that.tier,_that.medals,_that.clubTag);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String frame,  String title,  String dice,  int level,  int championships,  RankTier? tier,  List<SeasonMedal> medals,  String? clubTag)?  $default,) {final _that = this;
switch (_that) {
case _PlayerLook() when $default != null:
return $default(_that.userId,_that.frame,_that.title,_that.dice,_that.level,_that.championships,_that.tier,_that.medals,_that.clubTag);case _:
  return null;

}
}

}

/// @nodoc


class _PlayerLook implements PlayerLook {
  const _PlayerLook({required this.userId, this.frame = 'none', this.title = 'none', this.dice = 'classic', this.level = 1, this.championships = 0, this.tier,  List<SeasonMedal> medals = const <SeasonMedal>[], this.clubTag}): _medals = medals;
  

@override final  String userId;
@override@JsonKey() final  String frame;
@override@JsonKey() final  String title;
@override@JsonKey() final  String dice;
@override@JsonKey() final  int level;
/// Tournaments won.
@override@JsonKey() final  int championships;
/// This season's ranked tier, once they have played ranked.
@override final  RankTier? tier;
 final  List<SeasonMedal> _medals;
@override@JsonKey() List<SeasonMedal> get medals {
  if (_medals is EqualUnmodifiableListView) return _medals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_medals);
}

@override final  String? clubTag;

/// Create a copy of PlayerLook
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlayerLookCopyWith<_PlayerLook> get copyWith => __$PlayerLookCopyWithImpl<_PlayerLook>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlayerLook&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.frame, frame) || other.frame == frame)&&(identical(other.title, title) || other.title == title)&&(identical(other.dice, dice) || other.dice == dice)&&(identical(other.level, level) || other.level == level)&&(identical(other.championships, championships) || other.championships == championships)&&(identical(other.tier, tier) || other.tier == tier)&&const DeepCollectionEquality().equals(other.medals, _medals)&&(identical(other.clubTag, clubTag) || other.clubTag == clubTag));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,frame,title,dice,level,championships,tier,const DeepCollectionEquality().hash(_medals),clubTag);
}

@override
String toString() {
    return 'PlayerLook(userId: $userId, frame: $frame, title: $title, dice: $dice, level: $level, championships: $championships, tier: $tier, medals: $medals, clubTag: $clubTag)';
}


}

/// @nodoc
abstract mixin class _$PlayerLookCopyWith<$Res> implements $PlayerLookCopyWith<$Res> {
  factory _$PlayerLookCopyWith(_PlayerLook value, $Res Function(_PlayerLook) _then) = __$PlayerLookCopyWithImpl;
@override @useResult
$Res call({
 String userId, String frame, String title, String dice, int level, int championships, RankTier? tier, List<SeasonMedal> medals, String? clubTag
});




}
/// @nodoc
class __$PlayerLookCopyWithImpl<$Res>
    implements _$PlayerLookCopyWith<$Res> {
  __$PlayerLookCopyWithImpl(this._self, this._then);

  final _PlayerLook _self;
  final $Res Function(_PlayerLook) _then;

/// Create a copy of PlayerLook
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? frame = null,Object? title = null,Object? dice = null,Object? level = null,Object? championships = null,Object? tier = freezed,Object? medals = null,Object? clubTag = freezed,}) {
  return _then(_PlayerLook(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,frame: null == frame ? _self.frame : frame // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,dice: null == dice ? _self.dice : dice // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,championships: null == championships ? _self.championships : championships // ignore: cast_nullable_to_non_nullable
as int,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as RankTier?,medals: null == medals ? _self._medals : medals // ignore: cast_nullable_to_non_nullable
as List<SeasonMedal>,clubTag: freezed == clubTag ? _self.clubTag : clubTag // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$SeasonMedal {

 String get season; int get place;
/// Create a copy of SeasonMedal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeasonMedalCopyWith<SeasonMedal> get copyWith => _$SeasonMedalCopyWithImpl<SeasonMedal>(this as SeasonMedal, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SeasonMedal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeasonMedal&&(identical(other.season, _this.season) || other.season == _this.season)&&(identical(other.place, _this.place) || other.place == _this.place));
}


@override
int get hashCode {
  final _this = this as SeasonMedal;
  return Object.hash(runtimeType,_this.season,_this.place);
}

@override
String toString() {
  final _this = this as SeasonMedal;
  return 'SeasonMedal(season: ${_this.season}, place: ${_this.place})';
}


}

/// @nodoc
abstract mixin class $SeasonMedalCopyWith<$Res>  {
  factory $SeasonMedalCopyWith(SeasonMedal value, $Res Function(SeasonMedal) _then) = _$SeasonMedalCopyWithImpl;
@useResult
$Res call({
 String season, int place
});




}
/// @nodoc
class _$SeasonMedalCopyWithImpl<$Res>
    implements $SeasonMedalCopyWith<$Res> {
  _$SeasonMedalCopyWithImpl(this._self, this._then);

  final SeasonMedal _self;
  final $Res Function(SeasonMedal) _then;

/// Create a copy of SeasonMedal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? season = null,Object? place = null,}) {
  return _then(SeasonMedal(
season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SeasonMedal].
extension SeasonMedalPatterns on SeasonMedal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SeasonMedal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SeasonMedal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SeasonMedal value)  $default,){
final _that = this;
switch (_that) {
case _SeasonMedal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SeasonMedal value)?  $default,){
final _that = this;
switch (_that) {
case _SeasonMedal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String season,  int place)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SeasonMedal() when $default != null:
return $default(_that.season,_that.place);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String season,  int place)  $default,) {final _that = this;
switch (_that) {
case _SeasonMedal():
return $default(_that.season,_that.place);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String season,  int place)?  $default,) {final _that = this;
switch (_that) {
case _SeasonMedal() when $default != null:
return $default(_that.season,_that.place);case _:
  return null;

}
}

}

/// @nodoc


class _SeasonMedal implements SeasonMedal {
  const _SeasonMedal({required this.season, required this.place});
  

@override final  String season;
@override final  int place;

/// Create a copy of SeasonMedal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeasonMedalCopyWith<_SeasonMedal> get copyWith => __$SeasonMedalCopyWithImpl<_SeasonMedal>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeasonMedal&&(identical(other.season, season) || other.season == season)&&(identical(other.place, place) || other.place == place));
}


@override
int get hashCode {
    return Object.hash(runtimeType,season,place);
}

@override
String toString() {
    return 'SeasonMedal(season: $season, place: $place)';
}


}

/// @nodoc
abstract mixin class _$SeasonMedalCopyWith<$Res> implements $SeasonMedalCopyWith<$Res> {
  factory _$SeasonMedalCopyWith(_SeasonMedal value, $Res Function(_SeasonMedal) _then) = __$SeasonMedalCopyWithImpl;
@override @useResult
$Res call({
 String season, int place
});




}
/// @nodoc
class __$SeasonMedalCopyWithImpl<$Res>
    implements _$SeasonMedalCopyWith<$Res> {
  __$SeasonMedalCopyWithImpl(this._self, this._then);

  final _SeasonMedal _self;
  final $Res Function(_SeasonMedal) _then;

/// Create a copy of SeasonMedal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? season = null,Object? place = null,}) {
  return _then(_SeasonMedal(
season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$PlayerStanding {

 Money get balance; int get place; int get players; int get itemsOwned; int? get rankedPoints;
/// Create a copy of PlayerStanding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlayerStandingCopyWith<PlayerStanding> get copyWith => _$PlayerStandingCopyWithImpl<PlayerStanding>(this as PlayerStanding, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlayerStanding;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlayerStanding&&(identical(other.balance, _this.balance) || other.balance == _this.balance)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.players, _this.players) || other.players == _this.players)&&(identical(other.itemsOwned, _this.itemsOwned) || other.itemsOwned == _this.itemsOwned)&&(identical(other.rankedPoints, _this.rankedPoints) || other.rankedPoints == _this.rankedPoints));
}


@override
int get hashCode {
  final _this = this as PlayerStanding;
  return Object.hash(runtimeType,_this.balance,_this.place,_this.players,_this.itemsOwned,_this.rankedPoints);
}

@override
String toString() {
  final _this = this as PlayerStanding;
  return 'PlayerStanding(balance: ${_this.balance}, place: ${_this.place}, players: ${_this.players}, itemsOwned: ${_this.itemsOwned}, rankedPoints: ${_this.rankedPoints})';
}


}

/// @nodoc
abstract mixin class $PlayerStandingCopyWith<$Res>  {
  factory $PlayerStandingCopyWith(PlayerStanding value, $Res Function(PlayerStanding) _then) = _$PlayerStandingCopyWithImpl;
@useResult
$Res call({
 Money balance, int place, int players, int itemsOwned, int? rankedPoints
});


$MoneyCopyWith<$Res> get balance;

}
/// @nodoc
class _$PlayerStandingCopyWithImpl<$Res>
    implements $PlayerStandingCopyWith<$Res> {
  _$PlayerStandingCopyWithImpl(this._self, this._then);

  final PlayerStanding _self;
  final $Res Function(PlayerStanding) _then;

/// Create a copy of PlayerStanding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? balance = null,Object? place = null,Object? players = null,Object? itemsOwned = null,Object? rankedPoints = freezed,}) {
  return _then(PlayerStanding(
balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as Money,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as int,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,itemsOwned: null == itemsOwned ? _self.itemsOwned : itemsOwned // ignore: cast_nullable_to_non_nullable
as int,rankedPoints: freezed == rankedPoints ? _self.rankedPoints : rankedPoints // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of PlayerStanding
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get balance {
  
  return $MoneyCopyWith<$Res>(_self.balance, (value) {
    return _then(_self.copyWith(balance: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlayerStanding].
extension PlayerStandingPatterns on PlayerStanding {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlayerStanding value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlayerStanding() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlayerStanding value)  $default,){
final _that = this;
switch (_that) {
case _PlayerStanding():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlayerStanding value)?  $default,){
final _that = this;
switch (_that) {
case _PlayerStanding() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Money balance,  int place,  int players,  int itemsOwned,  int? rankedPoints)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlayerStanding() when $default != null:
return $default(_that.balance,_that.place,_that.players,_that.itemsOwned,_that.rankedPoints);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Money balance,  int place,  int players,  int itemsOwned,  int? rankedPoints)  $default,) {final _that = this;
switch (_that) {
case _PlayerStanding():
return $default(_that.balance,_that.place,_that.players,_that.itemsOwned,_that.rankedPoints);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Money balance,  int place,  int players,  int itemsOwned,  int? rankedPoints)?  $default,) {final _that = this;
switch (_that) {
case _PlayerStanding() when $default != null:
return $default(_that.balance,_that.place,_that.players,_that.itemsOwned,_that.rankedPoints);case _:
  return null;

}
}

}

/// @nodoc


class _PlayerStanding implements PlayerStanding {
  const _PlayerStanding({required this.balance, required this.place, required this.players, required this.itemsOwned, this.rankedPoints});
  

@override final  Money balance;
@override final  int place;
@override final  int players;
@override final  int itemsOwned;
@override final  int? rankedPoints;

/// Create a copy of PlayerStanding
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlayerStandingCopyWith<_PlayerStanding> get copyWith => __$PlayerStandingCopyWithImpl<_PlayerStanding>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlayerStanding&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.place, place) || other.place == place)&&(identical(other.players, players) || other.players == players)&&(identical(other.itemsOwned, itemsOwned) || other.itemsOwned == itemsOwned)&&(identical(other.rankedPoints, rankedPoints) || other.rankedPoints == rankedPoints));
}


@override
int get hashCode {
    return Object.hash(runtimeType,balance,place,players,itemsOwned,rankedPoints);
}

@override
String toString() {
    return 'PlayerStanding(balance: $balance, place: $place, players: $players, itemsOwned: $itemsOwned, rankedPoints: $rankedPoints)';
}


}

/// @nodoc
abstract mixin class _$PlayerStandingCopyWith<$Res> implements $PlayerStandingCopyWith<$Res> {
  factory _$PlayerStandingCopyWith(_PlayerStanding value, $Res Function(_PlayerStanding) _then) = __$PlayerStandingCopyWithImpl;
@override @useResult
$Res call({
 Money balance, int place, int players, int itemsOwned, int? rankedPoints
});


@override $MoneyCopyWith<$Res> get balance;

}
/// @nodoc
class __$PlayerStandingCopyWithImpl<$Res>
    implements _$PlayerStandingCopyWith<$Res> {
  __$PlayerStandingCopyWithImpl(this._self, this._then);

  final _PlayerStanding _self;
  final $Res Function(_PlayerStanding) _then;

/// Create a copy of PlayerStanding
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? balance = null,Object? place = null,Object? players = null,Object? itemsOwned = null,Object? rankedPoints = freezed,}) {
  return _then(_PlayerStanding(
balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as Money,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as int,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,itemsOwned: null == itemsOwned ? _self.itemsOwned : itemsOwned // ignore: cast_nullable_to_non_nullable
as int,rankedPoints: freezed == rankedPoints ? _self.rankedPoints : rankedPoints // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of PlayerStanding
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get balance {
  
  return $MoneyCopyWith<$Res>(_self.balance, (value) {
    return _then(_self.copyWith(balance: value));
  });
}
}

/// @nodoc
mixin _$HeadToHead {

 int get games; int get mine; int get theirs; int get level;
/// Create a copy of HeadToHead
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HeadToHeadCopyWith<HeadToHead> get copyWith => _$HeadToHeadCopyWithImpl<HeadToHead>(this as HeadToHead, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HeadToHead;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HeadToHead&&(identical(other.games, _this.games) || other.games == _this.games)&&(identical(other.mine, _this.mine) || other.mine == _this.mine)&&(identical(other.theirs, _this.theirs) || other.theirs == _this.theirs)&&(identical(other.level, _this.level) || other.level == _this.level));
}


@override
int get hashCode {
  final _this = this as HeadToHead;
  return Object.hash(runtimeType,_this.games,_this.mine,_this.theirs,_this.level);
}

@override
String toString() {
  final _this = this as HeadToHead;
  return 'HeadToHead(games: ${_this.games}, mine: ${_this.mine}, theirs: ${_this.theirs}, level: ${_this.level})';
}


}

/// @nodoc
abstract mixin class $HeadToHeadCopyWith<$Res>  {
  factory $HeadToHeadCopyWith(HeadToHead value, $Res Function(HeadToHead) _then) = _$HeadToHeadCopyWithImpl;
@useResult
$Res call({
 int games, int mine, int theirs, int level
});




}
/// @nodoc
class _$HeadToHeadCopyWithImpl<$Res>
    implements $HeadToHeadCopyWith<$Res> {
  _$HeadToHeadCopyWithImpl(this._self, this._then);

  final HeadToHead _self;
  final $Res Function(HeadToHead) _then;

/// Create a copy of HeadToHead
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? games = null,Object? mine = null,Object? theirs = null,Object? level = null,}) {
  return _then(HeadToHead(
games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,mine: null == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as int,theirs: null == theirs ? _self.theirs : theirs // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [HeadToHead].
extension HeadToHeadPatterns on HeadToHead {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HeadToHead value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HeadToHead() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HeadToHead value)  $default,){
final _that = this;
switch (_that) {
case _HeadToHead():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HeadToHead value)?  $default,){
final _that = this;
switch (_that) {
case _HeadToHead() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int games,  int mine,  int theirs,  int level)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HeadToHead() when $default != null:
return $default(_that.games,_that.mine,_that.theirs,_that.level);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int games,  int mine,  int theirs,  int level)  $default,) {final _that = this;
switch (_that) {
case _HeadToHead():
return $default(_that.games,_that.mine,_that.theirs,_that.level);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int games,  int mine,  int theirs,  int level)?  $default,) {final _that = this;
switch (_that) {
case _HeadToHead() when $default != null:
return $default(_that.games,_that.mine,_that.theirs,_that.level);case _:
  return null;

}
}

}

/// @nodoc


class _HeadToHead implements HeadToHead {
  const _HeadToHead({required this.games, required this.mine, required this.theirs, required this.level});
  

@override final  int games;
@override final  int mine;
@override final  int theirs;
@override final  int level;

/// Create a copy of HeadToHead
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HeadToHeadCopyWith<_HeadToHead> get copyWith => __$HeadToHeadCopyWithImpl<_HeadToHead>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HeadToHead&&(identical(other.games, games) || other.games == games)&&(identical(other.mine, mine) || other.mine == mine)&&(identical(other.theirs, theirs) || other.theirs == theirs)&&(identical(other.level, level) || other.level == level));
}


@override
int get hashCode {
    return Object.hash(runtimeType,games,mine,theirs,level);
}

@override
String toString() {
    return 'HeadToHead(games: $games, mine: $mine, theirs: $theirs, level: $level)';
}


}

/// @nodoc
abstract mixin class _$HeadToHeadCopyWith<$Res> implements $HeadToHeadCopyWith<$Res> {
  factory _$HeadToHeadCopyWith(_HeadToHead value, $Res Function(_HeadToHead) _then) = __$HeadToHeadCopyWithImpl;
@override @useResult
$Res call({
 int games, int mine, int theirs, int level
});




}
/// @nodoc
class __$HeadToHeadCopyWithImpl<$Res>
    implements _$HeadToHeadCopyWith<$Res> {
  __$HeadToHeadCopyWithImpl(this._self, this._then);

  final _HeadToHead _self;
  final $Res Function(_HeadToHead) _then;

/// Create a copy of HeadToHead
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? games = null,Object? mine = null,Object? theirs = null,Object? level = null,}) {
  return _then(_HeadToHead(
games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,mine: null == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as int,theirs: null == theirs ? _self.theirs : theirs // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
