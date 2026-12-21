// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'clubs.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ClubBadge {

 String get id; String get name; String get tag; ClubEmblem get emblem; int get members;
/// Create a copy of ClubBadge
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClubBadgeCopyWith<ClubBadge> get copyWith => _$ClubBadgeCopyWithImpl<ClubBadge>(this as ClubBadge, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClubBadge;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClubBadge&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.tag, _this.tag) || other.tag == _this.tag)&&(identical(other.emblem, _this.emblem) || other.emblem == _this.emblem)&&(identical(other.members, _this.members) || other.members == _this.members));
}


@override
int get hashCode {
  final _this = this as ClubBadge;
  return Object.hash(runtimeType,_this.id,_this.name,_this.tag,_this.emblem,_this.members);
}

@override
String toString() {
  final _this = this as ClubBadge;
  return 'ClubBadge(id: ${_this.id}, name: ${_this.name}, tag: ${_this.tag}, emblem: ${_this.emblem}, members: ${_this.members})';
}


}

/// @nodoc
abstract mixin class $ClubBadgeCopyWith<$Res>  {
  factory $ClubBadgeCopyWith(ClubBadge value, $Res Function(ClubBadge) _then) = _$ClubBadgeCopyWithImpl;
@useResult
$Res call({
 String id, String name, String tag, ClubEmblem emblem, int members
});




}
/// @nodoc
class _$ClubBadgeCopyWithImpl<$Res>
    implements $ClubBadgeCopyWith<$Res> {
  _$ClubBadgeCopyWithImpl(this._self, this._then);

  final ClubBadge _self;
  final $Res Function(ClubBadge) _then;

/// Create a copy of ClubBadge
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? tag = null,Object? emblem = null,Object? members = null,}) {
  return _then(ClubBadge(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,tag: null == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String,emblem: null == emblem ? _self.emblem : emblem // ignore: cast_nullable_to_non_nullable
as ClubEmblem,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ClubBadge].
extension ClubBadgePatterns on ClubBadge {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClubBadge value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClubBadge() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClubBadge value)  $default,){
final _that = this;
switch (_that) {
case _ClubBadge():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClubBadge value)?  $default,){
final _that = this;
switch (_that) {
case _ClubBadge() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String tag,  ClubEmblem emblem,  int members)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClubBadge() when $default != null:
return $default(_that.id,_that.name,_that.tag,_that.emblem,_that.members);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String tag,  ClubEmblem emblem,  int members)  $default,) {final _that = this;
switch (_that) {
case _ClubBadge():
return $default(_that.id,_that.name,_that.tag,_that.emblem,_that.members);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String tag,  ClubEmblem emblem,  int members)?  $default,) {final _that = this;
switch (_that) {
case _ClubBadge() when $default != null:
return $default(_that.id,_that.name,_that.tag,_that.emblem,_that.members);case _:
  return null;

}
}

}

/// @nodoc


class _ClubBadge implements ClubBadge {
  const _ClubBadge({required this.id, required this.name, required this.tag, required this.emblem, this.members = 0});
  

@override final  String id;
@override final  String name;
@override final  String tag;
@override final  ClubEmblem emblem;
@override@JsonKey() final  int members;

/// Create a copy of ClubBadge
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClubBadgeCopyWith<_ClubBadge> get copyWith => __$ClubBadgeCopyWithImpl<_ClubBadge>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClubBadge&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.tag, tag) || other.tag == tag)&&(identical(other.emblem, emblem) || other.emblem == emblem)&&(identical(other.members, members) || other.members == members));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,tag,emblem,members);
}

@override
String toString() {
    return 'ClubBadge(id: $id, name: $name, tag: $tag, emblem: $emblem, members: $members)';
}


}

