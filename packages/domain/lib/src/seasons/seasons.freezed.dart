// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'seasons.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RankedSeason {

/// Such as `2026-12`.
 String get season; int get daysLeft; int get points; int get bestPoints; PlayRecord get record; RankTier get tier;/// Everyone who played ranked this season.
 int get players; List<SeasonMedal> get medals;/// Null before the first ranked game.
 int? get place;
/// Create a copy of RankedSeason
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RankedSeasonCopyWith<RankedSeason> get copyWith => _$RankedSeasonCopyWithImpl<RankedSeason>(this as RankedSeason, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RankedSeason;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RankedSeason&&(identical(other.season, _this.season) || other.season == _this.season)&&(identical(other.daysLeft, _this.daysLeft) || other.daysLeft == _this.daysLeft)&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.bestPoints, _this.bestPoints) || other.bestPoints == _this.bestPoints)&&(identical(other.record, _this.record) || other.record == _this.record)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.players, _this.players) || other.players == _this.players)&&const DeepCollectionEquality().equals(other.medals, _this.medals)&&(identical(other.place, _this.place) || other.place == _this.place));
}


@override
int get hashCode {
  final _this = this as RankedSeason;
  return Object.hash(runtimeType,_this.season,_this.daysLeft,_this.points,_this.bestPoints,_this.record,_this.tier,_this.players,const DeepCollectionEquality().hash(_this.medals),_this.place);
}

@override
String toString() {
  final _this = this as RankedSeason;
  return 'RankedSeason(season: ${_this.season}, daysLeft: ${_this.daysLeft}, points: ${_this.points}, bestPoints: ${_this.bestPoints}, record: ${_this.record}, tier: ${_this.tier}, players: ${_this.players}, medals: ${_this.medals}, place: ${_this.place})';
}


}

/// @nodoc
abstract mixin class $RankedSeasonCopyWith<$Res>  {
  factory $RankedSeasonCopyWith(RankedSeason value, $Res Function(RankedSeason) _then) = _$RankedSeasonCopyWithImpl;
@useResult
$Res call({
 String season, int daysLeft, int points, int bestPoints, PlayRecord record, RankTier tier, int players, List<SeasonMedal> medals, int? place
});


$PlayRecordCopyWith<$Res> get record;

}
/// @nodoc
class _$RankedSeasonCopyWithImpl<$Res>
    implements $RankedSeasonCopyWith<$Res> {
  _$RankedSeasonCopyWithImpl(this._self, this._then);

  final RankedSeason _self;
  final $Res Function(RankedSeason) _then;

/// Create a copy of RankedSeason
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? season = null,Object? daysLeft = null,Object? points = null,Object? bestPoints = null,Object? record = null,Object? tier = null,Object? players = null,Object? medals = null,Object? place = freezed,}) {
  return _then(RankedSeason(
season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,daysLeft: null == daysLeft ? _self.daysLeft : daysLeft // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,bestPoints: null == bestPoints ? _self.bestPoints : bestPoints // ignore: cast_nullable_to_non_nullable
as int,record: null == record ? _self.record : record // ignore: cast_nullable_to_non_nullable
as PlayRecord,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as RankTier,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,medals: null == medals ? _self.medals : medals // ignore: cast_nullable_to_non_nullable
as List<SeasonMedal>,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of RankedSeason
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlayRecordCopyWith<$Res> get record {
  
  return $PlayRecordCopyWith<$Res>(_self.record, (value) {
    return _then(_self.copyWith(record: value));
  });
}
}


/// Adds pattern-matching-related methods to [RankedSeason].
extension RankedSeasonPatterns on RankedSeason {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RankedSeason value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RankedSeason() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RankedSeason value)  $default,){
final _that = this;
switch (_that) {
case _RankedSeason():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RankedSeason value)?  $default,){
final _that = this;
switch (_that) {
case _RankedSeason() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String season,  int daysLeft,  int points,  int bestPoints,  PlayRecord record,  RankTier tier,  int players,  List<SeasonMedal> medals,  int? place)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RankedSeason() when $default != null:
return $default(_that.season,_that.daysLeft,_that.points,_that.bestPoints,_that.record,_that.tier,_that.players,_that.medals,_that.place);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String season,  int daysLeft,  int points,  int bestPoints,  PlayRecord record,  RankTier tier,  int players,  List<SeasonMedal> medals,  int? place)  $default,) {final _that = this;
switch (_that) {
case _RankedSeason():
return $default(_that.season,_that.daysLeft,_that.points,_that.bestPoints,_that.record,_that.tier,_that.players,_that.medals,_that.place);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String season,  int daysLeft,  int points,  int bestPoints,  PlayRecord record,  RankTier tier,  int players,  List<SeasonMedal> medals,  int? place)?  $default,) {final _that = this;
switch (_that) {
case _RankedSeason() when $default != null:
return $default(_that.season,_that.daysLeft,_that.points,_that.bestPoints,_that.record,_that.tier,_that.players,_that.medals,_that.place);case _:
  return null;

}
}

}

