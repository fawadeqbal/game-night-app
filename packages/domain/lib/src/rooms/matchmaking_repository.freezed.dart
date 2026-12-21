// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'matchmaking_repository.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TableTraffic {

 int get stake; int get waiting; int get playing;
/// Create a copy of TableTraffic
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TableTrafficCopyWith<TableTraffic> get copyWith => _$TableTrafficCopyWithImpl<TableTraffic>(this as TableTraffic, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TableTraffic;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TableTraffic&&(identical(other.stake, _this.stake) || other.stake == _this.stake)&&(identical(other.waiting, _this.waiting) || other.waiting == _this.waiting)&&(identical(other.playing, _this.playing) || other.playing == _this.playing));
}


@override
int get hashCode {
  final _this = this as TableTraffic;
  return Object.hash(runtimeType,_this.stake,_this.waiting,_this.playing);
}

@override
String toString() {
  final _this = this as TableTraffic;
  return 'TableTraffic(stake: ${_this.stake}, waiting: ${_this.waiting}, playing: ${_this.playing})';
}


}

/// @nodoc
abstract mixin class $TableTrafficCopyWith<$Res>  {
  factory $TableTrafficCopyWith(TableTraffic value, $Res Function(TableTraffic) _then) = _$TableTrafficCopyWithImpl;
@useResult
$Res call({
 int stake, int waiting, int playing
});




}
/// @nodoc
class _$TableTrafficCopyWithImpl<$Res>
    implements $TableTrafficCopyWith<$Res> {
  _$TableTrafficCopyWithImpl(this._self, this._then);

  final TableTraffic _self;
  final $Res Function(TableTraffic) _then;

/// Create a copy of TableTraffic
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stake = null,Object? waiting = null,Object? playing = null,}) {
  return _then(TableTraffic(
stake: null == stake ? _self.stake : stake // ignore: cast_nullable_to_non_nullable
as int,waiting: null == waiting ? _self.waiting : waiting // ignore: cast_nullable_to_non_nullable
as int,playing: null == playing ? _self.playing : playing // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TableTraffic].
extension TableTrafficPatterns on TableTraffic {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TableTraffic value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TableTraffic() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TableTraffic value)  $default,){
final _that = this;
switch (_that) {
case _TableTraffic():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TableTraffic value)?  $default,){
final _that = this;
switch (_that) {
case _TableTraffic() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int stake,  int waiting,  int playing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TableTraffic() when $default != null:
return $default(_that.stake,_that.waiting,_that.playing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int stake,  int waiting,  int playing)  $default,) {final _that = this;
switch (_that) {
case _TableTraffic():
return $default(_that.stake,_that.waiting,_that.playing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int stake,  int waiting,  int playing)?  $default,) {final _that = this;
switch (_that) {
case _TableTraffic() when $default != null:
return $default(_that.stake,_that.waiting,_that.playing);case _:
  return null;

}
}

}

/// @nodoc


class _TableTraffic implements TableTraffic {
  const _TableTraffic({required this.stake, required this.waiting, required this.playing});
  

@override final  int stake;
@override final  int waiting;
@override final  int playing;

/// Create a copy of TableTraffic
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TableTrafficCopyWith<_TableTraffic> get copyWith => __$TableTrafficCopyWithImpl<_TableTraffic>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TableTraffic&&(identical(other.stake, stake) || other.stake == stake)&&(identical(other.waiting, waiting) || other.waiting == waiting)&&(identical(other.playing, playing) || other.playing == playing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,stake,waiting,playing);
}

@override
String toString() {
    return 'TableTraffic(stake: $stake, waiting: $waiting, playing: $playing)';
}


}

/// @nodoc
abstract mixin class _$TableTrafficCopyWith<$Res> implements $TableTrafficCopyWith<$Res> {
  factory _$TableTrafficCopyWith(_TableTraffic value, $Res Function(_TableTraffic) _then) = __$TableTrafficCopyWithImpl;
@override @useResult
$Res call({
 int stake, int waiting, int playing
});




}
/// @nodoc
class __$TableTrafficCopyWithImpl<$Res>
    implements _$TableTrafficCopyWith<$Res> {
  __$TableTrafficCopyWithImpl(this._self, this._then);

  final _TableTraffic _self;
  final $Res Function(_TableTraffic) _then;

/// Create a copy of TableTraffic
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stake = null,Object? waiting = null,Object? playing = null,}) {
  return _then(_TableTraffic(
stake: null == stake ? _self.stake : stake // ignore: cast_nullable_to_non_nullable
as int,waiting: null == waiting ? _self.waiting : waiting // ignore: cast_nullable_to_non_nullable
as int,playing: null == playing ? _self.playing : playing // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$GameTraffic {

 GameKind get game; int get openRooms; int get searching;
/// Create a copy of GameTraffic
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameTrafficCopyWith<GameTraffic> get copyWith => _$GameTrafficCopyWithImpl<GameTraffic>(this as GameTraffic, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GameTraffic;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameTraffic&&(identical(other.game, _this.game) || other.game == _this.game)&&(identical(other.openRooms, _this.openRooms) || other.openRooms == _this.openRooms)&&(identical(other.searching, _this.searching) || other.searching == _this.searching));
}


@override
int get hashCode {
  final _this = this as GameTraffic;
  return Object.hash(runtimeType,_this.game,_this.openRooms,_this.searching);
}

@override
String toString() {
  final _this = this as GameTraffic;
  return 'GameTraffic(game: ${_this.game}, openRooms: ${_this.openRooms}, searching: ${_this.searching})';
}


}

/// @nodoc
abstract mixin class $GameTrafficCopyWith<$Res>  {
  factory $GameTrafficCopyWith(GameTraffic value, $Res Function(GameTraffic) _then) = _$GameTrafficCopyWithImpl;
@useResult
$Res call({
 GameKind game, int openRooms, int searching
});




}
/// @nodoc
class _$GameTrafficCopyWithImpl<$Res>
    implements $GameTrafficCopyWith<$Res> {
  _$GameTrafficCopyWithImpl(this._self, this._then);

  final GameTraffic _self;
  final $Res Function(GameTraffic) _then;

/// Create a copy of GameTraffic
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? game = null,Object? openRooms = null,Object? searching = null,}) {
  return _then(GameTraffic(
game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,openRooms: null == openRooms ? _self.openRooms : openRooms // ignore: cast_nullable_to_non_nullable
as int,searching: null == searching ? _self.searching : searching // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [GameTraffic].
extension GameTrafficPatterns on GameTraffic {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameTraffic value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameTraffic() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameTraffic value)  $default,){
final _that = this;
switch (_that) {
case _GameTraffic():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameTraffic value)?  $default,){
final _that = this;
switch (_that) {
case _GameTraffic() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GameKind game,  int openRooms,  int searching)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameTraffic() when $default != null:
return $default(_that.game,_that.openRooms,_that.searching);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GameKind game,  int openRooms,  int searching)  $default,) {final _that = this;
switch (_that) {
case _GameTraffic():
return $default(_that.game,_that.openRooms,_that.searching);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GameKind game,  int openRooms,  int searching)?  $default,) {final _that = this;
switch (_that) {
case _GameTraffic() when $default != null:
return $default(_that.game,_that.openRooms,_that.searching);case _:
  return null;

}
}

}

/// @nodoc


class _GameTraffic implements GameTraffic {
  const _GameTraffic({required this.game, required this.openRooms, required this.searching});
  

@override final  GameKind game;
@override final  int openRooms;
@override final  int searching;

/// Create a copy of GameTraffic
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameTrafficCopyWith<_GameTraffic> get copyWith => __$GameTrafficCopyWithImpl<_GameTraffic>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameTraffic&&(identical(other.game, game) || other.game == game)&&(identical(other.openRooms, openRooms) || other.openRooms == openRooms)&&(identical(other.searching, searching) || other.searching == searching));
}


@override
int get hashCode {
    return Object.hash(runtimeType,game,openRooms,searching);
}

@override
String toString() {
    return 'GameTraffic(game: $game, openRooms: $openRooms, searching: $searching)';
}


}

/// @nodoc
abstract mixin class _$GameTrafficCopyWith<$Res> implements $GameTrafficCopyWith<$Res> {
  factory _$GameTrafficCopyWith(_GameTraffic value, $Res Function(_GameTraffic) _then) = __$GameTrafficCopyWithImpl;
@override @useResult
$Res call({
 GameKind game, int openRooms, int searching
});




}
/// @nodoc
class __$GameTrafficCopyWithImpl<$Res>
    implements _$GameTrafficCopyWith<$Res> {
  __$GameTrafficCopyWithImpl(this._self, this._then);

  final _GameTraffic _self;
  final $Res Function(_GameTraffic) _then;

/// Create a copy of GameTraffic
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? game = null,Object? openRooms = null,Object? searching = null,}) {
  return _then(_GameTraffic(
game: null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind,openRooms: null == openRooms ? _self.openRooms : openRooms // ignore: cast_nullable_to_non_nullable
as int,searching: null == searching ? _self.searching : searching // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