/// @nodoc
abstract mixin class _$ClubBadgeCopyWith<$Res> implements $ClubBadgeCopyWith<$Res> {
  factory _$ClubBadgeCopyWith(_ClubBadge value, $Res Function(_ClubBadge) _then) = __$ClubBadgeCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String tag, ClubEmblem emblem, int members
});




}
/// @nodoc
class __$ClubBadgeCopyWithImpl<$Res>
    implements _$ClubBadgeCopyWith<$Res> {
  __$ClubBadgeCopyWithImpl(this._self, this._then);

  final _ClubBadge _self;
  final $Res Function(_ClubBadge) _then;

/// Create a copy of ClubBadge
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? tag = null,Object? emblem = null,Object? members = null,}) {
  return _then(_ClubBadge(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,tag: null == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String,emblem: null == emblem ? _self.emblem : emblem // ignore: cast_nullable_to_non_nullable
as ClubEmblem,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$Club {

 ClubBadge get badge; String get ownerId; bool get isMember; List<ClubMember> get members;/// Such as `2026-12`, with the points made in it.
 String get month; int get points; int get trophies;/// This month's place. Null before the first points.
 int? get place;/// To invite others. Only members see it.
 String? get code;/// The club this player is in, which may be another one.
 String? get myClubId;/// Games against other clubs. Only members see them.
 List<ClubEvent> get events;
/// Create a copy of Club
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClubCopyWith<Club> get copyWith => _$ClubCopyWithImpl<Club>(this as Club, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Club;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Club&&(identical(other.badge, _this.badge) || other.badge == _this.badge)&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&(identical(other.isMember, _this.isMember) || other.isMember == _this.isMember)&&const DeepCollectionEquality().equals(other.members, _this.members)&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.trophies, _this.trophies) || other.trophies == _this.trophies)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.myClubId, _this.myClubId) || other.myClubId == _this.myClubId)&&const DeepCollectionEquality().equals(other.events, _this.events));
}


@override
int get hashCode {
  final _this = this as Club;
  return Object.hash(runtimeType,_this.badge,_this.ownerId,_this.isMember,const DeepCollectionEquality().hash(_this.members),_this.month,_this.points,_this.trophies,_this.place,_this.code,_this.myClubId,const DeepCollectionEquality().hash(_this.events));
}

@override
String toString() {
  final _this = this as Club;
  return 'Club(badge: ${_this.badge}, ownerId: ${_this.ownerId}, isMember: ${_this.isMember}, members: ${_this.members}, month: ${_this.month}, points: ${_this.points}, trophies: ${_this.trophies}, place: ${_this.place}, code: ${_this.code}, myClubId: ${_this.myClubId}, events: ${_this.events})';
}


}

/// @nodoc
abstract mixin class $ClubCopyWith<$Res>  {
  factory $ClubCopyWith(Club value, $Res Function(Club) _then) = _$ClubCopyWithImpl;
@useResult
$Res call({
 ClubBadge badge, String ownerId, bool isMember, List<ClubMember> members, String month, int points, int trophies, int? place, String? code, String? myClubId, List<ClubEvent> events
});


$ClubBadgeCopyWith<$Res> get badge;

}
/// @nodoc
class _$ClubCopyWithImpl<$Res>
    implements $ClubCopyWith<$Res> {
  _$ClubCopyWithImpl(this._self, this._then);

  final Club _self;
  final $Res Function(Club) _then;

/// Create a copy of Club
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? badge = null,Object? ownerId = null,Object? isMember = null,Object? members = null,Object? month = null,Object? points = null,Object? trophies = null,Object? place = freezed,Object? code = freezed,Object? myClubId = freezed,Object? events = null,}) {
  return _then(Club(
badge: null == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as ClubBadge,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,isMember: null == isMember ? _self.isMember : isMember // ignore: cast_nullable_to_non_nullable
as bool,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<ClubMember>,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,trophies: null == trophies ? _self.trophies : trophies // ignore: cast_nullable_to_non_nullable
as int,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as int?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,myClubId: freezed == myClubId ? _self.myClubId : myClubId // ignore: cast_nullable_to_non_nullable
as String?,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<ClubEvent>,
  ));
}
/// Create a copy of Club
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClubBadgeCopyWith<$Res> get badge {
  
  return $ClubBadgeCopyWith<$Res>(_self.badge, (value) {
    return _then(_self.copyWith(badge: value));
  });
}
}


/// Adds pattern-matching-related methods to [Club].
extension ClubPatterns on Club {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Club value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Club() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Club value)  $default,){
final _that = this;
switch (_that) {
case _Club():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Club value)?  $default,){
final _that = this;
switch (_that) {
case _Club() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ClubBadge badge,  String ownerId,  bool isMember,  List<ClubMember> members,  String month,  int points,  int trophies,  int? place,  String? code,  String? myClubId,  List<ClubEvent> events)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Club() when $default != null:
return $default(_that.badge,_that.ownerId,_that.isMember,_that.members,_that.month,_that.points,_that.trophies,_that.place,_that.code,_that.myClubId,_that.events);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ClubBadge badge,  String ownerId,  bool isMember,  List<ClubMember> members,  String month,  int points,  int trophies,  int? place,  String? code,  String? myClubId,  List<ClubEvent> events)  $default,) {final _that = this;
switch (_that) {
case _Club():
return $default(_that.badge,_that.ownerId,_that.isMember,_that.members,_that.month,_that.points,_that.trophies,_that.place,_that.code,_that.myClubId,_that.events);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ClubBadge badge,  String ownerId,  bool isMember,  List<ClubMember> members,  String month,  int points,  int trophies,  int? place,  String? code,  String? myClubId,  List<ClubEvent> events)?  $default,) {final _that = this;
switch (_that) {
case _Club() when $default != null:
return $default(_that.badge,_that.ownerId,_that.isMember,_that.members,_that.month,_that.points,_that.trophies,_that.place,_that.code,_that.myClubId,_that.events);case _:
  return null;

}
}

}