/// @nodoc


class _RankedSeason implements RankedSeason {
  const _RankedSeason({required this.season, required this.daysLeft, required this.points, required this.bestPoints, required this.record, required this.tier, required this.players, required  List<SeasonMedal> medals, this.place}): _medals = medals;
  

/// Such as `2026-12`.
@override final  String season;
@override final  int daysLeft;
@override final  int points;
@override final  int bestPoints;
@override final  PlayRecord record;
@override final  RankTier tier;
/// Everyone who played ranked this season.
@override final  int players;
 final  List<SeasonMedal> _medals;
@override List<SeasonMedal> get medals {
  if (_medals is EqualUnmodifiableListView) return _medals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_medals);
}

/// Null before the first ranked game.
@override final  int? place;

/// Create a copy of RankedSeason
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RankedSeasonCopyWith<_RankedSeason> get copyWith => __$RankedSeasonCopyWithImpl<_RankedSeason>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RankedSeason&&(identical(other.season, season) || other.season == season)&&(identical(other.daysLeft, daysLeft) || other.daysLeft == daysLeft)&&(identical(other.points, points) || other.points == points)&&(identical(other.bestPoints, bestPoints) || other.bestPoints == bestPoints)&&(identical(other.record, record) || other.record == record)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.players, players) || other.players == players)&&const DeepCollectionEquality().equals(other.medals, _medals)&&(identical(other.place, place) || other.place == place));
}


@override
int get hashCode {
    return Object.hash(runtimeType,season,daysLeft,points,bestPoints,record,tier,players,const DeepCollectionEquality().hash(_medals),place);
}

@override
String toString() {
    return 'RankedSeason(season: $season, daysLeft: $daysLeft, points: $points, bestPoints: $bestPoints, record: $record, tier: $tier, players: $players, medals: $medals, place: $place)';
}


}

/// @nodoc
abstract mixin class _$RankedSeasonCopyWith<$Res> implements $RankedSeasonCopyWith<$Res> {
  factory _$RankedSeasonCopyWith(_RankedSeason value, $Res Function(_RankedSeason) _then) = __$RankedSeasonCopyWithImpl;
@override @useResult
$Res call({
 String season, int daysLeft, int points, int bestPoints, PlayRecord record, RankTier tier, int players, List<SeasonMedal> medals, int? place
});


@override $PlayRecordCopyWith<$Res> get record;

}
/// @nodoc
class __$RankedSeasonCopyWithImpl<$Res>
    implements _$RankedSeasonCopyWith<$Res> {
  __$RankedSeasonCopyWithImpl(this._self, this._then);

  final _RankedSeason _self;
  final $Res Function(_RankedSeason) _then;

/// Create a copy of RankedSeason
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? season = null,Object? daysLeft = null,Object? points = null,Object? bestPoints = null,Object? record = null,Object? tier = null,Object? players = null,Object? medals = null,Object? place = freezed,}) {
  return _then(_RankedSeason(
season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,daysLeft: null == daysLeft ? _self.daysLeft : daysLeft // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,bestPoints: null == bestPoints ? _self.bestPoints : bestPoints // ignore: cast_nullable_to_non_nullable
as int,record: null == record ? _self.record : record // ignore: cast_nullable_to_non_nullable
as PlayRecord,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as RankTier,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,medals: null == medals ? _self._medals : medals // ignore: cast_nullable_to_non_nullable
as List<SeasonMedal>,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of RankedSeason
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
mixin _$SeasonRow {

 int get place; String get userId; String get name; int get points; PlayRecord get record;/// Null on a past podium, which only keeps the points.
 RankTier? get tier; bool get isMe; bool get isFriend;
/// Create a copy of SeasonRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeasonRowCopyWith<SeasonRow> get copyWith => _$SeasonRowCopyWithImpl<SeasonRow>(this as SeasonRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SeasonRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeasonRow&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.record, _this.record) || other.record == _this.record)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.isMe, _this.isMe) || other.isMe == _this.isMe)&&(identical(other.isFriend, _this.isFriend) || other.isFriend == _this.isFriend));
}


@override
int get hashCode {
  final _this = this as SeasonRow;
  return Object.hash(runtimeType,_this.place,_this.userId,_this.name,_this.points,_this.record,_this.tier,_this.isMe,_this.isFriend);
}

@override
String toString() {
  final _this = this as SeasonRow;
  return 'SeasonRow(place: ${_this.place}, userId: ${_this.userId}, name: ${_this.name}, points: ${_this.points}, record: ${_this.record}, tier: ${_this.tier}, isMe: ${_this.isMe}, isFriend: ${_this.isFriend})';
}


}

/// @nodoc
abstract mixin class $SeasonRowCopyWith<$Res>  {
  factory $SeasonRowCopyWith(SeasonRow value, $Res Function(SeasonRow) _then) = _$SeasonRowCopyWithImpl;
@useResult
$Res call({
 int place, String userId, String name, int points, PlayRecord record, RankTier? tier, bool isMe, bool isFriend
});


$PlayRecordCopyWith<$Res> get record;

}
/// @nodoc
class _$SeasonRowCopyWithImpl<$Res>
    implements $SeasonRowCopyWith<$Res> {
  _$SeasonRowCopyWithImpl(this._self, this._then);

  final SeasonRow _self;
  final $Res Function(SeasonRow) _then;

/// Create a copy of SeasonRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? place = null,Object? userId = null,Object? name = null,Object? points = null,Object? record = null,Object? tier = freezed,Object? isMe = null,Object? isFriend = null,}) {
  return _then(SeasonRow(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,record: null == record ? _self.record : record // ignore: cast_nullable_to_non_nullable
as PlayRecord,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as RankTier?,isMe: null == isMe ? _self.isMe : isMe // ignore: cast_nullable_to_non_nullable
as bool,isFriend: null == isFriend ? _self.isFriend : isFriend // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of SeasonRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlayRecordCopyWith<$Res> get record {
  
  return $PlayRecordCopyWith<$Res>(_self.record, (value) {
    return _then(_self.copyWith(record: value));
  });
}
}


/// Adds pattern-matching-related methods to [SeasonRow].
extension SeasonRowPatterns on SeasonRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SeasonRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SeasonRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SeasonRow value)  $default,){
final _that = this;
switch (_that) {
case _SeasonRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SeasonRow value)?  $default,){
final _that = this;
switch (_that) {
case _SeasonRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int place,  String userId,  String name,  int points,  PlayRecord record,  RankTier? tier,  bool isMe,  bool isFriend)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SeasonRow() when $default != null:
return $default(_that.place,_that.userId,_that.name,_that.points,_that.record,_that.tier,_that.isMe,_that.isFriend);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int place,  String userId,  String name,  int points,  PlayRecord record,  RankTier? tier,  bool isMe,  bool isFriend)  $default,) {final _that = this;
switch (_that) {
case _SeasonRow():
return $default(_that.place,_that.userId,_that.name,_that.points,_that.record,_that.tier,_that.isMe,_that.isFriend);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int place,  String userId,  String name,  int points,  PlayRecord record,  RankTier? tier,  bool isMe,  bool isFriend)?  $default,) {final _that = this;
switch (_that) {
case _SeasonRow() when $default != null:
return $default(_that.place,_that.userId,_that.name,_that.points,_that.record,_that.tier,_that.isMe,_that.isFriend);case _:
  return null;

}
}

}

