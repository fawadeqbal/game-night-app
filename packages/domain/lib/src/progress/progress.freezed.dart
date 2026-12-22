// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Money {

 int get coins; int get gems;
/// Create a copy of Money
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoneyCopyWith<Money> get copyWith => _$MoneyCopyWithImpl<Money>(this as Money, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Money;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Money&&(identical(other.coins, _this.coins) || other.coins == _this.coins)&&(identical(other.gems, _this.gems) || other.gems == _this.gems));
}


@override
int get hashCode {
  final _this = this as Money;
  return Object.hash(runtimeType,_this.coins,_this.gems);
}

@override
String toString() {
  final _this = this as Money;
  return 'Money(coins: ${_this.coins}, gems: ${_this.gems})';
}


}

/// @nodoc
abstract mixin class $MoneyCopyWith<$Res>  {
  factory $MoneyCopyWith(Money value, $Res Function(Money) _then) = _$MoneyCopyWithImpl;
@useResult
$Res call({
 int coins, int gems
});




}
/// @nodoc
class _$MoneyCopyWithImpl<$Res>
    implements $MoneyCopyWith<$Res> {
  _$MoneyCopyWithImpl(this._self, this._then);

  final Money _self;
  final $Res Function(Money) _then;

/// Create a copy of Money
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? coins = null,Object? gems = null,}) {
  return _then(Money(
coins: null == coins ? _self.coins : coins // ignore: cast_nullable_to_non_nullable
as int,gems: null == gems ? _self.gems : gems // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Money].
extension MoneyPatterns on Money {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Money value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Money() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Money value)  $default,){
final _that = this;
switch (_that) {
case _Money():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Money value)?  $default,){
final _that = this;
switch (_that) {
case _Money() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int coins,  int gems)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Money() when $default != null:
return $default(_that.coins,_that.gems);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int coins,  int gems)  $default,) {final _that = this;
switch (_that) {
case _Money():
return $default(_that.coins,_that.gems);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int coins,  int gems)?  $default,) {final _that = this;
switch (_that) {
case _Money() when $default != null:
return $default(_that.coins,_that.gems);case _:
  return null;

}
}

}

/// @nodoc


class _Money implements Money {
  const _Money({this.coins = 0, this.gems = 0});
  

@override@JsonKey() final  int coins;
@override@JsonKey() final  int gems;

/// Create a copy of Money
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoneyCopyWith<_Money> get copyWith => __$MoneyCopyWithImpl<_Money>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Money&&(identical(other.coins, coins) || other.coins == coins)&&(identical(other.gems, gems) || other.gems == gems));
}


@override
int get hashCode {
    return Object.hash(runtimeType,coins,gems);
}

@override
String toString() {
    return 'Money(coins: $coins, gems: $gems)';
}


}

