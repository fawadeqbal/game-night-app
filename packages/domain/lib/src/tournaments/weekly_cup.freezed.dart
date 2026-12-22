// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weekly_cup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WeeklyCup {

 String get id; String get name; GameKind get game; String get hostId; String get hostName;/// Its next start, and so the day and the time of every week.
 DateTime get nextAt;/// False while it is paused.
 bool get isOn;/// Whether this player is invited every week.
 bool get isInvited;/// The latest first.
 List<PastChampion> get champions;/// The club that is invited every week.
 String? get clubName;/// The one that takes players or is being played.
 String? get tournamentId; String? get code;
/// Create a copy of WeeklyCup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeeklyCupCopyWith<WeeklyCup> get copyWith => _$WeeklyCupCopyWithImpl<WeeklyCup>(this as WeeklyCup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WeeklyCup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeeklyCup&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.game, _this.game) || other.game == _this.game)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.hostName, _this.hostName) || other.hostName == _this.hostName)&&(identical(other.nextAt, _this.nextAt) || other.nextAt == _this.nextAt)&&(identical(other.isOn, _this.isOn) || other.isOn == _this.isOn)&&(identical(other.isInvited, _this.isInvited) || other.isInvited == _this.isInvited)&&const DeepCollectionEquality().equals(other.champions, _this.champions)&&(identical(other.clubName, _this.clubName) || other.clubName == _this.clubName)&&(identical(other.tournamentId, _this.tournamentId) || other.tournamentId == _this.tournamentId)&&(identical(other.code, _this.code) || other.code == _this.code));
}


@override
int get hashCode {
  final _this = this as WeeklyCup;
  return Object.hash(runtimeType,_this.id,_this.name,_this.game,_this.hostId,_this.hostName,_this.nextAt,_this.isOn,_this.isInvited,const DeepCollectionEquality().hash(_this.champions),_this.clubName,_this.tournamentId,_this.code);
}

@override
String toString() {
  final _this = this as WeeklyCup;
  return 'WeeklyCup(id: ${_this.id}, name: ${_this.name}, game: ${_this.game}, hostId: ${_this.hostId}, hostName: ${_this.hostName}, nextAt: ${_this.nextAt}, isOn: ${_this.isOn}, isInvited: ${_this.isInvited}, champions: ${_this.champions}, clubName: ${_this.clubName}, tournamentId: ${_this.tournamentId}, code: ${_this.code})';
}


}

/// @nodoc
abstract mixin class $WeeklyCupCopyWith<$Res>  {
  factory $WeeklyCupCopyWith(WeeklyCup value, $Res Function(WeeklyCup) _then) = _$WeeklyCupCopyWithImpl;
@useResult
$Res call({
 String id, String name, GameKind game, String hostId, String hostName, DateTime nextAt, bool isOn, bool isInvited, List<PastChampion> champions, String? clubName, String? tournamentId, String? code
});




}
/// @nodoc
class _$WeeklyCupCopyWithImpl<$Res>
    implements $WeeklyCupCopyWith<$Res> {
  _$WeeklyCupCopyWithImpl(this._self, this._then);

  final WeeklyCup _self;
  final $Res Function(WeeklyCup) _then;

/// Create a copy of WeeklyCup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? game = null,Object? hostId = null,Object? hostName = null,Object? nextAt = null,Object? isOn = null,Object? isInvited = null,Object? champions = null,Object? clubName = freezed,Object? tournamentId = freezed,Object? code = freezed,}) {
  return _then(WeeklyCup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,hostName: null == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String,nextAt: null == nextAt ? _self.nextAt : nextAt // ignore: cast_nullable_to_non_nullable
as DateTime,isOn: null == isOn ? _self.isOn : isOn // ignore: cast_nullable_to_non_nullable
as bool,isInvited: null == isInvited ? _self.isInvited : isInvited // ignore: cast_nullable_to_non_nullable
as bool,champions: null == champions ? _self.champions : champions // ignore: cast_nullable_to_non_nullable
as List<PastChampion>,clubName: freezed == clubName ? _self.clubName : clubName // ignore: cast_nullable_to_non_nullable
as String?,tournamentId: freezed == tournamentId ? _self.tournamentId : tournamentId // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WeeklyCup].
extension WeeklyCupPatterns on WeeklyCup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeeklyCup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeeklyCup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeeklyCup value)  $default,){
final _that = this;
switch (_that) {
case _WeeklyCup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeeklyCup value)?  $default,){
final _that = this;
switch (_that) {
case _WeeklyCup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  GameKind game,  String hostId,  String hostName,  DateTime nextAt,  bool isOn,  bool isInvited,  List<PastChampion> champions,  String? clubName,  String? tournamentId,  String? code)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeeklyCup() when $default != null:
return $default(_that.id,_that.name,_that.game,_that.hostId,_that.hostName,_that.nextAt,_that.isOn,_that.isInvited,_that.champions,_that.clubName,_that.tournamentId,_that.code);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  GameKind game,  String hostId,  String hostName,  DateTime nextAt,  bool isOn,  bool isInvited,  List<PastChampion> champions,  String? clubName,  String? tournamentId,  String? code)  $default,) {final _that = this;
switch (_that) {
case _WeeklyCup():
return $default(_that.id,_that.name,_that.game,_that.hostId,_that.hostName,_that.nextAt,_that.isOn,_that.isInvited,_that.champions,_that.clubName,_that.tournamentId,_that.code);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  GameKind game,  String hostId,  String hostName,  DateTime nextAt,  bool isOn,  bool isInvited,  List<PastChampion> champions,  String? clubName,  String? tournamentId,  String? code)?  $default,) {final _that = this;
switch (_that) {
case _WeeklyCup() when $default != null:
return $default(_that.id,_that.name,_that.game,_that.hostId,_that.hostName,_that.nextAt,_that.isOn,_that.isInvited,_that.champions,_that.clubName,_that.tournamentId,_that.code);case _:
  return null;

}
}

}