/// @nodoc


class _Club implements Club {
  const _Club({required this.badge, required this.ownerId, required this.isMember, required  List<ClubMember> members, required this.month, required this.points, required this.trophies, this.place, this.code, this.myClubId,  List<ClubEvent> events = const <ClubEvent>[]}): _members = members,_events = events;
  

@override final  ClubBadge badge;
@override final  String ownerId;
@override final  bool isMember;
 final  List<ClubMember> _members;
@override List<ClubMember> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}

/// Such as `2026-12`, with the points made in it.
@override final  String month;
@override final  int points;
@override final  int trophies;
/// This month's place. Null before the first points.
@override final  int? place;
/// To invite others. Only members see it.
@override final  String? code;
/// The club this player is in, which may be another one.
@override final  String? myClubId;
/// Games against other clubs. Only members see them.
 final  List<ClubEvent> _events;
/// Games against other clubs. Only members see them.
@override@JsonKey() List<ClubEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}


/// Create a copy of Club
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClubCopyWith<_Club> get copyWith => __$ClubCopyWithImpl<_Club>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Club&&(identical(other.badge, badge) || other.badge == badge)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.isMember, isMember) || other.isMember == isMember)&&const DeepCollectionEquality().equals(other.members, _members)&&(identical(other.month, month) || other.month == month)&&(identical(other.points, points) || other.points == points)&&(identical(other.trophies, trophies) || other.trophies == trophies)&&(identical(other.place, place) || other.place == place)&&(identical(other.code, code) || other.code == code)&&(identical(other.myClubId, myClubId) || other.myClubId == myClubId)&&const DeepCollectionEquality().equals(other.events, _events));
}


@override
int get hashCode {
    return Object.hash(runtimeType,badge,ownerId,isMember,const DeepCollectionEquality().hash(_members),month,points,trophies,place,code,myClubId,const DeepCollectionEquality().hash(_events));
}

@override
String toString() {
    return 'Club(badge: $badge, ownerId: $ownerId, isMember: $isMember, members: $members, month: $month, points: $points, trophies: $trophies, place: $place, code: $code, myClubId: $myClubId, events: $events)';
}


}

/// @nodoc
abstract mixin class _$ClubCopyWith<$Res> implements $ClubCopyWith<$Res> {
  factory _$ClubCopyWith(_Club value, $Res Function(_Club) _then) = __$ClubCopyWithImpl;
@override @useResult
$Res call({
 ClubBadge badge, String ownerId, bool isMember, List<ClubMember> members, String month, int points, int trophies, int? place, String? code, String? myClubId, List<ClubEvent> events
});


@override $ClubBadgeCopyWith<$Res> get badge;

}
/// @nodoc
class __$ClubCopyWithImpl<$Res>
    implements _$ClubCopyWith<$Res> {
  __$ClubCopyWithImpl(this._self, this._then);

  final _Club _self;
  final $Res Function(_Club) _then;

/// Create a copy of Club
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? badge = null,Object? ownerId = null,Object? isMember = null,Object? members = null,Object? month = null,Object? points = null,Object? trophies = null,Object? place = freezed,Object? code = freezed,Object? myClubId = freezed,Object? events = null,}) {
  return _then(_Club(
badge: null == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as ClubBadge,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,isMember: null == isMember ? _self.isMember : isMember // ignore: cast_nullable_to_non_nullable
as bool,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<ClubMember>,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,trophies: null == trophies ? _self.trophies : trophies // ignore: cast_nullable_to_non_nullable
as int,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as int?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,myClubId: freezed == myClubId ? _self.myClubId : myClubId // ignore: cast_nullable_to_non_nullable
as String?,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<ClubEvent>,
  ));
}