/// @nodoc
abstract mixin class _$MoneyCopyWith<$Res> implements $MoneyCopyWith<$Res> {
  factory _$MoneyCopyWith(_Money value, $Res Function(_Money) _then) = __$MoneyCopyWithImpl;
@override @useResult
$Res call({
 int coins, int gems
});




}
/// @nodoc
class __$MoneyCopyWithImpl<$Res>
    implements _$MoneyCopyWith<$Res> {
  __$MoneyCopyWithImpl(this._self, this._then);

  final _Money _self;
  final $Res Function(_Money) _then;

/// Create a copy of Money
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? coins = null,Object? gems = null,}) {
  return _then(_Money(
coins: null == coins ? _self.coins : coins // ignore: cast_nullable_to_non_nullable
as int,gems: null == gems ? _self.gems : gems // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$Progress {

 Money get balance; int get xp; int get level;/// XP into the current level, out of 100.
 int get intoLevel; int get streak; int get bestStreak; bool get claimedToday;/// Streak freezes the next claim will use. 0 when none are needed.
 int get freezesNeeded; List<DailyChallenge> get challenges; int get swapsUsed; SwapCost get swapCost;/// The free top-up for players who ran low is there to take.
 bool get canTopUp;/// Games left with double coins and XP.
 int get boostGames;/// What the player owns, as `kind:id`, such as `dice:gold`.
 Set<String> get owned;/// Consumables by id, such as `freeze`.
 Map<String, int> get items;/// What is worn, by kind: `dice`, `theme`, `frame`, `title`, `sound`.
 Map<String, String> get equipped;/// The server's day, which daily rewards and challenges follow.
 DateTime get today;/// Day 1 to 7 of the reward waiting. Null once claimed.
 int? get nextRewardDay;/// Free rolls of the Lucky dice left today.
 int get luckyLeft;/// A play of the Lucky dice that wasn't cashed in.
 LuckyPlay? get lucky;
/// Create a copy of Progress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgressCopyWith<Progress> get copyWith => _$ProgressCopyWithImpl<Progress>(this as Progress, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Progress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Progress&&(identical(other.balance, _this.balance) || other.balance == _this.balance)&&(identical(other.xp, _this.xp) || other.xp == _this.xp)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.intoLevel, _this.intoLevel) || other.intoLevel == _this.intoLevel)&&(identical(other.streak, _this.streak) || other.streak == _this.streak)&&(identical(other.bestStreak, _this.bestStreak) || other.bestStreak == _this.bestStreak)&&(identical(other.claimedToday, _this.claimedToday) || other.claimedToday == _this.claimedToday)&&(identical(other.freezesNeeded, _this.freezesNeeded) || other.freezesNeeded == _this.freezesNeeded)&&const DeepCollectionEquality().equals(other.challenges, _this.challenges)&&(identical(other.swapsUsed, _this.swapsUsed) || other.swapsUsed == _this.swapsUsed)&&(identical(other.swapCost, _this.swapCost) || other.swapCost == _this.swapCost)&&(identical(other.canTopUp, _this.canTopUp) || other.canTopUp == _this.canTopUp)&&(identical(other.boostGames, _this.boostGames) || other.boostGames == _this.boostGames)&&const DeepCollectionEquality().equals(other.owned, _this.owned)&&const DeepCollectionEquality().equals(other.items, _this.items)&&const DeepCollectionEquality().equals(other.equipped, _this.equipped)&&(identical(other.today, _this.today) || other.today == _this.today)&&(identical(other.nextRewardDay, _this.nextRewardDay) || other.nextRewardDay == _this.nextRewardDay)&&(identical(other.luckyLeft, _this.luckyLeft) || other.luckyLeft == _this.luckyLeft)&&(identical(other.lucky, _this.lucky) || other.lucky == _this.lucky));
}


@override
int get hashCode {
  final _this = this as Progress;
  return Object.hashAll([runtimeType,_this.balance,_this.xp,_this.level,_this.intoLevel,_this.streak,_this.bestStreak,_this.claimedToday,_this.freezesNeeded,const DeepCollectionEquality().hash(_this.challenges),_this.swapsUsed,_this.swapCost,_this.canTopUp,_this.boostGames,const DeepCollectionEquality().hash(_this.owned),const DeepCollectionEquality().hash(_this.items),const DeepCollectionEquality().hash(_this.equipped),_this.today,_this.nextRewardDay,_this.luckyLeft,_this.lucky]);
}

@override
String toString() {
  final _this = this as Progress;
  return 'Progress(balance: ${_this.balance}, xp: ${_this.xp}, level: ${_this.level}, intoLevel: ${_this.intoLevel}, streak: ${_this.streak}, bestStreak: ${_this.bestStreak}, claimedToday: ${_this.claimedToday}, freezesNeeded: ${_this.freezesNeeded}, challenges: ${_this.challenges}, swapsUsed: ${_this.swapsUsed}, swapCost: ${_this.swapCost}, canTopUp: ${_this.canTopUp}, boostGames: ${_this.boostGames}, owned: ${_this.owned}, items: ${_this.items}, equipped: ${_this.equipped}, today: ${_this.today}, nextRewardDay: ${_this.nextRewardDay}, luckyLeft: ${_this.luckyLeft}, lucky: ${_this.lucky})';
}


}

/// @nodoc
abstract mixin class $ProgressCopyWith<$Res>  {
  factory $ProgressCopyWith(Progress value, $Res Function(Progress) _then) = _$ProgressCopyWithImpl;
@useResult
$Res call({
 Money balance, int xp, int level, int intoLevel, int streak, int bestStreak, bool claimedToday, int freezesNeeded, List<DailyChallenge> challenges, int swapsUsed, SwapCost swapCost, bool canTopUp, int boostGames, Set<String> owned, Map<String, int> items, Map<String, String> equipped, DateTime today, int? nextRewardDay, int luckyLeft, LuckyPlay? lucky
});


$MoneyCopyWith<$Res> get balance;

}
/// @nodoc
class _$ProgressCopyWithImpl<$Res>
    implements $ProgressCopyWith<$Res> {
  _$ProgressCopyWithImpl(this._self, this._then);

  final Progress _self;
  final $Res Function(Progress) _then;

/// Create a copy of Progress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? balance = null,Object? xp = null,Object? level = null,Object? intoLevel = null,Object? streak = null,Object? bestStreak = null,Object? claimedToday = null,Object? freezesNeeded = null,Object? challenges = null,Object? swapsUsed = null,Object? swapCost = null,Object? canTopUp = null,Object? boostGames = null,Object? owned = null,Object? items = null,Object? equipped = null,Object? today = null,Object? nextRewardDay = freezed,Object? luckyLeft = null,Object? lucky = freezed,}) {
  return _then(Progress(
balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as Money,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,intoLevel: null == intoLevel ? _self.intoLevel : intoLevel // ignore: cast_nullable_to_non_nullable
as int,streak: null == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as int,bestStreak: null == bestStreak ? _self.bestStreak : bestStreak // ignore: cast_nullable_to_non_nullable
as int,claimedToday: null == claimedToday ? _self.claimedToday : claimedToday // ignore: cast_nullable_to_non_nullable
as bool,freezesNeeded: null == freezesNeeded ? _self.freezesNeeded : freezesNeeded // ignore: cast_nullable_to_non_nullable
as int,challenges: null == challenges ? _self.challenges : challenges // ignore: cast_nullable_to_non_nullable
as List<DailyChallenge>,swapsUsed: null == swapsUsed ? _self.swapsUsed : swapsUsed // ignore: cast_nullable_to_non_nullable
as int,swapCost: null == swapCost ? _self.swapCost : swapCost // ignore: cast_nullable_to_non_nullable
as SwapCost,canTopUp: null == canTopUp ? _self.canTopUp : canTopUp // ignore: cast_nullable_to_non_nullable
as bool,boostGames: null == boostGames ? _self.boostGames : boostGames // ignore: cast_nullable_to_non_nullable
as int,owned: null == owned ? _self.owned : owned // ignore: cast_nullable_to_non_nullable
as Set<String>,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as Map<String, int>,equipped: null == equipped ? _self.equipped : equipped // ignore: cast_nullable_to_non_nullable
as Map<String, String>,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,nextRewardDay: freezed == nextRewardDay ? _self.nextRewardDay : nextRewardDay // ignore: cast_nullable_to_non_nullable
as int?,luckyLeft: null == luckyLeft ? _self.luckyLeft : luckyLeft // ignore: cast_nullable_to_non_nullable
as int,lucky: freezed == lucky ? _self.lucky : lucky // ignore: cast_nullable_to_non_nullable
as LuckyPlay?,
  ));
}
/// Create a copy of Progress
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get balance {
  
  return $MoneyCopyWith<$Res>(_self.balance, (value) {
    return _then(_self.copyWith(balance: value));
  });
}
}