/// @nodoc


class _SeasonRow implements SeasonRow {
  const _SeasonRow({required this.place, required this.userId, required this.name, required this.points, required this.record, this.tier, this.isMe = false, this.isFriend = false});
  

@override final  int place;
@override final  String userId;
@override final  String name;
@override final  int points;
@override final  PlayRecord record;
/// Null on a past podium, which only keeps the points.
@override final  RankTier? tier;
@override@JsonKey() final  bool isMe;
@override@JsonKey() final  bool isFriend;

/// Create a copy of SeasonRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeasonRowCopyWith<_SeasonRow> get copyWith => __$SeasonRowCopyWithImpl<_SeasonRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeasonRow&&(identical(other.place, place) || other.place == place)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.points, points) || other.points == points)&&(identical(other.record, record) || other.record == record)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.isMe, isMe) || other.isMe == isMe)&&(identical(other.isFriend, isFriend) || other.isFriend == isFriend));
}


@override
int get hashCode {
    return Object.hash(runtimeType,place,userId,name,points,record,tier,isMe,isFriend);
}

@override
String toString() {
    return 'SeasonRow(place: $place, userId: $userId, name: $name, points: $points, record: $record, tier: $tier, isMe: $isMe, isFriend: $isFriend)';
}


}

/// @nodoc
abstract mixin class _$SeasonRowCopyWith<$Res> implements $SeasonRowCopyWith<$Res> {
  factory _$SeasonRowCopyWith(_SeasonRow value, $Res Function(_SeasonRow) _then) = __$SeasonRowCopyWithImpl;
@override @useResult
$Res call({
 int place, String userId, String name, int points, PlayRecord record, RankTier? tier, bool isMe, bool isFriend
});


@override $PlayRecordCopyWith<$Res> get record;

}
/// @nodoc
class __$SeasonRowCopyWithImpl<$Res>
    implements _$SeasonRowCopyWith<$Res> {
  __$SeasonRowCopyWithImpl(this._self, this._then);

  final _SeasonRow _self;
  final $Res Function(_SeasonRow) _then;

/// Create a copy of SeasonRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? place = null,Object? userId = null,Object? name = null,Object? points = null,Object? record = null,Object? tier = freezed,Object? isMe = null,Object? isFriend = null,}) {
  return _then(_SeasonRow(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,record: null == record ? _self.record : record // ignore: cast_nullable_to_non_nullable
as PlayRecord,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as RankTier?,isMe: null == isMe ? _self.isMe : isMe // ignore: cast_nullable_to_non_nullable
as bool,isFriend: null == isFriend ? _self.isFriend : isFriend // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SeasonRow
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
mixin _$PastSeason {

 String get season; int get players;/// The first three.
 List<SeasonRow> get podium;/// How this player did, when they played.
 SeasonResult? get mine;
/// Create a copy of PastSeason
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PastSeasonCopyWith<PastSeason> get copyWith => _$PastSeasonCopyWithImpl<PastSeason>(this as PastSeason, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PastSeason;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PastSeason&&(identical(other.season, _this.season) || other.season == _this.season)&&(identical(other.players, _this.players) || other.players == _this.players)&&const DeepCollectionEquality().equals(other.podium, _this.podium)&&(identical(other.mine, _this.mine) || other.mine == _this.mine));
}


@override
int get hashCode {
  final _this = this as PastSeason;
  return Object.hash(runtimeType,_this.season,_this.players,const DeepCollectionEquality().hash(_this.podium),_this.mine);
}

@override
String toString() {
  final _this = this as PastSeason;
  return 'PastSeason(season: ${_this.season}, players: ${_this.players}, podium: ${_this.podium}, mine: ${_this.mine})';
}


}

/// @nodoc
abstract mixin class $PastSeasonCopyWith<$Res>  {
  factory $PastSeasonCopyWith(PastSeason value, $Res Function(PastSeason) _then) = _$PastSeasonCopyWithImpl;
@useResult
$Res call({
 String season, int players, List<SeasonRow> podium, SeasonResult? mine
});


$SeasonResultCopyWith<$Res>? get mine;

}
/// @nodoc
class _$PastSeasonCopyWithImpl<$Res>
    implements $PastSeasonCopyWith<$Res> {
  _$PastSeasonCopyWithImpl(this._self, this._then);

  final PastSeason _self;
  final $Res Function(PastSeason) _then;

/// Create a copy of PastSeason
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? season = null,Object? players = null,Object? podium = null,Object? mine = freezed,}) {
  return _then(PastSeason(
season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,podium: null == podium ? _self.podium : podium // ignore: cast_nullable_to_non_nullable
as List<SeasonRow>,mine: freezed == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as SeasonResult?,
  ));
}
/// Create a copy of PastSeason
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SeasonResultCopyWith<$Res>? get mine {
    if (_self.mine == null) {
    return null;
  }

  return $SeasonResultCopyWith<$Res>(_self.mine!, (value) {
    return _then(_self.copyWith(mine: value));
  });
}
}