/// Create a copy of Club
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClubBadgeCopyWith<$Res> get badge {
  
  return $ClubBadgeCopyWith<$Res>(_self.badge, (value) {
    return _then(_self.copyWith(badge: value));
  });
}
}

/// @nodoc
mixin _$ClubMember {

 String get userId; String get name; bool get isOwner; int get points; int get games; int get wins;
/// Create a copy of ClubMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClubMemberCopyWith<ClubMember> get copyWith => _$ClubMemberCopyWithImpl<ClubMember>(this as ClubMember, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClubMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClubMember&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.isOwner, _this.isOwner) || other.isOwner == _this.isOwner)&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.games, _this.games) || other.games == _this.games)&&(identical(other.wins, _this.wins) || other.wins == _this.wins));
}


@override
int get hashCode {
  final _this = this as ClubMember;
  return Object.hash(runtimeType,_this.userId,_this.name,_this.isOwner,_this.points,_this.games,_this.wins);
}

@override
String toString() {
  final _this = this as ClubMember;
  return 'ClubMember(userId: ${_this.userId}, name: ${_this.name}, isOwner: ${_this.isOwner}, points: ${_this.points}, games: ${_this.games}, wins: ${_this.wins})';
}


}

/// @nodoc
abstract mixin class $ClubMemberCopyWith<$Res>  {
  factory $ClubMemberCopyWith(ClubMember value, $Res Function(ClubMember) _then) = _$ClubMemberCopyWithImpl;
@useResult
$Res call({
 String userId, String name, bool isOwner, int points, int games, int wins
});




}
/// @nodoc
class _$ClubMemberCopyWithImpl<$Res>
    implements $ClubMemberCopyWith<$Res> {
  _$ClubMemberCopyWithImpl(this._self, this._then);

  final ClubMember _self;
  final $Res Function(ClubMember) _then;

/// Create a copy of ClubMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? name = null,Object? isOwner = null,Object? points = null,Object? games = null,Object? wins = null,}) {
  return _then(ClubMember(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isOwner: null == isOwner ? _self.isOwner : isOwner // ignore: cast_nullable_to_non_nullable
as bool,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,wins: null == wins ? _self.wins : wins // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ClubMember].
extension ClubMemberPatterns on ClubMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClubMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClubMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClubMember value)  $default,){
final _that = this;
switch (_that) {
case _ClubMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClubMember value)?  $default,){
final _that = this;
switch (_that) {
case _ClubMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String name,  bool isOwner,  int points,  int games,  int wins)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClubMember() when $default != null:
return $default(_that.userId,_that.name,_that.isOwner,_that.points,_that.games,_that.wins);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String name,  bool isOwner,  int points,  int games,  int wins)  $default,) {final _that = this;
switch (_that) {
case _ClubMember():
return $default(_that.userId,_that.name,_that.isOwner,_that.points,_that.games,_that.wins);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String name,  bool isOwner,  int points,  int games,  int wins)?  $default,) {final _that = this;
switch (_that) {
case _ClubMember() when $default != null:
return $default(_that.userId,_that.name,_that.isOwner,_that.points,_that.games,_that.wins);case _:
  return null;

}
}

}

/// @nodoc


class _ClubMember implements ClubMember {
  const _ClubMember({required this.userId, required this.name, required this.isOwner, required this.points, required this.games, required this.wins});
  

@override final  String userId;
@override final  String name;
@override final  bool isOwner;
@override final  int points;
@override final  int games;
@override final  int wins;

/// Create a copy of ClubMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClubMemberCopyWith<_ClubMember> get copyWith => __$ClubMemberCopyWithImpl<_ClubMember>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClubMember&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.isOwner, isOwner) || other.isOwner == isOwner)&&(identical(other.points, points) || other.points == points)&&(identical(other.games, games) || other.games == games)&&(identical(other.wins, wins) || other.wins == wins));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,name,isOwner,points,games,wins);
}

@override
String toString() {
    return 'ClubMember(userId: $userId, name: $name, isOwner: $isOwner, points: $points, games: $games, wins: $wins)';
}


}