/// Adds pattern-matching-related methods to [Progress].
extension ProgressPatterns on Progress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Progress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Progress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Progress value)  $default,){
final _that = this;
switch (_that) {
case _Progress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Progress value)?  $default,){
final _that = this;
switch (_that) {
case _Progress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Money balance,  int xp,  int level,  int intoLevel,  int streak,  int bestStreak,  bool claimedToday,  int freezesNeeded,  List<DailyChallenge> challenges,  int swapsUsed,  SwapCost swapCost,  bool canTopUp,  int boostGames,  Set<String> owned,  Map<String, int> items,  Map<String, String> equipped,  DateTime today,  int? nextRewardDay,  int luckyLeft,  LuckyPlay? lucky)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Progress() when $default != null:
return $default(_that.balance,_that.xp,_that.level,_that.intoLevel,_that.streak,_that.bestStreak,_that.claimedToday,_that.freezesNeeded,_that.challenges,_that.swapsUsed,_that.swapCost,_that.canTopUp,_that.boostGames,_that.owned,_that.items,_that.equipped,_that.today,_that.nextRewardDay,_that.luckyLeft,_that.lucky);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Money balance,  int xp,  int level,  int intoLevel,  int streak,  int bestStreak,  bool claimedToday,  int freezesNeeded,  List<DailyChallenge> challenges,  int swapsUsed,  SwapCost swapCost,  bool canTopUp,  int boostGames,  Set<String> owned,  Map<String, int> items,  Map<String, String> equipped,  DateTime today,  int? nextRewardDay,  int luckyLeft,  LuckyPlay? lucky)  $default,) {final _that = this;
switch (_that) {
case _Progress():
return $default(_that.balance,_that.xp,_that.level,_that.intoLevel,_that.streak,_that.bestStreak,_that.claimedToday,_that.freezesNeeded,_that.challenges,_that.swapsUsed,_that.swapCost,_that.canTopUp,_that.boostGames,_that.owned,_that.items,_that.equipped,_that.today,_that.nextRewardDay,_that.luckyLeft,_that.lucky);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Money balance,  int xp,  int level,  int intoLevel,  int streak,  int bestStreak,  bool claimedToday,  int freezesNeeded,  List<DailyChallenge> challenges,  int swapsUsed,  SwapCost swapCost,  bool canTopUp,  int boostGames,  Set<String> owned,  Map<String, int> items,  Map<String, String> equipped,  DateTime today,  int? nextRewardDay,  int luckyLeft,  LuckyPlay? lucky)?  $default,) {final _that = this;
switch (_that) {
case _Progress() when $default != null:
return $default(_that.balance,_that.xp,_that.level,_that.intoLevel,_that.streak,_that.bestStreak,_that.claimedToday,_that.freezesNeeded,_that.challenges,_that.swapsUsed,_that.swapCost,_that.canTopUp,_that.boostGames,_that.owned,_that.items,_that.equipped,_that.today,_that.nextRewardDay,_that.luckyLeft,_that.lucky);case _:
  return null;

}
}

}

