// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ongoing.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Ongoing {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Ongoing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Ongoing()';
}


}

/// @nodoc
class $OngoingCopyWith<$Res>  {
$OngoingCopyWith(Ongoing _, $Res Function(Ongoing) __);
}


/// Adds pattern-matching-related methods to [Ongoing].
extension OngoingPatterns on Ongoing {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OngoingRoom value)?  room,TResult Function( OngoingMatch value)?  match,TResult Function( OngoingWatch value)?  watch,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OngoingRoom() when room != null:
return room(_that);case OngoingMatch() when match != null:
return match(_that);case OngoingWatch() when watch != null:
return watch(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OngoingRoom value)  room,required TResult Function( OngoingMatch value)  match,required TResult Function( OngoingWatch value)  watch,}){
final _that = this;
switch (_that) {
case OngoingRoom():
return room(_that);case OngoingMatch():
return match(_that);case OngoingWatch():
return watch(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OngoingRoom value)?  room,TResult? Function( OngoingMatch value)?  match,TResult? Function( OngoingWatch value)?  watch,}){
final _that = this;
switch (_that) {
case OngoingRoom() when room != null:
return room(_that);case OngoingMatch() when match != null:
return match(_that);case OngoingWatch() when watch != null:
return watch(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  String code,  String name,  RoomStatus status,  RoomKind kind)?  room,TResult Function( String tournamentCode,  MatchStage stage,  bool isStarted)?  match,TResult Function( String matchId,  MatchStage stage,  String first,  String second)?  watch,required TResult orElse(),}) {final _that = this;
switch (_that) {
case OngoingRoom() when room != null:
return room(_that.id,_that.code,_that.name,_that.status,_that.kind);case OngoingMatch() when match != null:
return match(_that.tournamentCode,_that.stage,_that.isStarted);case OngoingWatch() when watch != null:
return watch(_that.matchId,_that.stage,_that.first,_that.second);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  String code,  String name,  RoomStatus status,  RoomKind kind)  room,required TResult Function( String tournamentCode,  MatchStage stage,  bool isStarted)  match,required TResult Function( String matchId,  MatchStage stage,  String first,  String second)  watch,}) {final _that = this;
switch (_that) {
case OngoingRoom():
return room(_that.id,_that.code,_that.name,_that.status,_that.kind);case OngoingMatch():
return match(_that.tournamentCode,_that.stage,_that.isStarted);case OngoingWatch():
return watch(_that.matchId,_that.stage,_that.first,_that.second);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  String code,  String name,  RoomStatus status,  RoomKind kind)?  room,TResult? Function( String tournamentCode,  MatchStage stage,  bool isStarted)?  match,TResult? Function( String matchId,  MatchStage stage,  String first,  String second)?  watch,}) {final _that = this;
switch (_that) {
case OngoingRoom() when room != null:
return room(_that.id,_that.code,_that.name,_that.status,_that.kind);case OngoingMatch() when match != null:
return match(_that.tournamentCode,_that.stage,_that.isStarted);case OngoingWatch() when watch != null:
return watch(_that.matchId,_that.stage,_that.first,_that.second);case _:
  return null;

}
}

}

/// @nodoc


class OngoingRoom implements Ongoing {
  const OngoingRoom({required this.id, required this.code, required this.name, required this.status, required this.kind});
  

 final  String id;
 final  String code;
 final  String name;
 final  RoomStatus status;
 final  RoomKind kind;

/// Create a copy of Ongoing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OngoingRoomCopyWith<OngoingRoom> get copyWith => _$OngoingRoomCopyWithImpl<OngoingRoom>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OngoingRoom&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,code,name,status,kind);
}

@override
String toString() {
    return 'Ongoing.room(id: $id, code: $code, name: $name, status: $status, kind: $kind)';
}


}

/// @nodoc
abstract mixin class $OngoingRoomCopyWith<$Res> implements $OngoingCopyWith<$Res> {
  factory $OngoingRoomCopyWith(OngoingRoom value, $Res Function(OngoingRoom) _then) = _$OngoingRoomCopyWithImpl;
@useResult
$Res call({
 String id, String code, String name, RoomStatus status, RoomKind kind
});




}
/// @nodoc
class _$OngoingRoomCopyWithImpl<$Res>
    implements $OngoingRoomCopyWith<$Res> {
  _$OngoingRoomCopyWithImpl(this._self, this._then);

  final OngoingRoom _self;
  final $Res Function(OngoingRoom) _then;

/// Create a copy of Ongoing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? name = null,Object? status = null,Object? kind = null,}) {
  return _then(OngoingRoom(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RoomStatus,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoomKind,
  ));
}


}