/// Adds pattern-matching-related methods to [PastSeason].
extension PastSeasonPatterns on PastSeason {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PastSeason value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PastSeason() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PastSeason value)  $default,){
final _that = this;
switch (_that) {
case _PastSeason():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PastSeason value)?  $default,){
final _that = this;
switch (_that) {
case _PastSeason() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String season,  int players,  List<SeasonRow> podium,  SeasonResult? mine)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PastSeason() when $default != null:
return $default(_that.season,_that.players,_that.podium,_that.mine);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String season,  int players,  List<SeasonRow> podium,  SeasonResult? mine)  $default,) {final _that = this;
switch (_that) {
case _PastSeason():
return $default(_that.season,_that.players,_that.podium,_that.mine);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String season,  int players,  List<SeasonRow> podium,  SeasonResult? mine)?  $default,) {final _that = this;
switch (_that) {
case _PastSeason() when $default != null:
return $default(_that.season,_that.players,_that.podium,_that.mine);case _:
  return null;

}
}

}

/// @nodoc


class _PastSeason implements PastSeason {
  const _PastSeason({required this.season, required this.players, required  List<SeasonRow> podium, this.mine}): _podium = podium;
  

@override final  String season;
@override final  int players;
/// The first three.
 final  List<SeasonRow> _podium;
/// The first three.
@override List<SeasonRow> get podium {
  if (_podium is EqualUnmodifiableListView) return _podium;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_podium);
}

/// How this player did, when they played.
@override final  SeasonResult? mine;

/// Create a copy of PastSeason
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PastSeasonCopyWith<_PastSeason> get copyWith => __$PastSeasonCopyWithImpl<_PastSeason>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PastSeason&&(identical(other.season, season) || other.season == season)&&(identical(other.players, players) || other.players == players)&&const DeepCollectionEquality().equals(other.podium, _podium)&&(identical(other.mine, mine) || other.mine == mine));
}


@override
int get hashCode {
    return Object.hash(runtimeType,season,players,const DeepCollectionEquality().hash(_podium),mine);
}

@override
String toString() {
    return 'PastSeason(season: $season, players: $players, podium: $podium, mine: $mine)';
}


}