/// @nodoc


class _Progress extends Progress {
  const _Progress({required this.balance, required this.xp, required this.level, required this.intoLevel, required this.streak, required this.bestStreak, required this.claimedToday, required this.freezesNeeded, required  List<DailyChallenge> challenges, required this.swapsUsed, required this.swapCost, required this.canTopUp, required this.boostGames, required  Set<String> owned, required  Map<String, int> items, required  Map<String, String> equipped, required this.today, this.nextRewardDay, this.luckyLeft = 0, this.lucky}): _challenges = challenges,_owned = owned,_items = items,_equipped = equipped,super._();
  

@override final  Money balance;
@override final  int xp;
@override final  int level;
/// XP into the current level, out of 100.
@override final  int intoLevel;
@override final  int streak;
@override final  int bestStreak;
@override final  bool claimedToday;
/// Streak freezes the next claim will use. 0 when none are needed.
@override final  int freezesNeeded;
 final  List<DailyChallenge> _challenges;
@override List<DailyChallenge> get challenges {
  if (_challenges is EqualUnmodifiableListView) return _challenges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_challenges);
}

@override final  int swapsUsed;
@override final  SwapCost swapCost;
/// The free top-up for players who ran low is there to take.
@override final  bool canTopUp;
/// Games left with double coins and XP.
@override final  int boostGames;
/// What the player owns, as `kind:id`, such as `dice:gold`.
 final  Set<String> _owned;
/// What the player owns, as `kind:id`, such as `dice:gold`.
@override Set<String> get owned {
  if (_owned is EqualUnmodifiableSetView) return _owned;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_owned);
}

/// Consumables by id, such as `freeze`.
 final  Map<String, int> _items;
/// Consumables by id, such as `freeze`.
@override Map<String, int> get items {
  if (_items is EqualUnmodifiableMapView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_items);
}

/// What is worn, by kind: `dice`, `theme`, `frame`, `title`, `sound`.
 final  Map<String, String> _equipped;
/// What is worn, by kind: `dice`, `theme`, `frame`, `title`, `sound`.
@override Map<String, String> get equipped {
  if (_equipped is EqualUnmodifiableMapView) return _equipped;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_equipped);
}

/// The server's day, which daily rewards and challenges follow.
@override final  DateTime today;
/// Day 1 to 7 of the reward waiting. Null once claimed.
@override final  int? nextRewardDay;
/// Free rolls of the Lucky dice left today.
@override@JsonKey() final  int luckyLeft;
/// A play of the Lucky dice that wasn't cashed in.
@override final  LuckyPlay? lucky;

/// Create a copy of Progress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgressCopyWith<_Progress> get copyWith => __$ProgressCopyWithImpl<_Progress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Progress&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.xp, xp) || other.xp == xp)&&(identical(other.level, level) || other.level == level)&&(identical(other.intoLevel, intoLevel) || other.intoLevel == intoLevel)&&(identical(other.streak, streak) || other.streak == streak)&&(identical(other.bestStreak, bestStreak) || other.bestStreak == bestStreak)&&(identical(other.claimedToday, claimedToday) || other.claimedToday == claimedToday)&&(identical(other.freezesNeeded, freezesNeeded) || other.freezesNeeded == freezesNeeded)&&const DeepCollectionEquality().equals(other.challenges, _challenges)&&(identical(other.swapsUsed, swapsUsed) || other.swapsUsed == swapsUsed)&&(identical(other.swapCost, swapCost) || other.swapCost == swapCost)&&(identical(other.canTopUp, canTopUp) || other.canTopUp == canTopUp)&&(identical(other.boostGames, boostGames) || other.boostGames == boostGames)&&const DeepCollectionEquality().equals(other.owned, _owned)&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.equipped, _equipped)&&(identical(other.today, today) || other.today == today)&&(identical(other.nextRewardDay, nextRewardDay) || other.nextRewardDay == nextRewardDay)&&(identical(other.luckyLeft, luckyLeft) || other.luckyLeft == luckyLeft)&&(identical(other.lucky, lucky) || other.lucky == lucky));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,balance,xp,level,intoLevel,streak,bestStreak,claimedToday,freezesNeeded,const DeepCollectionEquality().hash(_challenges),swapsUsed,swapCost,canTopUp,boostGames,const DeepCollectionEquality().hash(_owned),const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_equipped),today,nextRewardDay,luckyLeft,lucky]);
}

@override
String toString() {
    return 'Progress(balance: $balance, xp: $xp, level: $level, intoLevel: $intoLevel, streak: $streak, bestStreak: $bestStreak, claimedToday: $claimedToday, freezesNeeded: $freezesNeeded, challenges: $challenges, swapsUsed: $swapsUsed, swapCost: $swapCost, canTopUp: $canTopUp, boostGames: $boostGames, owned: $owned, items: $items, equipped: $equipped, today: $today, nextRewardDay: $nextRewardDay, luckyLeft: $luckyLeft, lucky: $lucky)';
}


}

