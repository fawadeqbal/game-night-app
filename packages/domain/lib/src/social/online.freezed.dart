// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'online.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Doing {

 DoingWhat get what; GameKind? get game;/// The lobby is open to anyone.
 bool get isPublic;
/// Create a copy of Doing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DoingCopyWith<Doing> get copyWith => _$DoingCopyWithImpl<Doing>(this as Doing, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Doing;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Doing&&(identical(other.what, _this.what) || other.what == _this.what)&&(identical(other.game, _this.game) || other.game == _this.game)&&(identical(other.isPublic, _this.isPublic) || other.isPublic == _this.isPublic));
}


@override
int get hashCode {
  final _this = this as Doing;
  return Object.hash(runtimeType,_this.what,_this.game,_this.isPublic);
}

@override
String toString() {
  final _this = this as Doing;
  return 'Doing(what: ${_this.what}, game: ${_this.game}, isPublic: ${_this.isPublic})';
}


}

/// @nodoc
abstract mixin class $DoingCopyWith<$Res>  {
  factory $DoingCopyWith(Doing value, $Res Function(Doing) _then) = _$DoingCopyWithImpl;
@useResult
$Res call({
 DoingWhat what, GameKind? game, bool isPublic
});




}
/// @nodoc
class _$DoingCopyWithImpl<$Res>
    implements $DoingCopyWith<$Res> {
  _$DoingCopyWithImpl(this._self, this._then);

  final Doing _self;
  final $Res Function(Doing) _then;

/// Create a copy of Doing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? what = null,Object? game = freezed,Object? isPublic = null,}) {
  return _then(Doing(
null == what ? _self.what : what // ignore: cast_nullable_to_non_nullable
as DoingWhat,game: freezed == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind?,isPublic: null == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Doing].
extension DoingPatterns on Doing {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Doing value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Doing() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Doing value)  $default,){
final _that = this;
switch (_that) {
case _Doing():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Doing value)?  $default,){
final _that = this;
switch (_that) {
case _Doing() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DoingWhat what,  GameKind? game,  bool isPublic)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Doing() when $default != null:
return $default(_that.what,_that.game,_that.isPublic);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DoingWhat what,  GameKind? game,  bool isPublic)  $default,) {final _that = this;
switch (_that) {
case _Doing():
return $default(_that.what,_that.game,_that.isPublic);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DoingWhat what,  GameKind? game,  bool isPublic)?  $default,) {final _that = this;
switch (_that) {
case _Doing() when $default != null:
return $default(_that.what,_that.game,_that.isPublic);case _:
  return null;

}
}

}

/// @nodoc


class _Doing implements Doing {
  const _Doing(this.what, {this.game, this.isPublic = false});
  

@override final  DoingWhat what;
@override final  GameKind? game;
/// The lobby is open to anyone.
@override@JsonKey() final  bool isPublic;

/// Create a copy of Doing
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DoingCopyWith<_Doing> get copyWith => __$DoingCopyWithImpl<_Doing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Doing&&(identical(other.what, what) || other.what == what)&&(identical(other.game, game) || other.game == game)&&(identical(other.isPublic, isPublic) || other.isPublic == isPublic));
}


@override
int get hashCode {
    return Object.hash(runtimeType,what,game,isPublic);
}

@override
String toString() {
    return 'Doing(what: $what, game: $game, isPublic: $isPublic)';
}


}

/// @nodoc
abstract mixin class _$DoingCopyWith<$Res> implements $DoingCopyWith<$Res> {
  factory _$DoingCopyWith(_Doing value, $Res Function(_Doing) _then) = __$DoingCopyWithImpl;
@override @useResult
$Res call({
 DoingWhat what, GameKind? game, bool isPublic
});




}
/// @nodoc
class __$DoingCopyWithImpl<$Res>
    implements _$DoingCopyWith<$Res> {
  __$DoingCopyWithImpl(this._self, this._then);

  final _Doing _self;
  final $Res Function(_Doing) _then;

/// Create a copy of Doing
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? what = null,Object? game = freezed,Object? isPublic = null,}) {
  return _then(_Doing(
null == what ? _self.what : what // ignore: cast_nullable_to_non_nullable
as DoingWhat,game: freezed == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as GameKind?,isPublic: null == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$Online {

 Map<String, Doing> get players;
/// Create a copy of Online
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnlineCopyWith<Online> get copyWith => _$OnlineCopyWithImpl<Online>(this as Online, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Online;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Online&&const DeepCollectionEquality().equals(other.players, _this.players));
}


@override
int get hashCode {
  final _this = this as Online;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.players));
}

@override
String toString() {
  final _this = this as Online;
  return 'Online(players: ${_this.players})';
}


}

/// @nodoc
abstract mixin class $OnlineCopyWith<$Res>  {
  factory $OnlineCopyWith(Online value, $Res Function(Online) _then) = _$OnlineCopyWithImpl;
@useResult
$Res call({
 Map<String, Doing> players
});




}
/// @nodoc
class _$OnlineCopyWithImpl<$Res>
    implements $OnlineCopyWith<$Res> {
  _$OnlineCopyWithImpl(this._self, this._then);

  final Online _self;
  final $Res Function(Online) _then;

/// Create a copy of Online
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? players = null,}) {
  return _then(Online(
null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as Map<String, Doing>,
  ));
}

}


/// Adds pattern-matching-related methods to [Online].
extension OnlinePatterns on Online {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Online value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Online() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Online value)  $default,){
final _that = this;
switch (_that) {
case _Online():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Online value)?  $default,){
final _that = this;
switch (_that) {
case _Online() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, Doing> players)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Online() when $default != null:
return $default(_that.players);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, Doing> players)  $default,) {final _that = this;
switch (_that) {
case _Online():
return $default(_that.players);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, Doing> players)?  $default,) {final _that = this;
switch (_that) {
case _Online() when $default != null:
return $default(_that.players);case _:
  return null;

}
}

}

/// @nodoc


class _Online extends Online {
  const _Online( Map<String, Doing> players): _players = players,super._();
  

 final  Map<String, Doing> _players;
@override Map<String, Doing> get players {
  if (_players is EqualUnmodifiableMapView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_players);
}


/// Create a copy of Online
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnlineCopyWith<_Online> get copyWith => __$OnlineCopyWithImpl<_Online>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Online&&const DeepCollectionEquality().equals(other.players, _players));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_players));
}

@override
String toString() {
    return 'Online(players: $players)';
}


}

/// @nodoc
abstract mixin class _$OnlineCopyWith<$Res> implements $OnlineCopyWith<$Res> {
  factory _$OnlineCopyWith(_Online value, $Res Function(_Online) _then) = __$OnlineCopyWithImpl;
@override @useResult
$Res call({
 Map<String, Doing> players
});




}
/// @nodoc
class __$OnlineCopyWithImpl<$Res>
    implements _$OnlineCopyWith<$Res> {
  __$OnlineCopyWithImpl(this._self, this._then);

  final _Online _self;
  final $Res Function(_Online) _then;

/// Create a copy of Online
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? players = null,}) {
  return _then(_Online(
null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as Map<String, Doing>,
  ));
}


}

// dart format on