/// @nodoc
abstract mixin class _$PastSeasonCopyWith<$Res> implements $PastSeasonCopyWith<$Res> {
  factory _$PastSeasonCopyWith(_PastSeason value, $Res Function(_PastSeason) _then) = __$PastSeasonCopyWithImpl;
@override @useResult
$Res call({
 String season, int players, List<SeasonRow> podium, SeasonResult? mine
});


@override $SeasonResultCopyWith<$Res>? get mine;

}
/// @nodoc
class __$PastSeasonCopyWithImpl<$Res>
    implements _$PastSeasonCopyWith<$Res> {
  __$PastSeasonCopyWithImpl(this._self, this._then);

  final _PastSeason _self;
  final $Res Function(_PastSeason) _then;

/// Create a copy of PastSeason
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? season = null,Object? players = null,Object? podium = null,Object? mine = freezed,}) {
  return _then(_PastSeason(
season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as int,podium: null == podium ? _self._podium : podium // ignore: cast_nullable_to_non_nullable
as List<SeasonRow>,mine: freezed == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as SeasonResult?,
  ));
}

/// Create a copy of PastSeason
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SeasonResultCopyWith<$Res>? get mine {
    if (_self.mine == null) {
    return null;
  }

  return $SeasonResultCopyWith<$Res>(_self.mine!, (value) {
    return _then(_self.copyWith(mine: value));
  });
}
}

/// @nodoc
mixin _$SeasonResult {

 String get season; int get points; RankTier get tier; int get games; Money get reward; int? get place;
/// Create a copy of SeasonResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeasonResultCopyWith<SeasonResult> get copyWith => _$SeasonResultCopyWithImpl<SeasonResult>(this as SeasonResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SeasonResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeasonResult&&(identical(other.season, _this.season) || other.season == _this.season)&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.games, _this.games) || other.games == _this.games)&&(identical(other.reward, _this.reward) || other.reward == _this.reward)&&(identical(other.place, _this.place) || other.place == _this.place));
}


@override
int get hashCode {
  final _this = this as SeasonResult;
  return Object.hash(runtimeType,_this.season,_this.points,_this.tier,_this.games,_this.reward,_this.place);
}

@override
String toString() {
  final _this = this as SeasonResult;
  return 'SeasonResult(season: ${_this.season}, points: ${_this.points}, tier: ${_this.tier}, games: ${_this.games}, reward: ${_this.reward}, place: ${_this.place})';
}


}

/// @nodoc
abstract mixin class $SeasonResultCopyWith<$Res>  {
  factory $SeasonResultCopyWith(SeasonResult value, $Res Function(SeasonResult) _then) = _$SeasonResultCopyWithImpl;
@useResult
$Res call({
 String season, int points, RankTier tier, int games, Money reward, int? place
});


$MoneyCopyWith<$Res> get reward;

}
/// @nodoc
class _$SeasonResultCopyWithImpl<$Res>
    implements $SeasonResultCopyWith<$Res> {
  _$SeasonResultCopyWithImpl(this._self, this._then);

  final SeasonResult _self;
  final $Res Function(SeasonResult) _then;

/// Create a copy of SeasonResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? season = null,Object? points = null,Object? tier = null,Object? games = null,Object? reward = null,Object? place = freezed,}) {
  return _then(SeasonResult(
season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as RankTier,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as Money,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of SeasonResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get reward {
  
  return $MoneyCopyWith<$Res>(_self.reward, (value) {
    return _then(_self.copyWith(reward: value));
  });
}
}


/// Adds pattern-matching-related methods to [SeasonResult].
extension SeasonResultPatterns on SeasonResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SeasonResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SeasonResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SeasonResult value)  $default,){
final _that = this;
switch (_that) {
case _SeasonResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SeasonResult value)?  $default,){
final _that = this;
switch (_that) {
case _SeasonResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String season,  int points,  RankTier tier,  int games,  Money reward,  int? place)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SeasonResult() when $default != null:
return $default(_that.season,_that.points,_that.tier,_that.games,_that.reward,_that.place);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String season,  int points,  RankTier tier,  int games,  Money reward,  int? place)  $default,) {final _that = this;
switch (_that) {
case _SeasonResult():
return $default(_that.season,_that.points,_that.tier,_that.games,_that.reward,_that.place);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String season,  int points,  RankTier tier,  int games,  Money reward,  int? place)?  $default,) {final _that = this;
switch (_that) {
case _SeasonResult() when $default != null:
return $default(_that.season,_that.points,_that.tier,_that.games,_that.reward,_that.place);case _:
  return null;

}
}

}

/// @nodoc


class _SeasonResult implements SeasonResult {
  const _SeasonResult({required this.season, required this.points, required this.tier, required this.games, this.reward = const Money(), this.place});
  

@override final  String season;
@override final  int points;
@override final  RankTier tier;
@override final  int games;
@override@JsonKey() final  Money reward;
@override final  int? place;

/// Create a copy of SeasonResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeasonResultCopyWith<_SeasonResult> get copyWith => __$SeasonResultCopyWithImpl<_SeasonResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeasonResult&&(identical(other.season, season) || other.season == season)&&(identical(other.points, points) || other.points == points)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.games, games) || other.games == games)&&(identical(other.reward, reward) || other.reward == reward)&&(identical(other.place, place) || other.place == place));
}