/// @nodoc
abstract mixin class _$ProgressCopyWith<$Res> implements $ProgressCopyWith<$Res> {
  factory _$ProgressCopyWith(_Progress value, $Res Function(_Progress) _then) = __$ProgressCopyWithImpl;
@override @useResult
$Res call({
 Money balance, int xp, int level, int intoLevel, int streak, int bestStreak, bool claimedToday, int freezesNeeded, List<DailyChallenge> challenges, int swapsUsed, SwapCost swapCost, bool canTopUp, int boostGames, Set<String> owned, Map<String, int> items, Map<String, String> equipped, DateTime today, int? nextRewardDay, int luckyLeft, LuckyPlay? lucky
});


@override $MoneyCopyWith<$Res> get balance;

}
/// @nodoc
class __$ProgressCopyWithImpl<$Res>
    implements _$ProgressCopyWith<$Res> {
  __$ProgressCopyWithImpl(this._self, this._then);

  final _Progress _self;
  final $Res Function(_Progress) _then;

/// Create a copy of Progress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? balance = null,Object? xp = null,Object? level = null,Object? intoLevel = null,Object? streak = null,Object? bestStreak = null,Object? claimedToday = null,Object? freezesNeeded = null,Object? challenges = null,Object? swapsUsed = null,Object? swapCost = null,Object? canTopUp = null,Object? boostGames = null,Object? owned = null,Object? items = null,Object? equipped = null,Object? today = null,Object? nextRewardDay = freezed,Object? luckyLeft = null,Object? lucky = freezed,}) {
  return _then(_Progress(
balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as Money,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,intoLevel: null == intoLevel ? _self.intoLevel : intoLevel // ignore: cast_nullable_to_non_nullable
as int,streak: null == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as int,bestStreak: null == bestStreak ? _self.bestStreak : bestStreak // ignore: cast_nullable_to_non_nullable
as int,claimedToday: null == claimedToday ? _self.claimedToday : claimedToday // ignore: cast_nullable_to_non_nullable
as bool,freezesNeeded: null == freezesNeeded ? _self.freezesNeeded : freezesNeeded // ignore: cast_nullable_to_non_nullable
as int,challenges: null == challenges ? _self._challenges : challenges // ignore: cast_nullable_to_non_nullable
as List<DailyChallenge>,swapsUsed: null == swapsUsed ? _self.swapsUsed : swapsUsed // ignore: cast_nullable_to_non_nullable
as int,swapCost: null == swapCost ? _self.swapCost : swapCost // ignore: cast_nullable_to_non_nullable
as SwapCost,canTopUp: null == canTopUp ? _self.canTopUp : canTopUp // ignore: cast_nullable_to_non_nullable
as bool,boostGames: null == boostGames ? _self.boostGames : boostGames // ignore: cast_nullable_to_non_nullable
as int,owned: null == owned ? _self._owned : owned // ignore: cast_nullable_to_non_nullable
as Set<String>,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as Map<String, int>,equipped: null == equipped ? _self._equipped : equipped // ignore: cast_nullable_to_non_nullable
as Map<String, String>,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,nextRewardDay: freezed == nextRewardDay ? _self.nextRewardDay : nextRewardDay // ignore: cast_nullable_to_non_nullable
as int?,luckyLeft: null == luckyLeft ? _self.luckyLeft : luckyLeft // ignore: cast_nullable_to_non_nullable
as int,lucky: freezed == lucky ? _self.lucky : lucky // ignore: cast_nullable_to_non_nullable
as LuckyPlay?,
  ));
}

/// Create a copy of Progress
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
mixin _$DailyChallenge {

 String get id; int get goal; int get progress; int get xp; int get coins; bool get done;
/// Create a copy of DailyChallenge
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyChallengeCopyWith<DailyChallenge> get copyWith => _$DailyChallengeCopyWithImpl<DailyChallenge>(this as DailyChallenge, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DailyChallenge;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyChallenge&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.goal, _this.goal) || other.goal == _this.goal)&&(identical(other.progress, _this.progress) || other.progress == _this.progress)&&(identical(other.xp, _this.xp) || other.xp == _this.xp)&&(identical(other.coins, _this.coins) || other.coins == _this.coins)&&(identical(other.done, _this.done) || other.done == _this.done));
}


@override
int get hashCode {
  final _this = this as DailyChallenge;
  return Object.hash(runtimeType,_this.id,_this.goal,_this.progress,_this.xp,_this.coins,_this.done);
}

@override
String toString() {
  final _this = this as DailyChallenge;
  return 'DailyChallenge(id: ${_this.id}, goal: ${_this.goal}, progress: ${_this.progress}, xp: ${_this.xp}, coins: ${_this.coins}, done: ${_this.done})';
}


}