/// @nodoc


class _WeeklyCup implements WeeklyCup {
  const _WeeklyCup({required this.id, required this.name, required this.game, required this.hostId, required this.hostName, required this.nextAt, required this.isOn, required this.isInvited, required  List<PastChampion> champions, this.clubName, this.tournamentId, this.code}): _champions = champions;
  

@override final  String id;
@override final  String name;
@override final  GameKind game;
@override final  String hostId;
@override final  String hostName;
/// Its next start, and so the day and the time of every week.
@override final  DateTime nextAt;
/// False while it is paused.
@override final  bool isOn;
/// Whether this player is invited every week.
@override final  bool isInvited;
/// The latest first.
 final  List<PastChampion> _champions;
/// The latest first.
@override List<PastChampion> get champions {
  if (_champions is EqualUnmodifiableListView) return _champions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_champions);
}

/// The club that is invited every week.
@override final  String? clubName;
/// The one that takes players or is being played.
@override final  String? tournamentId;
@override final  String? code;

/// Create a copy of WeeklyCup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeeklyCupCopyWith<_WeeklyCup> get copyWith => __$WeeklyCupCopyWithImpl<_WeeklyCup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeeklyCup&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.game, game) || other.game == game)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.hostName, hostName) || other.hostName == hostName)&&(identical(other.nextAt, nextAt) || other.nextAt == nextAt)&&(identical(other.isOn, isOn) || other.isOn == isOn)&&(identical(other.isInvited, isInvited) || other.isInvited == isInvited)&&const DeepCollectionEquality().equals(other.champions, _champions)&&(identical(other.clubName, clubName) || other.clubName == clubName)&&(identical(other.tournamentId, tournamentId) || other.tournamentId == tournamentId)&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,game,hostId,hostName,nextAt,isOn,isInvited,const DeepCollectionEquality().hash(_champions),clubName,tournamentId,code);
}

@override
String toString() {
    return 'WeeklyCup(id: $id, name: $name, game: $game, hostId: $hostId, hostName: $hostName, nextAt: $nextAt, isOn: $isOn, isInvited: $isInvited, champions: $champions, clubName: $clubName, tournamentId: $tournamentId, code: $code)';
}


}

/// @nodoc
abstract mixin class _$WeeklyCupCopyWith<$Res> implements $WeeklyCupCopyWith<$Res> {
  factory _$WeeklyCupCopyWith(_WeeklyCup value, $Res Function(_WeeklyCup) _then) = __$WeeklyCupCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, GameKind game, String hostId, String hostName, DateTime nextAt, bool isOn, bool isInvited, List<PastChampion> champions, String? clubName, String? tournamentId, String? code
});




}
/// @nodoc
class __$WeeklyCupCopyWithImpl<$Res>
    implements _$WeeklyCupCopyWith<$Res> {
  __$WeeklyCupCopyWithImpl(this._self, this._then);

  final _WeeklyCup _self;
  final $Res Function(_WeeklyCup) _then;

/// Create a copy of WeeklyCup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? game = null,Object? hostId = null,Object? hostName = null,Object? nextAt = null,Object? isOn = null,Object? isInvited = null,Object? champions = null,Object? clubName = freezed,Object? tournamentId = freezed,Object? code = freezed,}) {
  return _then(_WeeklyCup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,hostName: null == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String,nextAt: null == nextAt ? _self.nextAt : nextAt // ignore: cast_nullable_to_non_nullable
as DateTime,isOn: null == isOn ? _self.isOn : isOn // ignore: cast_nullable_to_non_nullable
as bool,isInvited: null == isInvited ? _self.isInvited : isInvited // ignore: cast_nullable_to_non_nullable
as bool,champions: null == champions ? _self._champions : champions // ignore: cast_nullable_to_non_nullable
as List<PastChampion>,clubName: freezed == clubName ? _self.clubName : clubName // ignore: cast_nullable_to_non_nullable
as String?,tournamentId: freezed == tournamentId ? _self.tournamentId : tournamentId // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$PastChampion {

 String get tournamentId; String get name; DateTime get at;/// Null when they are gone.
 String? get userId;
/// Create a copy of PastChampion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PastChampionCopyWith<PastChampion> get copyWith => _$PastChampionCopyWithImpl<PastChampion>(this as PastChampion, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PastChampion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PastChampion&&(identical(other.tournamentId, _this.tournamentId) || other.tournamentId == _this.tournamentId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.userId, _this.userId) || other.userId == _this.userId));
}


@override
int get hashCode {
  final _this = this as PastChampion;
  return Object.hash(runtimeType,_this.tournamentId,_this.name,_this.at,_this.userId);
}

@override
String toString() {
  final _this = this as PastChampion;
  return 'PastChampion(tournamentId: ${_this.tournamentId}, name: ${_this.name}, at: ${_this.at}, userId: ${_this.userId})';
}


}