@override
int get hashCode {
    return Object.hash(runtimeType,season,points,tier,games,reward,place);
}

@override
String toString() {
    return 'SeasonResult(season: $season, points: $points, tier: $tier, games: $games, reward: $reward, place: $place)';
}


}

/// @nodoc
abstract mixin class _$SeasonResultCopyWith<$Res> implements $SeasonResultCopyWith<$Res> {
  factory _$SeasonResultCopyWith(_SeasonResult value, $Res Function(_SeasonResult) _then) = __$SeasonResultCopyWithImpl;
@override @useResult
$Res call({
 String season, int points, RankTier tier, int games, Money reward, int? place
});


@override $MoneyCopyWith<$Res> get reward;

}
/// @nodoc
class __$SeasonResultCopyWithImpl<$Res>
    implements _$SeasonResultCopyWith<$Res> {
  __$SeasonResultCopyWithImpl(this._self, this._then);

  final _SeasonResult _self;
  final $Res Function(_SeasonResult) _then;

/// Create a copy of SeasonResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? season = null,Object? points = null,Object? tier = null,Object? games = null,Object? reward = null,Object? place = freezed,}) {
  return _then(_SeasonResult(
season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as RankTier,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as Money,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of SeasonResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get reward {
  
  return $MoneyCopyWith<$Res>(_self.reward, (value) {
    return _then(_self.copyWith(reward: value));
  });
}
}

/// @nodoc
mixin _$SeasonRules {

 Map<RankTier, Money> get rewards;/// Ranked games needed for a reward.
 int get minGames;/// Points taken into the next season: a percentage, up to a limit.
 int get carryPercent; int get carryMost;
/// Create a copy of SeasonRules
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeasonRulesCopyWith<SeasonRules> get copyWith => _$SeasonRulesCopyWithImpl<SeasonRules>(this as SeasonRules, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SeasonRules;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeasonRules&&const DeepCollectionEquality().equals(other.rewards, _this.rewards)&&(identical(other.minGames, _this.minGames) || other.minGames == _this.minGames)&&(identical(other.carryPercent, _this.carryPercent) || other.carryPercent == _this.carryPercent)&&(identical(other.carryMost, _this.carryMost) || other.carryMost == _this.carryMost));
}


@override
int get hashCode {
  final _this = this as SeasonRules;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.rewards),_this.minGames,_this.carryPercent,_this.carryMost);
}

@override
String toString() {
  final _this = this as SeasonRules;
  return 'SeasonRules(rewards: ${_this.rewards}, minGames: ${_this.minGames}, carryPercent: ${_this.carryPercent}, carryMost: ${_this.carryMost})';
}


}

/// @nodoc
abstract mixin class $SeasonRulesCopyWith<$Res>  {
  factory $SeasonRulesCopyWith(SeasonRules value, $Res Function(SeasonRules) _then) = _$SeasonRulesCopyWithImpl;
@useResult
$Res call({
 Map<RankTier, Money> rewards, int minGames, int carryPercent, int carryMost
});




}
/// @nodoc
class _$SeasonRulesCopyWithImpl<$Res>
    implements $SeasonRulesCopyWith<$Res> {
  _$SeasonRulesCopyWithImpl(this._self, this._then);

  final SeasonRules _self;
  final $Res Function(SeasonRules) _then;

/// Create a copy of SeasonRules
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rewards = null,Object? minGames = null,Object? carryPercent = null,Object? carryMost = null,}) {
  return _then(SeasonRules(
rewards: null == rewards ? _self.rewards : rewards // ignore: cast_nullable_to_non_nullable
as Map<RankTier, Money>,minGames: null == minGames ? _self.minGames : minGames // ignore: cast_nullable_to_non_nullable
as int,carryPercent: null == carryPercent ? _self.carryPercent : carryPercent // ignore: cast_nullable_to_non_nullable
as int,carryMost: null == carryMost ? _self.carryMost : carryMost // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SeasonRules].
extension SeasonRulesPatterns on SeasonRules {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SeasonRules value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SeasonRules() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SeasonRules value)  $default,){
final _that = this;
switch (_that) {
case _SeasonRules():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SeasonRules value)?  $default,){
final _that = this;
switch (_that) {
case _SeasonRules() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<RankTier, Money> rewards,  int minGames,  int carryPercent,  int carryMost)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SeasonRules() when $default != null:
return $default(_that.rewards,_that.minGames,_that.carryPercent,_that.carryMost);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<RankTier, Money> rewards,  int minGames,  int carryPercent,  int carryMost)  $default,) {final _that = this;
switch (_that) {
case _SeasonRules():
return $default(_that.rewards,_that.minGames,_that.carryPercent,_that.carryMost);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<RankTier, Money> rewards,  int minGames,  int carryPercent,  int carryMost)?  $default,) {final _that = this;
switch (_that) {
case _SeasonRules() when $default != null:
return $default(_that.rewards,_that.minGames,_that.carryPercent,_that.carryMost);case _:
  return null;

}
}

}