/// @nodoc
abstract mixin class $DailyChallengeCopyWith<$Res>  {
  factory $DailyChallengeCopyWith(DailyChallenge value, $Res Function(DailyChallenge) _then) = _$DailyChallengeCopyWithImpl;
@useResult
$Res call({
 String id, int goal, int progress, int xp, int coins, bool done
});




}
/// @nodoc
class _$DailyChallengeCopyWithImpl<$Res>
    implements $DailyChallengeCopyWith<$Res> {
  _$DailyChallengeCopyWithImpl(this._self, this._then);

  final DailyChallenge _self;
  final $Res Function(DailyChallenge) _then;

/// Create a copy of DailyChallenge
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? goal = null,Object? progress = null,Object? xp = null,Object? coins = null,Object? done = null,}) {
  return _then(DailyChallenge(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as int,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,coins: null == coins ? _self.coins : coins // ignore: cast_nullable_to_non_nullable
as int,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyChallenge].
extension DailyChallengePatterns on DailyChallenge {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyChallenge value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyChallenge() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyChallenge value)  $default,){
final _that = this;
switch (_that) {
case _DailyChallenge():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyChallenge value)?  $default,){
final _that = this;
switch (_that) {
case _DailyChallenge() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int goal,  int progress,  int xp,  int coins,  bool done)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyChallenge() when $default != null:
return $default(_that.id,_that.goal,_that.progress,_that.xp,_that.coins,_that.done);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int goal,  int progress,  int xp,  int coins,  bool done)  $default,) {final _that = this;
switch (_that) {
case _DailyChallenge():
return $default(_that.id,_that.goal,_that.progress,_that.xp,_that.coins,_that.done);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int goal,  int progress,  int xp,  int coins,  bool done)?  $default,) {final _that = this;
switch (_that) {
case _DailyChallenge() when $default != null:
return $default(_that.id,_that.goal,_that.progress,_that.xp,_that.coins,_that.done);case _:
  return null;

}
}

}

/// @nodoc


class _DailyChallenge implements DailyChallenge {
  const _DailyChallenge({required this.id, required this.goal, required this.progress, required this.xp, required this.coins, required this.done});
  

@override final  String id;
@override final  int goal;
@override final  int progress;
@override final  int xp;
@override final  int coins;
@override final  bool done;

/// Create a copy of DailyChallenge
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyChallengeCopyWith<_DailyChallenge> get copyWith => __$DailyChallengeCopyWithImpl<_DailyChallenge>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyChallenge&&(identical(other.id, id) || other.id == id)&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.xp, xp) || other.xp == xp)&&(identical(other.coins, coins) || other.coins == coins)&&(identical(other.done, done) || other.done == done));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,goal,progress,xp,coins,done);
}

@override
String toString() {
    return 'DailyChallenge(id: $id, goal: $goal, progress: $progress, xp: $xp, coins: $coins, done: $done)';
}


}

/// @nodoc
abstract mixin class _$DailyChallengeCopyWith<$Res> implements $DailyChallengeCopyWith<$Res> {
  factory _$DailyChallengeCopyWith(_DailyChallenge value, $Res Function(_DailyChallenge) _then) = __$DailyChallengeCopyWithImpl;
@override @useResult
$Res call({
 String id, int goal, int progress, int xp, int coins, bool done
});




}
/// @nodoc
class __$DailyChallengeCopyWithImpl<$Res>
    implements _$DailyChallengeCopyWith<$Res> {
  __$DailyChallengeCopyWithImpl(this._self, this._then);

  final _DailyChallenge _self;
  final $Res Function(_DailyChallenge) _then;

/// Create a copy of DailyChallenge
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? goal = null,Object? progress = null,Object? xp = null,Object? coins = null,Object? done = null,}) {
  return _then(_DailyChallenge(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as int,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,coins: null == coins ? _self.coins : coins // ignore: cast_nullable_to_non_nullable
as int,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$DailyReward {

 int get day; Money get money; int get xp; int get streak; int get freezesUsed;
/// Create a copy of DailyReward
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyRewardCopyWith<DailyReward> get copyWith => _$DailyRewardCopyWithImpl<DailyReward>(this as DailyReward, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DailyReward;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyReward&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.money, _this.money) || other.money == _this.money)&&(identical(other.xp, _this.xp) || other.xp == _this.xp)&&(identical(other.streak, _this.streak) || other.streak == _this.streak)&&(identical(other.freezesUsed, _this.freezesUsed) || other.freezesUsed == _this.freezesUsed));
}


@override
int get hashCode {
  final _this = this as DailyReward;
  return Object.hash(runtimeType,_this.day,_this.money,_this.xp,_this.streak,_this.freezesUsed);
}

@override
String toString() {
  final _this = this as DailyReward;
  return 'DailyReward(day: ${_this.day}, money: ${_this.money}, xp: ${_this.xp}, streak: ${_this.streak}, freezesUsed: ${_this.freezesUsed})';
}


}