/// @nodoc
abstract mixin class $PastChampionCopyWith<$Res>  {
  factory $PastChampionCopyWith(PastChampion value, $Res Function(PastChampion) _then) = _$PastChampionCopyWithImpl;
@useResult
$Res call({
 String tournamentId, String name, DateTime at, String? userId
});




}
/// @nodoc
class _$PastChampionCopyWithImpl<$Res>
    implements $PastChampionCopyWith<$Res> {
  _$PastChampionCopyWithImpl(this._self, this._then);

  final PastChampion _self;
  final $Res Function(PastChampion) _then;

/// Create a copy of PastChampion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tournamentId = null,Object? name = null,Object? at = null,Object? userId = freezed,}) {
  return _then(PastChampion(
tournamentId: null == tournamentId ? _self.tournamentId : tournamentId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PastChampion].
extension PastChampionPatterns on PastChampion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PastChampion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PastChampion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PastChampion value)  $default,){
final _that = this;
switch (_that) {
case _PastChampion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PastChampion value)?  $default,){
final _that = this;
switch (_that) {
case _PastChampion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tournamentId,  String name,  DateTime at,  String? userId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PastChampion() when $default != null:
return $default(_that.tournamentId,_that.name,_that.at,_that.userId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tournamentId,  String name,  DateTime at,  String? userId)  $default,) {final _that = this;
switch (_that) {
case _PastChampion():
return $default(_that.tournamentId,_that.name,_that.at,_that.userId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tournamentId,  String name,  DateTime at,  String? userId)?  $default,) {final _that = this;
switch (_that) {
case _PastChampion() when $default != null:
return $default(_that.tournamentId,_that.name,_that.at,_that.userId);case _:
  return null;

}
}

}

/// @nodoc


class _PastChampion implements PastChampion {
  const _PastChampion({required this.tournamentId, required this.name, required this.at, this.userId});
  

@override final  String tournamentId;
@override final  String name;
@override final  DateTime at;
/// Null when they are gone.
@override final  String? userId;

/// Create a copy of PastChampion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PastChampionCopyWith<_PastChampion> get copyWith => __$PastChampionCopyWithImpl<_PastChampion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PastChampion&&(identical(other.tournamentId, tournamentId) || other.tournamentId == tournamentId)&&(identical(other.name, name) || other.name == name)&&(identical(other.at, at) || other.at == at)&&(identical(other.userId, userId) || other.userId == userId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tournamentId,name,at,userId);
}

@override
String toString() {
    return 'PastChampion(tournamentId: $tournamentId, name: $name, at: $at, userId: $userId)';
}


}

/// @nodoc
abstract mixin class _$PastChampionCopyWith<$Res> implements $PastChampionCopyWith<$Res> {
  factory _$PastChampionCopyWith(_PastChampion value, $Res Function(_PastChampion) _then) = __$PastChampionCopyWithImpl;
@override @useResult
$Res call({
 String tournamentId, String name, DateTime at, String? userId
});




}
/// @nodoc
class __$PastChampionCopyWithImpl<$Res>
    implements _$PastChampionCopyWith<$Res> {
  __$PastChampionCopyWithImpl(this._self, this._then);

  final _PastChampion _self;
  final $Res Function(_PastChampion) _then;

/// Create a copy of PastChampion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tournamentId = null,Object? name = null,Object? at = null,Object? userId = freezed,}) {
  return _then(_PastChampion(
tournamentId: null == tournamentId ? _self.tournamentId : tournamentId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