/// @nodoc


class _SeasonRules implements SeasonRules {
  const _SeasonRules({required  Map<RankTier, Money> rewards, required this.minGames, required this.carryPercent, required this.carryMost}): _rewards = rewards;
  

 final  Map<RankTier, Money> _rewards;
@override Map<RankTier, Money> get rewards {
  if (_rewards is EqualUnmodifiableMapView) return _rewards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_rewards);
}

/// Ranked games needed for a reward.
@override final  int minGames;
/// Points taken into the next season: a percentage, up to a limit.
@override final  int carryPercent;
@override final  int carryMost;

/// Create a copy of SeasonRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeasonRulesCopyWith<_SeasonRules> get copyWith => __$SeasonRulesCopyWithImpl<_SeasonRules>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeasonRules&&const DeepCollectionEquality().equals(other.rewards, _rewards)&&(identical(other.minGames, minGames) || other.minGames == minGames)&&(identical(other.carryPercent, carryPercent) || other.carryPercent == carryPercent)&&(identical(other.carryMost, carryMost) || other.carryMost == carryMost));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_rewards),minGames,carryPercent,carryMost);
}

@override
String toString() {
    return 'SeasonRules(rewards: $rewards, minGames: $minGames, carryPercent: $carryPercent, carryMost: $carryMost)';
}


}

/// @nodoc
abstract mixin class _$SeasonRulesCopyWith<$Res> implements $SeasonRulesCopyWith<$Res> {
  factory _$SeasonRulesCopyWith(_SeasonRules value, $Res Function(_SeasonRules) _then) = __$SeasonRulesCopyWithImpl;
@override @useResult
$Res call({
 Map<RankTier, Money> rewards, int minGames, int carryPercent, int carryMost
});




}
/// @nodoc
class __$SeasonRulesCopyWithImpl<$Res>
    implements _$SeasonRulesCopyWith<$Res> {
  __$SeasonRulesCopyWithImpl(this._self, this._then);

  final _SeasonRules _self;
  final $Res Function(_SeasonRules) _then;

/// Create a copy of SeasonRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rewards = null,Object? minGames = null,Object? carryPercent = null,Object? carryMost = null,}) {
  return _then(_SeasonRules(
rewards: null == rewards ? _self._rewards : rewards // ignore: cast_nullable_to_non_nullable
as Map<RankTier, Money>,minGames: null == minGames ? _self.minGames : minGames // ignore: cast_nullable_to_non_nullable
as int,carryPercent: null == carryPercent ? _self.carryPercent : carryPercent // ignore: cast_nullable_to_non_nullable
as int,carryMost: null == carryMost ? _self.carryMost : carryMost // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$LeaderboardRow {

 String get userId; String get name; PlayRecord get record; int get best; double get average; int get points; bool get isMe; DateTime? get lastPlayed;
/// Create a copy of LeaderboardRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LeaderboardRowCopyWith<LeaderboardRow> get copyWith => _$LeaderboardRowCopyWithImpl<LeaderboardRow>(this as LeaderboardRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LeaderboardRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LeaderboardRow&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.record, _this.record) || other.record == _this.record)&&(identical(other.best, _this.best) || other.best == _this.best)&&(identical(other.average, _this.average) || other.average == _this.average)&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.isMe, _this.isMe) || other.isMe == _this.isMe)&&(identical(other.lastPlayed, _this.lastPlayed) || other.lastPlayed == _this.lastPlayed));
}


@override
int get hashCode {
  final _this = this as LeaderboardRow;
  return Object.hash(runtimeType,_this.userId,_this.name,_this.record,_this.best,_this.average,_this.points,_this.isMe,_this.lastPlayed);
}

@override
String toString() {
  final _this = this as LeaderboardRow;
  return 'LeaderboardRow(userId: ${_this.userId}, name: ${_this.name}, record: ${_this.record}, best: ${_this.best}, average: ${_this.average}, points: ${_this.points}, isMe: ${_this.isMe}, lastPlayed: ${_this.lastPlayed})';
}


}

/// @nodoc
abstract mixin class $LeaderboardRowCopyWith<$Res>  {
  factory $LeaderboardRowCopyWith(LeaderboardRow value, $Res Function(LeaderboardRow) _then) = _$LeaderboardRowCopyWithImpl;
@useResult
$Res call({
 String userId, String name, PlayRecord record, int best, double average, int points, bool isMe, DateTime? lastPlayed
});


$PlayRecordCopyWith<$Res> get record;

}
/// @nodoc
class _$LeaderboardRowCopyWithImpl<$Res>
    implements $LeaderboardRowCopyWith<$Res> {
  _$LeaderboardRowCopyWithImpl(this._self, this._then);

  final LeaderboardRow _self;
  final $Res Function(LeaderboardRow) _then;

/// Create a copy of LeaderboardRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? name = null,Object? record = null,Object? best = null,Object? average = null,Object? points = null,Object? isMe = null,Object? lastPlayed = freezed,}) {
  return _then(LeaderboardRow(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,record: null == record ? _self.record : record // ignore: cast_nullable_to_non_nullable
as PlayRecord,best: null == best ? _self.best : best // ignore: cast_nullable_to_non_nullable
as int,average: null == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,isMe: null == isMe ? _self.isMe : isMe // ignore: cast_nullable_to_non_nullable
as bool,lastPlayed: freezed == lastPlayed ? _self.lastPlayed : lastPlayed // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of LeaderboardRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlayRecordCopyWith<$Res> get record {
  
  return $PlayRecordCopyWith<$Res>(_self.record, (value) {
    return _then(_self.copyWith(record: value));
  });
}
}


/// Adds pattern-matching-related methods to [LeaderboardRow].
extension LeaderboardRowPatterns on LeaderboardRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LeaderboardRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LeaderboardRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LeaderboardRow value)  $default,){
final _that = this;
switch (_that) {
case _LeaderboardRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LeaderboardRow value)?  $default,){
final _that = this;
switch (_that) {
case _LeaderboardRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String name,  PlayRecord record,  int best,  double average,  int points,  bool isMe,  DateTime? lastPlayed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LeaderboardRow() when $default != null:
return $default(_that.userId,_that.name,_that.record,_that.best,_that.average,_that.points,_that.isMe,_that.lastPlayed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String name,  PlayRecord record,  int best,  double average,  int points,  bool isMe,  DateTime? lastPlayed)  $default,) {final _that = this;
switch (_that) {
case _LeaderboardRow():
return $default(_that.userId,_that.name,_that.record,_that.best,_that.average,_that.points,_that.isMe,_that.lastPlayed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String name,  PlayRecord record,  int best,  double average,  int points,  bool isMe,  DateTime? lastPlayed)?  $default,) {final _that = this;
switch (_that) {
case _LeaderboardRow() when $default != null:
return $default(_that.userId,_that.name,_that.record,_that.best,_that.average,_that.points,_that.isMe,_that.lastPlayed);case _:
  return null;

}
}

}

/// @nodoc


class _LeaderboardRow implements LeaderboardRow {
  const _LeaderboardRow({required this.userId, required this.name, required this.record, required this.best, required this.average, required this.points, required this.isMe, this.lastPlayed});
  

@override final  String userId;
@override final  String name;
@override final  PlayRecord record;
@override final  int best;
@override final  double average;
@override final  int points;
@override final  bool isMe;
@override final  DateTime? lastPlayed;

/// Create a copy of LeaderboardRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LeaderboardRowCopyWith<_LeaderboardRow> get copyWith => __$LeaderboardRowCopyWithImpl<_LeaderboardRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LeaderboardRow&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.record, record) || other.record == record)&&(identical(other.best, best) || other.best == best)&&(identical(other.average, average) || other.average == average)&&(identical(other.points, points) || other.points == points)&&(identical(other.isMe, isMe) || other.isMe == isMe)&&(identical(other.lastPlayed, lastPlayed) || other.lastPlayed == lastPlayed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,name,record,best,average,points,isMe,lastPlayed);
}

@override
String toString() {
    return 'LeaderboardRow(userId: $userId, name: $name, record: $record, best: $best, average: $average, points: $points, isMe: $isMe, lastPlayed: $lastPlayed)';
}


}