/// @nodoc
abstract mixin class $DailyRewardCopyWith<$Res>  {
  factory $DailyRewardCopyWith(DailyReward value, $Res Function(DailyReward) _then) = _$DailyRewardCopyWithImpl;
@useResult
$Res call({
 int day, Money money, int xp, int streak, int freezesUsed
});


$MoneyCopyWith<$Res> get money;

}
/// @nodoc
class _$DailyRewardCopyWithImpl<$Res>
    implements $DailyRewardCopyWith<$Res> {
  _$DailyRewardCopyWithImpl(this._self, this._then);

  final DailyReward _self;
  final $Res Function(DailyReward) _then;

/// Create a copy of DailyReward
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? money = null,Object? xp = null,Object? streak = null,Object? freezesUsed = null,}) {
  return _then(DailyReward(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,money: null == money ? _self.money : money // ignore: cast_nullable_to_non_nullable
as Money,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,streak: null == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as int,freezesUsed: null == freezesUsed ? _self.freezesUsed : freezesUsed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of DailyReward
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get money {
  
  return $MoneyCopyWith<$Res>(_self.money, (value) {
    return _then(_self.copyWith(money: value));
  });
}
}


/// Adds pattern-matching-related methods to [DailyReward].
extension DailyRewardPatterns on DailyReward {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyReward value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyReward() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyReward value)  $default,){
final _that = this;
switch (_that) {
case _DailyReward():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyReward value)?  $default,){
final _that = this;
switch (_that) {
case _DailyReward() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int day,  Money money,  int xp,  int streak,  int freezesUsed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyReward() when $default != null:
return $default(_that.day,_that.money,_that.xp,_that.streak,_that.freezesUsed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int day,  Money money,  int xp,  int streak,  int freezesUsed)  $default,) {final _that = this;
switch (_that) {
case _DailyReward():
return $default(_that.day,_that.money,_that.xp,_that.streak,_that.freezesUsed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int day,  Money money,  int xp,  int streak,  int freezesUsed)?  $default,) {final _that = this;
switch (_that) {
case _DailyReward() when $default != null:
return $default(_that.day,_that.money,_that.xp,_that.streak,_that.freezesUsed);case _:
  return null;

}
}

}

/// @nodoc


class _DailyReward implements DailyReward {
  const _DailyReward({required this.day, required this.money, required this.xp, required this.streak, required this.freezesUsed});
  

@override final  int day;
@override final  Money money;
@override final  int xp;
@override final  int streak;
@override final  int freezesUsed;

/// Create a copy of DailyReward
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyRewardCopyWith<_DailyReward> get copyWith => __$DailyRewardCopyWithImpl<_DailyReward>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyReward&&(identical(other.day, day) || other.day == day)&&(identical(other.money, money) || other.money == money)&&(identical(other.xp, xp) || other.xp == xp)&&(identical(other.streak, streak) || other.streak == streak)&&(identical(other.freezesUsed, freezesUsed) || other.freezesUsed == freezesUsed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,day,money,xp,streak,freezesUsed);
}

@override
String toString() {
    return 'DailyReward(day: $day, money: $money, xp: $xp, streak: $streak, freezesUsed: $freezesUsed)';
}


}

/// @nodoc
abstract mixin class _$DailyRewardCopyWith<$Res> implements $DailyRewardCopyWith<$Res> {
  factory _$DailyRewardCopyWith(_DailyReward value, $Res Function(_DailyReward) _then) = __$DailyRewardCopyWithImpl;
@override @useResult
$Res call({
 int day, Money money, int xp, int streak, int freezesUsed
});


@override $MoneyCopyWith<$Res> get money;

}
/// @nodoc
class __$DailyRewardCopyWithImpl<$Res>
    implements _$DailyRewardCopyWith<$Res> {
  __$DailyRewardCopyWithImpl(this._self, this._then);

  final _DailyReward _self;
  final $Res Function(_DailyReward) _then;

/// Create a copy of DailyReward
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? money = null,Object? xp = null,Object? streak = null,Object? freezesUsed = null,}) {
  return _then(_DailyReward(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,money: null == money ? _self.money : money // ignore: cast_nullable_to_non_nullable
as Money,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,streak: null == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as int,freezesUsed: null == freezesUsed ? _self.freezesUsed : freezesUsed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of DailyReward
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get money {
  
  return $MoneyCopyWith<$Res>(_self.money, (value) {
    return _then(_self.copyWith(money: value));
  });
}
}

/// @nodoc
mixin _$WalletEntry {

 int get id; DateTime get at; Money get change; Money get balance;/// Why, such as `daily` or `level:4`.
 String get reason;
/// Create a copy of WalletEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletEntryCopyWith<WalletEntry> get copyWith => _$WalletEntryCopyWithImpl<WalletEntry>(this as WalletEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WalletEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.change, _this.change) || other.change == _this.change)&&(identical(other.balance, _this.balance) || other.balance == _this.balance)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}


@override
int get hashCode {
  final _this = this as WalletEntry;
  return Object.hash(runtimeType,_this.id,_this.at,_this.change,_this.balance,_this.reason);
}

@override
String toString() {
  final _this = this as WalletEntry;
  return 'WalletEntry(id: ${_this.id}, at: ${_this.at}, change: ${_this.change}, balance: ${_this.balance}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $WalletEntryCopyWith<$Res>  {
  factory $WalletEntryCopyWith(WalletEntry value, $Res Function(WalletEntry) _then) = _$WalletEntryCopyWithImpl;
@useResult
$Res call({
 int id, DateTime at, Money change, Money balance, String reason
});


$MoneyCopyWith<$Res> get change;$MoneyCopyWith<$Res> get balance;

}
/// @nodoc
class _$WalletEntryCopyWithImpl<$Res>
    implements $WalletEntryCopyWith<$Res> {
  _$WalletEntryCopyWithImpl(this._self, this._then);

  final WalletEntry _self;
  final $Res Function(WalletEntry) _then;

/// Create a copy of WalletEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? at = null,Object? change = null,Object? balance = null,Object? reason = null,}) {
  return _then(WalletEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,change: null == change ? _self.change : change // ignore: cast_nullable_to_non_nullable
as Money,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as Money,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of WalletEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get change {
  
  return $MoneyCopyWith<$Res>(_self.change, (value) {
    return _then(_self.copyWith(change: value));
  });
}/// Create a copy of WalletEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get balance {
  
  return $MoneyCopyWith<$Res>(_self.balance, (value) {
    return _then(_self.copyWith(balance: value));
  });
}
}


/// Adds pattern-matching-related methods to [WalletEntry].
extension WalletEntryPatterns on WalletEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WalletEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WalletEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WalletEntry value)  $default,){
final _that = this;
switch (_that) {
case _WalletEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WalletEntry value)?  $default,){
final _that = this;
switch (_that) {
case _WalletEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  DateTime at,  Money change,  Money balance,  String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WalletEntry() when $default != null:
return $default(_that.id,_that.at,_that.change,_that.balance,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  DateTime at,  Money change,  Money balance,  String reason)  $default,) {final _that = this;
switch (_that) {
case _WalletEntry():
return $default(_that.id,_that.at,_that.change,_that.balance,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  DateTime at,  Money change,  Money balance,  String reason)?  $default,) {final _that = this;
switch (_that) {
case _WalletEntry() when $default != null:
return $default(_that.id,_that.at,_that.change,_that.balance,_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class _WalletEntry implements WalletEntry {
  const _WalletEntry({required this.id, required this.at, required this.change, required this.balance, required this.reason});
  

@override final  int id;
@override final  DateTime at;
@override final  Money change;
@override final  Money balance;
/// Why, such as `daily` or `level:4`.
@override final  String reason;

/// Create a copy of WalletEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WalletEntryCopyWith<_WalletEntry> get copyWith => __$WalletEntryCopyWithImpl<_WalletEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WalletEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.at, at) || other.at == at)&&(identical(other.change, change) || other.change == change)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,at,change,balance,reason);
}

@override
String toString() {
    return 'WalletEntry(id: $id, at: $at, change: $change, balance: $balance, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$WalletEntryCopyWith<$Res> implements $WalletEntryCopyWith<$Res> {
  factory _$WalletEntryCopyWith(_WalletEntry value, $Res Function(_WalletEntry) _then) = __$WalletEntryCopyWithImpl;
@override @useResult
$Res call({
 int id, DateTime at, Money change, Money balance, String reason
});


@override $MoneyCopyWith<$Res> get change;@override $MoneyCopyWith<$Res> get balance;

}
/// @nodoc
class __$WalletEntryCopyWithImpl<$Res>
    implements _$WalletEntryCopyWith<$Res> {
  __$WalletEntryCopyWithImpl(this._self, this._then);

  final _WalletEntry _self;
  final $Res Function(_WalletEntry) _then;

/// Create a copy of WalletEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? at = null,Object? change = null,Object? balance = null,Object? reason = null,}) {
  return _then(_WalletEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,change: null == change ? _self.change : change // ignore: cast_nullable_to_non_nullable
as Money,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as Money,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of WalletEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get change {
  
  return $MoneyCopyWith<$Res>(_self.change, (value) {
    return _then(_self.copyWith(change: value));
  });
}/// Create a copy of WalletEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get balance {
  
  return $MoneyCopyWith<$Res>(_self.balance, (value) {
    return _then(_self.copyWith(balance: value));
  });
}
}

// dart format on
