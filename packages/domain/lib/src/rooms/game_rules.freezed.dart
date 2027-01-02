// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'game_rules.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GameRules {

 int get timer;
/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameRulesCopyWith<GameRules> get copyWith => _$GameRulesCopyWithImpl<GameRules>(this as GameRules, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GameRules;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameRules&&(identical(other.timer, _this.timer) || other.timer == _this.timer));
}


@override
int get hashCode {
  final _this = this as GameRules;
  return Object.hash(runtimeType,_this.timer);
}

@override
String toString() {
  final _this = this as GameRules;
  return 'GameRules(timer: ${_this.timer})';
}


}

/// @nodoc
abstract mixin class $GameRulesCopyWith<$Res>  {
  factory $GameRulesCopyWith(GameRules value, $Res Function(GameRules) _then) = _$GameRulesCopyWithImpl;
@useResult
$Res call({
 int timer
});




}
/// @nodoc
class _$GameRulesCopyWithImpl<$Res>
    implements $GameRulesCopyWith<$Res> {
  _$GameRulesCopyWithImpl(this._self, this._then);

  final GameRules _self;
  final $Res Function(GameRules) _then;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? timer = null,}) {
  return _then(_self.copyWith(
timer: null == timer ? _self.timer : timer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [GameRules].
extension GameRulesPatterns on GameRules {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DoubleSixRules value)?  doubleSix,TResult Function( SnakesRules value)?  snakes,TResult Function( KatRules value)?  kat,TResult Function( CarromRules value)?  carrom,TResult Function( LudoRules value)?  ludo,TResult Function( TicTacToeRules value)?  ticTacToe,TResult Function( RungRules value)?  rung,TResult Function( CallBreakRules value)?  callBreak,TResult Function( BluffRules value)?  bluff,TResult Function( ArcheryRules value)?  archery,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DoubleSixRules() when doubleSix != null:
return doubleSix(_that);case SnakesRules() when snakes != null:
return snakes(_that);case KatRules() when kat != null:
return kat(_that);case CarromRules() when carrom != null:
return carrom(_that);case LudoRules() when ludo != null:
return ludo(_that);case TicTacToeRules() when ticTacToe != null:
return ticTacToe(_that);case RungRules() when rung != null:
return rung(_that);case CallBreakRules() when callBreak != null:
return callBreak(_that);case BluffRules() when bluff != null:
return bluff(_that);case ArcheryRules() when archery != null:
return archery(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DoubleSixRules value)  doubleSix,required TResult Function( SnakesRules value)  snakes,required TResult Function( KatRules value)  kat,required TResult Function( CarromRules value)  carrom,required TResult Function( LudoRules value)  ludo,required TResult Function( TicTacToeRules value)  ticTacToe,required TResult Function( RungRules value)  rung,required TResult Function( CallBreakRules value)  callBreak,required TResult Function( BluffRules value)  bluff,required TResult Function( ArcheryRules value)  archery,}){
final _that = this;
switch (_that) {
case DoubleSixRules():
return doubleSix(_that);case SnakesRules():
return snakes(_that);case KatRules():
return kat(_that);case CarromRules():
return carrom(_that);case LudoRules():
return ludo(_that);case TicTacToeRules():
return ticTacToe(_that);case RungRules():
return rung(_that);case CallBreakRules():
return callBreak(_that);case BluffRules():
return bluff(_that);case ArcheryRules():
return archery(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DoubleSixRules value)?  doubleSix,TResult? Function( SnakesRules value)?  snakes,TResult? Function( KatRules value)?  kat,TResult? Function( CarromRules value)?  carrom,TResult? Function( LudoRules value)?  ludo,TResult? Function( TicTacToeRules value)?  ticTacToe,TResult? Function( RungRules value)?  rung,TResult? Function( CallBreakRules value)?  callBreak,TResult? Function( BluffRules value)?  bluff,TResult? Function( ArcheryRules value)?  archery,}){
final _that = this;
switch (_that) {
case DoubleSixRules() when doubleSix != null:
return doubleSix(_that);case SnakesRules() when snakes != null:
return snakes(_that);case KatRules() when kat != null:
return kat(_that);case CarromRules() when carrom != null:
return carrom(_that);case LudoRules() when ludo != null:
return ludo(_that);case TicTacToeRules() when ticTacToe != null:
return ticTacToe(_that);case RungRules() when rung != null:
return rung(_that);case CallBreakRules() when callBreak != null:
return callBreak(_that);case BluffRules() when bluff != null:
return bluff(_that);case ArcheryRules() when archery != null:
return archery(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int dice,  int results,  int timer,  int rerolls)?  doubleSix,TResult Function( bool exact,  bool sixRollsAgain,  SnakesLevel level,  int timer)?  snakes,TResult Function( int pieces,  bool fly,  KatTake take,  bool doubleTake,  int quietLimit,  int timer)?  kat,TResult Function( int players,  int target,  int timer)?  carrom,TResult Function( bool teams,  int pieces,  int timer)?  ludo,TResult Function( int timer)?  ticTacToe,TResult Function( bool isDouble,  int target,  int timer)?  rung,TResult Function( int hands,  int timer)?  callBreak,TResult Function( int timer)?  bluff,TResult Function( bool isFar,  int rounds,  int timer)?  archery,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DoubleSixRules() when doubleSix != null:
return doubleSix(_that.dice,_that.results,_that.timer,_that.rerolls);case SnakesRules() when snakes != null:
return snakes(_that.exact,_that.sixRollsAgain,_that.level,_that.timer);case KatRules() when kat != null:
return kat(_that.pieces,_that.fly,_that.take,_that.doubleTake,_that.quietLimit,_that.timer);case CarromRules() when carrom != null:
return carrom(_that.players,_that.target,_that.timer);case LudoRules() when ludo != null:
return ludo(_that.teams,_that.pieces,_that.timer);case TicTacToeRules() when ticTacToe != null:
return ticTacToe(_that.timer);case RungRules() when rung != null:
return rung(_that.isDouble,_that.target,_that.timer);case CallBreakRules() when callBreak != null:
return callBreak(_that.hands,_that.timer);case BluffRules() when bluff != null:
return bluff(_that.timer);case ArcheryRules() when archery != null:
return archery(_that.isFar,_that.rounds,_that.timer);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int dice,  int results,  int timer,  int rerolls)  doubleSix,required TResult Function( bool exact,  bool sixRollsAgain,  SnakesLevel level,  int timer)  snakes,required TResult Function( int pieces,  bool fly,  KatTake take,  bool doubleTake,  int quietLimit,  int timer)  kat,required TResult Function( int players,  int target,  int timer)  carrom,required TResult Function( bool teams,  int pieces,  int timer)  ludo,required TResult Function( int timer)  ticTacToe,required TResult Function( bool isDouble,  int target,  int timer)  rung,required TResult Function( int hands,  int timer)  callBreak,required TResult Function( int timer)  bluff,required TResult Function( bool isFar,  int rounds,  int timer)  archery,}) {final _that = this;
switch (_that) {
case DoubleSixRules():
return doubleSix(_that.dice,_that.results,_that.timer,_that.rerolls);case SnakesRules():
return snakes(_that.exact,_that.sixRollsAgain,_that.level,_that.timer);case KatRules():
return kat(_that.pieces,_that.fly,_that.take,_that.doubleTake,_that.quietLimit,_that.timer);case CarromRules():
return carrom(_that.players,_that.target,_that.timer);case LudoRules():
return ludo(_that.teams,_that.pieces,_that.timer);case TicTacToeRules():
return ticTacToe(_that.timer);case RungRules():
return rung(_that.isDouble,_that.target,_that.timer);case CallBreakRules():
return callBreak(_that.hands,_that.timer);case BluffRules():
return bluff(_that.timer);case ArcheryRules():
return archery(_that.isFar,_that.rounds,_that.timer);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int dice,  int results,  int timer,  int rerolls)?  doubleSix,TResult? Function( bool exact,  bool sixRollsAgain,  SnakesLevel level,  int timer)?  snakes,TResult? Function( int pieces,  bool fly,  KatTake take,  bool doubleTake,  int quietLimit,  int timer)?  kat,TResult? Function( int players,  int target,  int timer)?  carrom,TResult? Function( bool teams,  int pieces,  int timer)?  ludo,TResult? Function( int timer)?  ticTacToe,TResult? Function( bool isDouble,  int target,  int timer)?  rung,TResult? Function( int hands,  int timer)?  callBreak,TResult? Function( int timer)?  bluff,TResult? Function( bool isFar,  int rounds,  int timer)?  archery,}) {final _that = this;
switch (_that) {
case DoubleSixRules() when doubleSix != null:
return doubleSix(_that.dice,_that.results,_that.timer,_that.rerolls);case SnakesRules() when snakes != null:
return snakes(_that.exact,_that.sixRollsAgain,_that.level,_that.timer);case KatRules() when kat != null:
return kat(_that.pieces,_that.fly,_that.take,_that.doubleTake,_that.quietLimit,_that.timer);case CarromRules() when carrom != null:
return carrom(_that.players,_that.target,_that.timer);case LudoRules() when ludo != null:
return ludo(_that.teams,_that.pieces,_that.timer);case TicTacToeRules() when ticTacToe != null:
return ticTacToe(_that.timer);case RungRules() when rung != null:
return rung(_that.isDouble,_that.target,_that.timer);case CallBreakRules() when callBreak != null:
return callBreak(_that.hands,_that.timer);case BluffRules() when bluff != null:
return bluff(_that.timer);case ArcheryRules() when archery != null:
return archery(_that.isFar,_that.rounds,_that.timer);case _:
  return null;

}
}

}