/// @nodoc
abstract mixin class _$ClubMemberCopyWith<$Res> implements $ClubMemberCopyWith<$Res> {
  factory _$ClubMemberCopyWith(_ClubMember value, $Res Function(_ClubMember) _then) = __$ClubMemberCopyWithImpl;
@override @useResult
$Res call({
 String userId, String name, bool isOwner, int points, int games, int wins
});




}
/// @nodoc
class __$ClubMemberCopyWithImpl<$Res>
    implements _$ClubMemberCopyWith<$Res> {
  __$ClubMemberCopyWithImpl(this._self, this._then);

  final _ClubMember _self;
  final $Res Function(_ClubMember) _then;

/// Create a copy of ClubMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? name = null,Object? isOwner = null,Object? points = null,Object? games = null,Object? wins = null,}) {
  return _then(_ClubMember(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isOwner: null == isOwner ? _self.isOwner : isOwner // ignore: cast_nullable_to_non_nullable
as bool,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,wins: null == wins ? _self.wins : wins // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ClubEvent {

 String get code; String get name; TournamentStatus get status; String get clubA; String get clubB;/// This club is club A.
 bool get isClubA; String? get winnerClubId;
/// Create a copy of ClubEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClubEventCopyWith<ClubEvent> get copyWith => _$ClubEventCopyWithImpl<ClubEvent>(this as ClubEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClubEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClubEvent&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.clubA, _this.clubA) || other.clubA == _this.clubA)&&(identical(other.clubB, _this.clubB) || other.clubB == _this.clubB)&&(identical(other.isClubA, _this.isClubA) || other.isClubA == _this.isClubA)&&(identical(other.winnerClubId, _this.winnerClubId) || other.winnerClubId == _this.winnerClubId));
}


@override
int get hashCode {
  final _this = this as ClubEvent;
  return Object.hash(runtimeType,_this.code,_this.name,_this.status,_this.clubA,_this.clubB,_this.isClubA,_this.winnerClubId);
}

@override
String toString() {
  final _this = this as ClubEvent;
  return 'ClubEvent(code: ${_this.code}, name: ${_this.name}, status: ${_this.status}, clubA: ${_this.clubA}, clubB: ${_this.clubB}, isClubA: ${_this.isClubA}, winnerClubId: ${_this.winnerClubId})';
}


}

/// @nodoc
abstract mixin class $ClubEventCopyWith<$Res>  {
  factory $ClubEventCopyWith(ClubEvent value, $Res Function(ClubEvent) _then) = _$ClubEventCopyWithImpl;
@useResult
$Res call({
 String code, String name, TournamentStatus status, String clubA, String clubB, bool isClubA, String? winnerClubId
});




}
/// @nodoc
class _$ClubEventCopyWithImpl<$Res>
    implements $ClubEventCopyWith<$Res> {
  _$ClubEventCopyWithImpl(this._self, this._then);

  final ClubEvent _self;
  final $Res Function(ClubEvent) _then;

/// Create a copy of ClubEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? name = null,Object? status = null,Object? clubA = null,Object? clubB = null,Object? isClubA = null,Object? winnerClubId = freezed,}) {
  return _then(ClubEvent(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TournamentStatus,clubA: null == clubA ? _self.clubA : clubA // ignore: cast_nullable_to_non_nullable
as String,clubB: null == clubB ? _self.clubB : clubB // ignore: cast_nullable_to_non_nullable
as String,isClubA: null == isClubA ? _self.isClubA : isClubA // ignore: cast_nullable_to_non_nullable
as bool,winnerClubId: freezed == winnerClubId ? _self.winnerClubId : winnerClubId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClubEvent].
extension ClubEventPatterns on ClubEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClubEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClubEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClubEvent value)  $default,){
final _that = this;
switch (_that) {
case _ClubEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClubEvent value)?  $default,){
final _that = this;
switch (_that) {
case _ClubEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String name,  TournamentStatus status,  String clubA,  String clubB,  bool isClubA,  String? winnerClubId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClubEvent() when $default != null:
return $default(_that.code,_that.name,_that.status,_that.clubA,_that.clubB,_that.isClubA,_that.winnerClubId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String name,  TournamentStatus status,  String clubA,  String clubB,  bool isClubA,  String? winnerClubId)  $default,) {final _that = this;
switch (_that) {
case _ClubEvent():
return $default(_that.code,_that.name,_that.status,_that.clubA,_that.clubB,_that.isClubA,_that.winnerClubId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String name,  TournamentStatus status,  String clubA,  String clubB,  bool isClubA,  String? winnerClubId)?  $default,) {final _that = this;
switch (_that) {
case _ClubEvent() when $default != null:
return $default(_that.code,_that.name,_that.status,_that.clubA,_that.clubB,_that.isClubA,_that.winnerClubId);case _:
  return null;

}
}

}

/// @nodoc


class _ClubEvent implements ClubEvent {
  const _ClubEvent({required this.code, required this.name, required this.status, required this.clubA, required this.clubB, required this.isClubA, this.winnerClubId});
  

@override final  String code;
@override final  String name;
@override final  TournamentStatus status;
@override final  String clubA;
@override final  String clubB;
/// This club is club A.
@override final  bool isClubA;
@override final  String? winnerClubId;

/// Create a copy of ClubEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClubEventCopyWith<_ClubEvent> get copyWith => __$ClubEventCopyWithImpl<_ClubEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClubEvent&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.clubA, clubA) || other.clubA == clubA)&&(identical(other.clubB, clubB) || other.clubB == clubB)&&(identical(other.isClubA, isClubA) || other.isClubA == isClubA)&&(identical(other.winnerClubId, winnerClubId) || other.winnerClubId == winnerClubId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,name,status,clubA,clubB,isClubA,winnerClubId);
}

@override
String toString() {
    return 'ClubEvent(code: $code, name: $name, status: $status, clubA: $clubA, clubB: $clubB, isClubA: $isClubA, winnerClubId: $winnerClubId)';
}


}

/// @nodoc
abstract mixin class _$ClubEventCopyWith<$Res> implements $ClubEventCopyWith<$Res> {
  factory _$ClubEventCopyWith(_ClubEvent value, $Res Function(_ClubEvent) _then) = __$ClubEventCopyWithImpl;
@override @useResult
$Res call({
 String code, String name, TournamentStatus status, String clubA, String clubB, bool isClubA, String? winnerClubId
});




}
/// @nodoc
class __$ClubEventCopyWithImpl<$Res>
    implements _$ClubEventCopyWith<$Res> {
  __$ClubEventCopyWithImpl(this._self, this._then);

  final _ClubEvent _self;
  final $Res Function(_ClubEvent) _then;

/// Create a copy of ClubEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? name = null,Object? status = null,Object? clubA = null,Object? clubB = null,Object? isClubA = null,Object? winnerClubId = freezed,}) {
  return _then(_ClubEvent(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TournamentStatus,clubA: null == clubA ? _self.clubA : clubA // ignore: cast_nullable_to_non_nullable
as String,clubB: null == clubB ? _self.clubB : clubB // ignore: cast_nullable_to_non_nullable
as String,isClubA: null == isClubA ? _self.isClubA : isClubA // ignore: cast_nullable_to_non_nullable
as bool,winnerClubId: freezed == winnerClubId ? _self.winnerClubId : winnerClubId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ClubPreview {

 ClubBadge get badge; String get code; bool get isMember;/// Already in some club, so leaving it comes first.
 bool get inAClub;
/// Create a copy of ClubPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClubPreviewCopyWith<ClubPreview> get copyWith => _$ClubPreviewCopyWithImpl<ClubPreview>(this as ClubPreview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClubPreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClubPreview&&(identical(other.badge, _this.badge) || other.badge == _this.badge)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.isMember, _this.isMember) || other.isMember == _this.isMember)&&(identical(other.inAClub, _this.inAClub) || other.inAClub == _this.inAClub));
}


@override
int get hashCode {
  final _this = this as ClubPreview;
  return Object.hash(runtimeType,_this.badge,_this.code,_this.isMember,_this.inAClub);
}

@override
String toString() {
  final _this = this as ClubPreview;
  return 'ClubPreview(badge: ${_this.badge}, code: ${_this.code}, isMember: ${_this.isMember}, inAClub: ${_this.inAClub})';
}


}

/// @nodoc
abstract mixin class $ClubPreviewCopyWith<$Res>  {
  factory $ClubPreviewCopyWith(ClubPreview value, $Res Function(ClubPreview) _then) = _$ClubPreviewCopyWithImpl;
@useResult
$Res call({
 ClubBadge badge, String code, bool isMember, bool inAClub
});


$ClubBadgeCopyWith<$Res> get badge;

}
/// @nodoc
class _$ClubPreviewCopyWithImpl<$Res>
    implements $ClubPreviewCopyWith<$Res> {
  _$ClubPreviewCopyWithImpl(this._self, this._then);

  final ClubPreview _self;
  final $Res Function(ClubPreview) _then;

/// Create a copy of ClubPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? badge = null,Object? code = null,Object? isMember = null,Object? inAClub = null,}) {
  return _then(ClubPreview(
badge: null == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as ClubBadge,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,isMember: null == isMember ? _self.isMember : isMember // ignore: cast_nullable_to_non_nullable
as bool,inAClub: null == inAClub ? _self.inAClub : inAClub // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ClubPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClubBadgeCopyWith<$Res> get badge {
  
  return $ClubBadgeCopyWith<$Res>(_self.badge, (value) {
    return _then(_self.copyWith(badge: value));
  });
}
}


/// Adds pattern-matching-related methods to [ClubPreview].
extension ClubPreviewPatterns on ClubPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClubPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClubPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClubPreview value)  $default,){
final _that = this;
switch (_that) {
case _ClubPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClubPreview value)?  $default,){
final _that = this;
switch (_that) {
case _ClubPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ClubBadge badge,  String code,  bool isMember,  bool inAClub)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClubPreview() when $default != null:
return $default(_that.badge,_that.code,_that.isMember,_that.inAClub);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ClubBadge badge,  String code,  bool isMember,  bool inAClub)  $default,) {final _that = this;
switch (_that) {
case _ClubPreview():
return $default(_that.badge,_that.code,_that.isMember,_that.inAClub);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ClubBadge badge,  String code,  bool isMember,  bool inAClub)?  $default,) {final _that = this;
switch (_that) {
case _ClubPreview() when $default != null:
return $default(_that.badge,_that.code,_that.isMember,_that.inAClub);case _:
  return null;

}
}

}