/// @nodoc
abstract mixin class _$LeaderboardRowCopyWith<$Res> implements $LeaderboardRowCopyWith<$Res> {
  factory _$LeaderboardRowCopyWith(_LeaderboardRow value, $Res Function(_LeaderboardRow) _then) = __$LeaderboardRowCopyWithImpl;
@override @useResult
$Res call({
 String userId, String name, PlayRecord record, int best, double average, int points, bool isMe, DateTime? lastPlayed
});


@override $PlayRecordCopyWith<$Res> get record;

}
/// @nodoc
class __$LeaderboardRowCopyWithImpl<$Res>
    implements _$LeaderboardRowCopyWith<$Res> {
  __$LeaderboardRowCopyWithImpl(this._self, this._then);

  final _LeaderboardRow _self;
  final $Res Function(_LeaderboardRow) _then;

/// Create a copy of LeaderboardRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? name = null,Object? record = null,Object? best = null,Object? average = null,Object? points = null,Object? isMe = null,Object? lastPlayed = freezed,}) {
  return _then(_LeaderboardRow(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,record: null == record ? _self.record : record // ignore: cast_nullable_to_non_nullable
as PlayRecord,best: null == best ? _self.best : best // ignore: cast_nullable_to_non_nullable
as int,average: null == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,isMe: null == isMe ? _self.isMe : isMe // ignore: cast_nullable_to_non_nullable
as bool,lastPlayed: freezed == lastPlayed ? _self.lastPlayed : lastPlayed // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of LeaderboardRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlayRecordCopyWith<$Res> get record {
  
  return $PlayRecordCopyWith<$Res>(_self.record, (value) {
    return _then(_self.copyWith(record: value));
  });
}
}

// dart format on