/// @nodoc


class OngoingMatch implements Ongoing {
  const OngoingMatch({required this.tournamentCode, required this.stage, required this.isStarted});
  

 final  String tournamentCode;
 final  MatchStage stage;
 final  bool isStarted;

/// Create a copy of Ongoing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OngoingMatchCopyWith<OngoingMatch> get copyWith => _$OngoingMatchCopyWithImpl<OngoingMatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OngoingMatch&&(identical(other.tournamentCode, tournamentCode) || other.tournamentCode == tournamentCode)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.isStarted, isStarted) || other.isStarted == isStarted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tournamentCode,stage,isStarted);
}

@override
String toString() {
    return 'Ongoing.match(tournamentCode: $tournamentCode, stage: $stage, isStarted: $isStarted)';
}


}

/// @nodoc
abstract mixin class $OngoingMatchCopyWith<$Res> implements $OngoingCopyWith<$Res> {
  factory $OngoingMatchCopyWith(OngoingMatch value, $Res Function(OngoingMatch) _then) = _$OngoingMatchCopyWithImpl;
@useResult
$Res call({
 String tournamentCode, MatchStage stage, bool isStarted
});


$MatchStageCopyWith<$Res> get stage;

}
/// @nodoc
class _$OngoingMatchCopyWithImpl<$Res>
    implements $OngoingMatchCopyWith<$Res> {
  _$OngoingMatchCopyWithImpl(this._self, this._then);

  final OngoingMatch _self;
  final $Res Function(OngoingMatch) _then;

/// Create a copy of Ongoing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? tournamentCode = null,Object? stage = null,Object? isStarted = null,}) {
  return _then(OngoingMatch(
tournamentCode: null == tournamentCode ? _self.tournamentCode : tournamentCode // ignore: cast_nullable_to_non_nullable
as String,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as MatchStage,isStarted: null == isStarted ? _self.isStarted : isStarted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Ongoing
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchStageCopyWith<$Res> get stage {
  
  return $MatchStageCopyWith<$Res>(_self.stage, (value) {
    return _then(_self.copyWith(stage: value));
  });
}
}

/// @nodoc


class OngoingWatch implements Ongoing {
  const OngoingWatch({required this.matchId, required this.stage, required this.first, required this.second});
  

 final  String matchId;
 final  MatchStage stage;
 final  String first;
 final  String second;

/// Create a copy of Ongoing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OngoingWatchCopyWith<OngoingWatch> get copyWith => _$OngoingWatchCopyWithImpl<OngoingWatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OngoingWatch&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.first, first) || other.first == first)&&(identical(other.second, second) || other.second == second));
}


@override
int get hashCode {
    return Object.hash(runtimeType,matchId,stage,first,second);
}

@override
String toString() {
    return 'Ongoing.watch(matchId: $matchId, stage: $stage, first: $first, second: $second)';
}


}

/// @nodoc
abstract mixin class $OngoingWatchCopyWith<$Res> implements $OngoingCopyWith<$Res> {
  factory $OngoingWatchCopyWith(OngoingWatch value, $Res Function(OngoingWatch) _then) = _$OngoingWatchCopyWithImpl;
@useResult
$Res call({
 String matchId, MatchStage stage, String first, String second
});


$MatchStageCopyWith<$Res> get stage;

}
/// @nodoc
class _$OngoingWatchCopyWithImpl<$Res>
    implements $OngoingWatchCopyWith<$Res> {
  _$OngoingWatchCopyWithImpl(this._self, this._then);

  final OngoingWatch _self;
  final $Res Function(OngoingWatch) _then;

/// Create a copy of Ongoing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? matchId = null,Object? stage = null,Object? first = null,Object? second = null,}) {
  return _then(OngoingWatch(
matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as MatchStage,first: null == first ? _self.first : first // ignore: cast_nullable_to_non_nullable
as String,second: null == second ? _self.second : second // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of Ongoing
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchStageCopyWith<$Res> get stage {
  
  return $MatchStageCopyWith<$Res>(_self.stage, (value) {
    return _then(_self.copyWith(stage: value));
  });
}
}

/// @nodoc
mixin _$MatchStage {

 String get tournament; TournamentFormat get format; int get round; int get rounds;
/// Create a copy of MatchStage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchStageCopyWith<MatchStage> get copyWith => _$MatchStageCopyWithImpl<MatchStage>(this as MatchStage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MatchStage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchStage&&(identical(other.tournament, _this.tournament) || other.tournament == _this.tournament)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.round, _this.round) || other.round == _this.round)&&(identical(other.rounds, _this.rounds) || other.rounds == _this.rounds));
}


@override
int get hashCode {
  final _this = this as MatchStage;
  return Object.hash(runtimeType,_this.tournament,_this.format,_this.round,_this.rounds);
}

@override
String toString() {
  final _this = this as MatchStage;
  return 'MatchStage(tournament: ${_this.tournament}, format: ${_this.format}, round: ${_this.round}, rounds: ${_this.rounds})';
}


}

/// @nodoc
abstract mixin class $MatchStageCopyWith<$Res>  {
  factory $MatchStageCopyWith(MatchStage value, $Res Function(MatchStage) _then) = _$MatchStageCopyWithImpl;
@useResult
$Res call({
 String tournament, TournamentFormat format, int round, int rounds
});




}
/// @nodoc
class _$MatchStageCopyWithImpl<$Res>
    implements $MatchStageCopyWith<$Res> {
  _$MatchStageCopyWithImpl(this._self, this._then);

  final MatchStage _self;
  final $Res Function(MatchStage) _then;

/// Create a copy of MatchStage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tournament = null,Object? format = null,Object? round = null,Object? rounds = null,}) {
  return _then(MatchStage(
tournament: null == tournament ? _self.tournament : tournament // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as TournamentFormat,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,rounds: null == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchStage].
extension MatchStagePatterns on MatchStage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchStage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchStage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchStage value)  $default,){
final _that = this;
switch (_that) {
case _MatchStage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchStage value)?  $default,){
final _that = this;
switch (_that) {
case _MatchStage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tournament,  TournamentFormat format,  int round,  int rounds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchStage() when $default != null:
return $default(_that.tournament,_that.format,_that.round,_that.rounds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tournament,  TournamentFormat format,  int round,  int rounds)  $default,) {final _that = this;
switch (_that) {
case _MatchStage():
return $default(_that.tournament,_that.format,_that.round,_that.rounds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tournament,  TournamentFormat format,  int round,  int rounds)?  $default,) {final _that = this;
switch (_that) {
case _MatchStage() when $default != null:
return $default(_that.tournament,_that.format,_that.round,_that.rounds);case _:
  return null;

}
}

}

/// @nodoc


class _MatchStage extends MatchStage {
  const _MatchStage({required this.tournament, required this.format, required this.round, required this.rounds}): super._();
  

@override final  String tournament;
@override final  TournamentFormat format;
@override final  int round;
@override final  int rounds;

/// Create a copy of MatchStage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchStageCopyWith<_MatchStage> get copyWith => __$MatchStageCopyWithImpl<_MatchStage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchStage&&(identical(other.tournament, tournament) || other.tournament == tournament)&&(identical(other.format, format) || other.format == format)&&(identical(other.round, round) || other.round == round)&&(identical(other.rounds, rounds) || other.rounds == rounds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tournament,format,round,rounds);
}

@override
String toString() {
    return 'MatchStage(tournament: $tournament, format: $format, round: $round, rounds: $rounds)';
}


}

/// @nodoc
abstract mixin class _$MatchStageCopyWith<$Res> implements $MatchStageCopyWith<$Res> {
  factory _$MatchStageCopyWith(_MatchStage value, $Res Function(_MatchStage) _then) = __$MatchStageCopyWithImpl;
@override @useResult
$Res call({
 String tournament, TournamentFormat format, int round, int rounds
});




}
/// @nodoc
class __$MatchStageCopyWithImpl<$Res>
    implements _$MatchStageCopyWith<$Res> {
  __$MatchStageCopyWithImpl(this._self, this._then);

  final _MatchStage _self;
  final $Res Function(_MatchStage) _then;

/// Create a copy of MatchStage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tournament = null,Object? format = null,Object? round = null,Object? rounds = null,}) {
  return _then(_MatchStage(
tournament: null == tournament ? _self.tournament : tournament // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as TournamentFormat,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,rounds: null == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