/// @nodoc


class _ClubPreview implements ClubPreview {
  const _ClubPreview({required this.badge, required this.code, required this.isMember, required this.inAClub});
  

@override final  ClubBadge badge;
@override final  String code;
@override final  bool isMember;
/// Already in some club, so leaving it comes first.
@override final  bool inAClub;

/// Create a copy of ClubPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClubPreviewCopyWith<_ClubPreview> get copyWith => __$ClubPreviewCopyWithImpl<_ClubPreview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClubPreview&&(identical(other.badge, badge) || other.badge == badge)&&(identical(other.code, code) || other.code == code)&&(identical(other.isMember, isMember) || other.isMember == isMember)&&(identical(other.inAClub, inAClub) || other.inAClub == inAClub));
}


@override
int get hashCode {
    return Object.hash(runtimeType,badge,code,isMember,inAClub);
}

@override
String toString() {
    return 'ClubPreview(badge: $badge, code: $code, isMember: $isMember, inAClub: $inAClub)';
}


}

/// @nodoc
abstract mixin class _$ClubPreviewCopyWith<$Res> implements $ClubPreviewCopyWith<$Res> {
  factory _$ClubPreviewCopyWith(_ClubPreview value, $Res Function(_ClubPreview) _then) = __$ClubPreviewCopyWithImpl;
@override @useResult
$Res call({
 ClubBadge badge, String code, bool isMember, bool inAClub
});


@override $ClubBadgeCopyWith<$Res> get badge;

}
/// @nodoc
class __$ClubPreviewCopyWithImpl<$Res>
    implements _$ClubPreviewCopyWith<$Res> {
  __$ClubPreviewCopyWithImpl(this._self, this._then);

  final _ClubPreview _self;
  final $Res Function(_ClubPreview) _then;

/// Create a copy of ClubPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? badge = null,Object? code = null,Object? isMember = null,Object? inAClub = null,}) {
  return _then(_ClubPreview(
badge: null == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as ClubBadge,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,isMember: null == isMember ? _self.isMember : isMember // ignore: cast_nullable_to_non_nullable
as bool,inAClub: null == inAClub ? _self.inAClub : inAClub // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ClubPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClubBadgeCopyWith<$Res> get badge {
  
  return $ClubBadgeCopyWith<$Res>(_self.badge, (value) {
    return _then(_self.copyWith(badge: value));
  });
}
}

/// @nodoc
mixin _$ClubStanding {

 ClubBadge get badge; int get place; int get points; int get games; int get wins;
/// Create a copy of ClubStanding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClubStandingCopyWith<ClubStanding> get copyWith => _$ClubStandingCopyWithImpl<ClubStanding>(this as ClubStanding, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClubStanding;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClubStanding&&(identical(other.badge, _this.badge) || other.badge == _this.badge)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.games, _this.games) || other.games == _this.games)&&(identical(other.wins, _this.wins) || other.wins == _this.wins));
}


@override
int get hashCode {
  final _this = this as ClubStanding;
  return Object.hash(runtimeType,_this.badge,_this.place,_this.points,_this.games,_this.wins);
}

@override
String toString() {
  final _this = this as ClubStanding;
  return 'ClubStanding(badge: ${_this.badge}, place: ${_this.place}, points: ${_this.points}, games: ${_this.games}, wins: ${_this.wins})';
}


}