/// @nodoc


class DoubleSixRules extends GameRules {
  const DoubleSixRules({this.dice = 2, this.results = 5, this.timer = 15, this.rerolls = 0}): super._();
  

@JsonKey() final  int dice;
/// Results each player needs, 1 to 50.
@JsonKey() final  int results;
@override@JsonKey() final  int timer;
/// Gem re-rolls each player may buy: 0, 1 or 3.
@JsonKey() final  int rerolls;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DoubleSixRulesCopyWith<DoubleSixRules> get copyWith => _$DoubleSixRulesCopyWithImpl<DoubleSixRules>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DoubleSixRules&&(identical(other.dice, dice) || other.dice == dice)&&(identical(other.results, results) || other.results == results)&&(identical(other.timer, timer) || other.timer == timer)&&(identical(other.rerolls, rerolls) || other.rerolls == rerolls));
}


@override
int get hashCode {
    return Object.hash(runtimeType,dice,results,timer,rerolls);
}

@override
String toString() {
    return 'GameRules.doubleSix(dice: $dice, results: $results, timer: $timer, rerolls: $rerolls)';
}


}

/// @nodoc
abstract mixin class $DoubleSixRulesCopyWith<$Res> implements $GameRulesCopyWith<$Res> {
  factory $DoubleSixRulesCopyWith(DoubleSixRules value, $Res Function(DoubleSixRules) _then) = _$DoubleSixRulesCopyWithImpl;
@override @useResult
$Res call({
 int dice, int results, int timer, int rerolls
});




}
/// @nodoc
class _$DoubleSixRulesCopyWithImpl<$Res>
    implements $DoubleSixRulesCopyWith<$Res> {
  _$DoubleSixRulesCopyWithImpl(this._self, this._then);

  final DoubleSixRules _self;
  final $Res Function(DoubleSixRules) _then;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dice = null,Object? results = null,Object? timer = null,Object? rerolls = null,}) {
  return _then(DoubleSixRules(
dice: null == dice ? _self.dice : dice // ignore: cast_nullable_to_non_nullable
as int,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as int,timer: null == timer ? _self.timer : timer // ignore: cast_nullable_to_non_nullable
as int,rerolls: null == rerolls ? _self.rerolls : rerolls // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class SnakesRules extends GameRules {
  const SnakesRules({this.exact = true, this.sixRollsAgain = true, this.level = SnakesLevel.hard, this.timer = 15}): super._();
  

/// An exact roll is needed to land on 100.
@JsonKey() final  bool exact;
/// A six gives another roll.
@JsonKey() final  bool sixRollsAgain;
@JsonKey() final  SnakesLevel level;
@override@JsonKey() final  int timer;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SnakesRulesCopyWith<SnakesRules> get copyWith => _$SnakesRulesCopyWithImpl<SnakesRules>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SnakesRules&&(identical(other.exact, exact) || other.exact == exact)&&(identical(other.sixRollsAgain, sixRollsAgain) || other.sixRollsAgain == sixRollsAgain)&&(identical(other.level, level) || other.level == level)&&(identical(other.timer, timer) || other.timer == timer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,exact,sixRollsAgain,level,timer);
}

@override
String toString() {
    return 'GameRules.snakes(exact: $exact, sixRollsAgain: $sixRollsAgain, level: $level, timer: $timer)';
}


}

/// @nodoc
abstract mixin class $SnakesRulesCopyWith<$Res> implements $GameRulesCopyWith<$Res> {
  factory $SnakesRulesCopyWith(SnakesRules value, $Res Function(SnakesRules) _then) = _$SnakesRulesCopyWithImpl;
@override @useResult
$Res call({
 bool exact, bool sixRollsAgain, SnakesLevel level, int timer
});




}
/// @nodoc
class _$SnakesRulesCopyWithImpl<$Res>
    implements $SnakesRulesCopyWith<$Res> {
  _$SnakesRulesCopyWithImpl(this._self, this._then);

  final SnakesRules _self;
  final $Res Function(SnakesRules) _then;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? exact = null,Object? sixRollsAgain = null,Object? level = null,Object? timer = null,}) {
  return _then(SnakesRules(
exact: null == exact ? _self.exact : exact // ignore: cast_nullable_to_non_nullable
as bool,sixRollsAgain: null == sixRollsAgain ? _self.sixRollsAgain : sixRollsAgain // ignore: cast_nullable_to_non_nullable
as bool,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as SnakesLevel,timer: null == timer ? _self.timer : timer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class KatRules extends GameRules {
  const KatRules({this.pieces = 9, this.fly = true, this.take = KatTake.protect, this.doubleTake = false, this.quietLimit = 50, this.timer = 30}): super._();
  

/// Pieces each: 3, 6, 9 or 12.
@JsonKey() final  int pieces;
/// A player down to three pieces may move anywhere.
@JsonKey() final  bool fly;
@JsonKey() final  KatTake take;
/// Two rows at once take two pieces.
@JsonKey() final  bool doubleTake;
/// Moves without a capture before it's a draw. 0 is never.
@JsonKey() final  int quietLimit;
@override@JsonKey() final  int timer;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KatRulesCopyWith<KatRules> get copyWith => _$KatRulesCopyWithImpl<KatRules>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is KatRules&&(identical(other.pieces, pieces) || other.pieces == pieces)&&(identical(other.fly, fly) || other.fly == fly)&&(identical(other.take, take) || other.take == take)&&(identical(other.doubleTake, doubleTake) || other.doubleTake == doubleTake)&&(identical(other.quietLimit, quietLimit) || other.quietLimit == quietLimit)&&(identical(other.timer, timer) || other.timer == timer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pieces,fly,take,doubleTake,quietLimit,timer);
}

@override
String toString() {
    return 'GameRules.kat(pieces: $pieces, fly: $fly, take: $take, doubleTake: $doubleTake, quietLimit: $quietLimit, timer: $timer)';
}


}

/// @nodoc
abstract mixin class $KatRulesCopyWith<$Res> implements $GameRulesCopyWith<$Res> {
  factory $KatRulesCopyWith(KatRules value, $Res Function(KatRules) _then) = _$KatRulesCopyWithImpl;
@override @useResult
$Res call({
 int pieces, bool fly, KatTake take, bool doubleTake, int quietLimit, int timer
});




}
/// @nodoc
class _$KatRulesCopyWithImpl<$Res>
    implements $KatRulesCopyWith<$Res> {
  _$KatRulesCopyWithImpl(this._self, this._then);

  final KatRules _self;
  final $Res Function(KatRules) _then;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pieces = null,Object? fly = null,Object? take = null,Object? doubleTake = null,Object? quietLimit = null,Object? timer = null,}) {
  return _then(KatRules(
pieces: null == pieces ? _self.pieces : pieces // ignore: cast_nullable_to_non_nullable
as int,fly: null == fly ? _self.fly : fly // ignore: cast_nullable_to_non_nullable
as bool,take: null == take ? _self.take : take // ignore: cast_nullable_to_non_nullable
as KatTake,doubleTake: null == doubleTake ? _self.doubleTake : doubleTake // ignore: cast_nullable_to_non_nullable
as bool,quietLimit: null == quietLimit ? _self.quietLimit : quietLimit // ignore: cast_nullable_to_non_nullable
as int,timer: null == timer ? _self.timer : timer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CarromRules extends GameRules {
  const CarromRules({this.players = 2, this.target = 0, this.timer = 20}): super._();
  

/// 2 for singles, 4 for two teams of two.
@JsonKey() final  int players;
/// Points to win the game. 0 plays one board.
@JsonKey() final  int target;
@override@JsonKey() final  int timer;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CarromRulesCopyWith<CarromRules> get copyWith => _$CarromRulesCopyWithImpl<CarromRules>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CarromRules&&(identical(other.players, players) || other.players == players)&&(identical(other.target, target) || other.target == target)&&(identical(other.timer, timer) || other.timer == timer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,players,target,timer);
}

@override
String toString() {
    return 'GameRules.carrom(players: $players, target: $target, timer: $timer)';
}


}

/// @nodoc
abstract mixin class $CarromRulesCopyWith<$Res> implements $GameRulesCopyWith<$Res> {
  factory $CarromRulesCopyWith(CarromRules value, $Res Function(CarromRules) _then) = _$CarromRulesCopyWithImpl;
@override @useResult
$Res call({
 int players, int target, int timer
});




}
/// @nodoc
class _$CarromRulesCopyWithImpl<$Res>
    implements $CarromRulesCopyWith<$Res> {
  _$CarromRulesCopyWithImpl(this._self, this._then);

  final CarromRules _self;
  final $Res Function(CarromRules) _then;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? players = null,Object? target = null,Object? timer = null,}) {
  return _then(CarromRules(
players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as int,timer: null == timer ? _self.timer : timer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class LudoRules extends GameRules {
  const LudoRules({this.teams = false, this.pieces = 4, this.timer = 15}): super._();
  

/// 4 players in two teams, partners across from each other.
@JsonKey() final  bool teams;
/// Pieces each: 4, or 2 for a quick game.
@JsonKey() final  int pieces;
@override@JsonKey() final  int timer;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LudoRulesCopyWith<LudoRules> get copyWith => _$LudoRulesCopyWithImpl<LudoRules>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LudoRules&&(identical(other.teams, teams) || other.teams == teams)&&(identical(other.pieces, pieces) || other.pieces == pieces)&&(identical(other.timer, timer) || other.timer == timer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,teams,pieces,timer);
}

@override
String toString() {
    return 'GameRules.ludo(teams: $teams, pieces: $pieces, timer: $timer)';
}


}

/// @nodoc
abstract mixin class $LudoRulesCopyWith<$Res> implements $GameRulesCopyWith<$Res> {
  factory $LudoRulesCopyWith(LudoRules value, $Res Function(LudoRules) _then) = _$LudoRulesCopyWithImpl;
@override @useResult
$Res call({
 bool teams, int pieces, int timer
});




}
/// @nodoc
class _$LudoRulesCopyWithImpl<$Res>
    implements $LudoRulesCopyWith<$Res> {
  _$LudoRulesCopyWithImpl(this._self, this._then);

  final LudoRules _self;
  final $Res Function(LudoRules) _then;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? teams = null,Object? pieces = null,Object? timer = null,}) {
  return _then(LudoRules(
teams: null == teams ? _self.teams : teams // ignore: cast_nullable_to_non_nullable
as bool,pieces: null == pieces ? _self.pieces : pieces // ignore: cast_nullable_to_non_nullable
as int,timer: null == timer ? _self.timer : timer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class TicTacToeRules extends GameRules {
  const TicTacToeRules({this.timer = 15}): super._();
  

@override@JsonKey() final  int timer;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicTacToeRulesCopyWith<TicTacToeRules> get copyWith => _$TicTacToeRulesCopyWithImpl<TicTacToeRules>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TicTacToeRules&&(identical(other.timer, timer) || other.timer == timer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,timer);
}

@override
String toString() {
    return 'GameRules.ticTacToe(timer: $timer)';
}


}

/// @nodoc
abstract mixin class $TicTacToeRulesCopyWith<$Res> implements $GameRulesCopyWith<$Res> {
  factory $TicTacToeRulesCopyWith(TicTacToeRules value, $Res Function(TicTacToeRules) _then) = _$TicTacToeRulesCopyWithImpl;
@override @useResult
$Res call({
 int timer
});




}
/// @nodoc
class _$TicTacToeRulesCopyWithImpl<$Res>
    implements $TicTacToeRulesCopyWith<$Res> {
  _$TicTacToeRulesCopyWithImpl(this._self, this._then);

  final TicTacToeRules _self;
  final $Res Function(TicTacToeRules) _then;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? timer = null,}) {
  return _then(TicTacToeRules(
timer: null == timer ? _self.timer : timer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class RungRules extends GameRules {
  const RungRules({this.isDouble = false, this.target = 0, this.timer = 20}): super._();
  

/// Double sir: only two tricks in a row are taken. Otherwise every trick
/// counts at once, which is single sir.
@JsonKey() final  bool isDouble;
/// Points to win the game. 0 plays one hand.
@JsonKey() final  int target;
@override@JsonKey() final  int timer;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RungRulesCopyWith<RungRules> get copyWith => _$RungRulesCopyWithImpl<RungRules>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RungRules&&(identical(other.isDouble, isDouble) || other.isDouble == isDouble)&&(identical(other.target, target) || other.target == target)&&(identical(other.timer, timer) || other.timer == timer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isDouble,target,timer);
}

@override
String toString() {
    return 'GameRules.rung(isDouble: $isDouble, target: $target, timer: $timer)';
}


}

/// @nodoc
abstract mixin class $RungRulesCopyWith<$Res> implements $GameRulesCopyWith<$Res> {
  factory $RungRulesCopyWith(RungRules value, $Res Function(RungRules) _then) = _$RungRulesCopyWithImpl;
@override @useResult
$Res call({
 bool isDouble, int target, int timer
});




}
/// @nodoc
class _$RungRulesCopyWithImpl<$Res>
    implements $RungRulesCopyWith<$Res> {
  _$RungRulesCopyWithImpl(this._self, this._then);

  final RungRules _self;
  final $Res Function(RungRules) _then;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isDouble = null,Object? target = null,Object? timer = null,}) {
  return _then(RungRules(
isDouble: null == isDouble ? _self.isDouble : isDouble // ignore: cast_nullable_to_non_nullable
as bool,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as int,timer: null == timer ? _self.timer : timer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CallBreakRules extends GameRules {
  const CallBreakRules({this.hands = 5, this.timer = 20}): super._();
  

/// How many hands a game has.
@JsonKey() final  int hands;
@override@JsonKey() final  int timer;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CallBreakRulesCopyWith<CallBreakRules> get copyWith => _$CallBreakRulesCopyWithImpl<CallBreakRules>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CallBreakRules&&(identical(other.hands, hands) || other.hands == hands)&&(identical(other.timer, timer) || other.timer == timer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,hands,timer);
}

@override
String toString() {
    return 'GameRules.callBreak(hands: $hands, timer: $timer)';
}


}

/// @nodoc
abstract mixin class $CallBreakRulesCopyWith<$Res> implements $GameRulesCopyWith<$Res> {
  factory $CallBreakRulesCopyWith(CallBreakRules value, $Res Function(CallBreakRules) _then) = _$CallBreakRulesCopyWithImpl;
@override @useResult
$Res call({
 int hands, int timer
});




}
/// @nodoc
class _$CallBreakRulesCopyWithImpl<$Res>
    implements $CallBreakRulesCopyWith<$Res> {
  _$CallBreakRulesCopyWithImpl(this._self, this._then);

  final CallBreakRules _self;
  final $Res Function(CallBreakRules) _then;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hands = null,Object? timer = null,}) {
  return _then(CallBreakRules(
hands: null == hands ? _self.hands : hands // ignore: cast_nullable_to_non_nullable
as int,timer: null == timer ? _self.timer : timer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class BluffRules extends GameRules {
  const BluffRules({this.timer = 20}): super._();
  

@override@JsonKey() final  int timer;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BluffRulesCopyWith<BluffRules> get copyWith => _$BluffRulesCopyWithImpl<BluffRules>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BluffRules&&(identical(other.timer, timer) || other.timer == timer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,timer);
}

@override
String toString() {
    return 'GameRules.bluff(timer: $timer)';
}


}

/// @nodoc
abstract mixin class $BluffRulesCopyWith<$Res> implements $GameRulesCopyWith<$Res> {
  factory $BluffRulesCopyWith(BluffRules value, $Res Function(BluffRules) _then) = _$BluffRulesCopyWithImpl;
@override @useResult
$Res call({
 int timer
});




}
/// @nodoc
class _$BluffRulesCopyWithImpl<$Res>
    implements $BluffRulesCopyWith<$Res> {
  _$BluffRulesCopyWithImpl(this._self, this._then);

  final BluffRules _self;
  final $Res Function(BluffRules) _then;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? timer = null,}) {
  return _then(BluffRules(
timer: null == timer ? _self.timer : timer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class ArcheryRules extends GameRules {
  const ArcheryRules({this.isFar = false, this.rounds = 3, this.timer = 20}): super._();
  

/// From 40 to 90 metres at the large face. Otherwise from 10 to 35 at the
/// small one.
@JsonKey() final  bool isFar;
/// How often the target moves back: 3 or 6 rounds of three arrows.
@JsonKey() final  int rounds;
@override@JsonKey() final  int timer;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArcheryRulesCopyWith<ArcheryRules> get copyWith => _$ArcheryRulesCopyWithImpl<ArcheryRules>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ArcheryRules&&(identical(other.isFar, isFar) || other.isFar == isFar)&&(identical(other.rounds, rounds) || other.rounds == rounds)&&(identical(other.timer, timer) || other.timer == timer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isFar,rounds,timer);
}

@override
String toString() {
    return 'GameRules.archery(isFar: $isFar, rounds: $rounds, timer: $timer)';
}


}

/// @nodoc
abstract mixin class $ArcheryRulesCopyWith<$Res> implements $GameRulesCopyWith<$Res> {
  factory $ArcheryRulesCopyWith(ArcheryRules value, $Res Function(ArcheryRules) _then) = _$ArcheryRulesCopyWithImpl;
@override @useResult
$Res call({
 bool isFar, int rounds, int timer
});




}
/// @nodoc
class _$ArcheryRulesCopyWithImpl<$Res>
    implements $ArcheryRulesCopyWith<$Res> {
  _$ArcheryRulesCopyWithImpl(this._self, this._then);

  final ArcheryRules _self;
  final $Res Function(ArcheryRules) _then;

/// Create a copy of GameRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isFar = null,Object? rounds = null,Object? timer = null,}) {
  return _then(ArcheryRules(
isFar: null == isFar ? _self.isFar : isFar // ignore: cast_nullable_to_non_nullable
as bool,rounds: null == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int,timer: null == timer ? _self.timer : timer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
