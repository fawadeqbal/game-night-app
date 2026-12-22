// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'room_bots.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RoomBots {

/// Every bot's user id.
 Set<String> get ids;/// The games they play. Empty when they are switched off.
 Set<GameKind> get games; int get mostPerRoom;
/// Create a copy of RoomBots
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomBotsCopyWith<RoomBots> get copyWith => _$RoomBotsCopyWithImpl<RoomBots>(this as RoomBots, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoomBots;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomBots&&const DeepCollectionEquality().equals(other.ids, _this.ids)&&const DeepCollectionEquality().equals(other.games, _this.games)&&(identical(other.mostPerRoom, _this.mostPerRoom) || other.mostPerRoom == _this.mostPerRoom));
}


@override
int get hashCode {
  final _this = this as RoomBots;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.ids),const DeepCollectionEquality().hash(_this.games),_this.mostPerRoom);
}

@override
String toString() {
  final _this = this as RoomBots;
  return 'RoomBots(ids: ${_this.ids}, games: ${_this.games}, mostPerRoom: ${_this.mostPerRoom})';
}


}

/// @nodoc
abstract mixin class $RoomBotsCopyWith<$Res>  {
  factory $RoomBotsCopyWith(RoomBots value, $Res Function(RoomBots) _then) = _$RoomBotsCopyWithImpl;
@useResult
$Res call({
 Set<String> ids, Set<GameKind> games, int mostPerRoom
});




}
/// @nodoc
class _$RoomBotsCopyWithImpl<$Res>
    implements $RoomBotsCopyWith<$Res> {
  _$RoomBotsCopyWithImpl(this._self, this._then);

  final RoomBots _self;
  final $Res Function(RoomBots) _then;

/// Create a copy of RoomBots
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ids = null,Object? games = null,Object? mostPerRoom = null,}) {
  return _then(RoomBots(
ids: null == ids ? _self.ids : ids // ignore: cast_nullable_to_non_nullable
as Set<String>,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as Set<GameKind>,mostPerRoom: null == mostPerRoom ? _self.mostPerRoom : mostPerRoom // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RoomBots].
extension RoomBotsPatterns on RoomBots {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomBots value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomBots() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomBots value)  $default,){
final _that = this;
switch (_that) {
case _RoomBots():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomBots value)?  $default,){
final _that = this;
switch (_that) {
case _RoomBots() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Set<String> ids,  Set<GameKind> games,  int mostPerRoom)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomBots() when $default != null:
return $default(_that.ids,_that.games,_that.mostPerRoom);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Set<String> ids,  Set<GameKind> games,  int mostPerRoom)  $default,) {final _that = this;
switch (_that) {
case _RoomBots():
return $default(_that.ids,_that.games,_that.mostPerRoom);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Set<String> ids,  Set<GameKind> games,  int mostPerRoom)?  $default,) {final _that = this;
switch (_that) {
case _RoomBots() when $default != null:
return $default(_that.ids,_that.games,_that.mostPerRoom);case _:
  return null;

}
}

}

/// @nodoc


class _RoomBots extends RoomBots {
  const _RoomBots({ Set<String> ids = const <String>{},  Set<GameKind> games = const <GameKind>{}, this.mostPerRoom = 0}): _ids = ids,_games = games,super._();
  

/// Every bot's user id.
 final  Set<String> _ids;
/// Every bot's user id.
@override@JsonKey() Set<String> get ids {
  if (_ids is EqualUnmodifiableSetView) return _ids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_ids);
}

/// The games they play. Empty when they are switched off.
 final  Set<GameKind> _games;
/// The games they play. Empty when they are switched off.
@override@JsonKey() Set<GameKind> get games {
  if (_games is EqualUnmodifiableSetView) return _games;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_games);
}

@override@JsonKey() final  int mostPerRoom;

/// Create a copy of RoomBots
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomBotsCopyWith<_RoomBots> get copyWith => __$RoomBotsCopyWithImpl<_RoomBots>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomBots&&const DeepCollectionEquality().equals(other.ids, _ids)&&const DeepCollectionEquality().equals(other.games, _games)&&(identical(other.mostPerRoom, mostPerRoom) || other.mostPerRoom == mostPerRoom));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_ids),const DeepCollectionEquality().hash(_games),mostPerRoom);
}

@override
String toString() {
    return 'RoomBots(ids: $ids, games: $games, mostPerRoom: $mostPerRoom)';
}


}

/// @nodoc
abstract mixin class _$RoomBotsCopyWith<$Res> implements $RoomBotsCopyWith<$Res> {
  factory _$RoomBotsCopyWith(_RoomBots value, $Res Function(_RoomBots) _then) = __$RoomBotsCopyWithImpl;
@override @useResult
$Res call({
 Set<String> ids, Set<GameKind> games, int mostPerRoom
});




}
/// @nodoc
class __$RoomBotsCopyWithImpl<$Res>
    implements _$RoomBotsCopyWith<$Res> {
  __$RoomBotsCopyWithImpl(this._self, this._then);

  final _RoomBots _self;
  final $Res Function(_RoomBots) _then;

/// Create a copy of RoomBots
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ids = null,Object? games = null,Object? mostPerRoom = null,}) {
  return _then(_RoomBots(
ids: null == ids ? _self._ids : ids // ignore: cast_nullable_to_non_nullable
as Set<String>,games: null == games ? _self._games : games // ignore: cast_nullable_to_non_nullable
as Set<GameKind>,mostPerRoom: null == mostPerRoom ? _self.mostPerRoom : mostPerRoom // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