/// @nodoc
abstract mixin class $ClubStandingCopyWith<$Res>  {
  factory $ClubStandingCopyWith(ClubStanding value, $Res Function(ClubStanding) _then) = _$ClubStandingCopyWithImpl;
@useResult
$Res call({
 ClubBadge badge, int place, int points, int games, int wins
});


$ClubBadgeCopyWith<$Res> get badge;

}
/// @nodoc
class _$ClubStandingCopyWithImpl<$Res>
    implements $ClubStandingCopyWith<$Res> {
  _$ClubStandingCopyWithImpl(this._self, this._then);

  final ClubStanding _self;
  final $Res Function(ClubStanding) _then;

/// Create a copy of ClubStanding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? badge = null,Object? place = null,Object? points = null,Object? games = null,Object? wins = null,}) {
  return _then(ClubStanding(
badge: null == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as ClubBadge,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,wins: null == wins ? _self.wins : wins // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of ClubStanding
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClubBadgeCopyWith<$Res> get badge {
  
  return $ClubBadgeCopyWith<$Res>(_self.badge, (value) {
    return _then(_self.copyWith(badge: value));
  });
}
}


/// Adds pattern-matching-related methods to [ClubStanding].
extension ClubStandingPatterns on ClubStanding {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClubStanding value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClubStanding() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClubStanding value)  $default,){
final _that = this;
switch (_that) {
case _ClubStanding():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClubStanding value)?  $default,){
final _that = this;
switch (_that) {
case _ClubStanding() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ClubBadge badge,  int place,  int points,  int games,  int wins)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClubStanding() when $default != null:
return $default(_that.badge,_that.place,_that.points,_that.games,_that.wins);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ClubBadge badge,  int place,  int points,  int games,  int wins)  $default,) {final _that = this;
switch (_that) {
case _ClubStanding():
return $default(_that.badge,_that.place,_that.points,_that.games,_that.wins);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ClubBadge badge,  int place,  int points,  int games,  int wins)?  $default,) {final _that = this;
switch (_that) {
case _ClubStanding() when $default != null:
return $default(_that.badge,_that.place,_that.points,_that.games,_that.wins);case _:
  return null;

}
}

}

/// @nodoc


class _ClubStanding implements ClubStanding {
  const _ClubStanding({required this.badge, required this.place, required this.points, required this.games, required this.wins});
  

@override final  ClubBadge badge;
@override final  int place;
@override final  int points;
@override final  int games;
@override final  int wins;

/// Create a copy of ClubStanding
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClubStandingCopyWith<_ClubStanding> get copyWith => __$ClubStandingCopyWithImpl<_ClubStanding>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClubStanding&&(identical(other.badge, badge) || other.badge == badge)&&(identical(other.place, place) || other.place == place)&&(identical(other.points, points) || other.points == points)&&(identical(other.games, games) || other.games == games)&&(identical(other.wins, wins) || other.wins == wins));
}


@override
int get hashCode {
    return Object.hash(runtimeType,badge,place,points,games,wins);
}

@override
String toString() {
    return 'ClubStanding(badge: $badge, place: $place, points: $points, games: $games, wins: $wins)';
}


}

/// @nodoc
abstract mixin class _$ClubStandingCopyWith<$Res> implements $ClubStandingCopyWith<$Res> {
  factory _$ClubStandingCopyWith(_ClubStanding value, $Res Function(_ClubStanding) _then) = __$ClubStandingCopyWithImpl;
@override @useResult
$Res call({
 ClubBadge badge, int place, int points, int games, int wins
});


@override $ClubBadgeCopyWith<$Res> get badge;

}
/// @nodoc
class __$ClubStandingCopyWithImpl<$Res>
    implements _$ClubStandingCopyWith<$Res> {
  __$ClubStandingCopyWithImpl(this._self, this._then);

  final _ClubStanding _self;
  final $Res Function(_ClubStanding) _then;

/// Create a copy of ClubStanding
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? badge = null,Object? place = null,Object? points = null,Object? games = null,Object? wins = null,}) {
  return _then(_ClubStanding(
badge: null == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as ClubBadge,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,wins: null == wins ? _self.wins : wins // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of ClubStanding
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClubBadgeCopyWith<$Res> get badge {
  
  return $ClubBadgeCopyWith<$Res>(_self.badge, (value) {
    return _then(_self.copyWith(badge: value));
  });
}
}

// dart format on
