// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppConfig {

/// Set while the game is closed for work.
 Maintenance? get maintenance;/// Features turned off, by name.
 Set<String> get off; List<Announcement> get announcements; Map<GameKind, GameSettings> get games;/// The coin tables' looks, lowest stake first.
 List<TableLook> get tables;/// Words changed by the team: language, then key.
 Map<String, Map<String, String>> get text;
/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppConfigCopyWith<AppConfig> get copyWith => _$AppConfigCopyWithImpl<AppConfig>(this as AppConfig, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppConfig&&(identical(other.maintenance, _this.maintenance) || other.maintenance == _this.maintenance)&&const DeepCollectionEquality().equals(other.off, _this.off)&&const DeepCollectionEquality().equals(other.announcements, _this.announcements)&&const DeepCollectionEquality().equals(other.games, _this.games)&&const DeepCollectionEquality().equals(other.tables, _this.tables)&&const DeepCollectionEquality().equals(other.text, _this.text));
}


@override
int get hashCode {
  final _this = this as AppConfig;
  return Object.hash(runtimeType,_this.maintenance,const DeepCollectionEquality().hash(_this.off),const DeepCollectionEquality().hash(_this.announcements),const DeepCollectionEquality().hash(_this.games),const DeepCollectionEquality().hash(_this.tables),const DeepCollectionEquality().hash(_this.text));
}

@override
String toString() {
  final _this = this as AppConfig;
  return 'AppConfig(maintenance: ${_this.maintenance}, off: ${_this.off}, announcements: ${_this.announcements}, games: ${_this.games}, tables: ${_this.tables}, text: ${_this.text})';
}


}

/// @nodoc
abstract mixin class $AppConfigCopyWith<$Res>  {
  factory $AppConfigCopyWith(AppConfig value, $Res Function(AppConfig) _then) = _$AppConfigCopyWithImpl;
@useResult
$Res call({
 Maintenance? maintenance, Set<String> off, List<Announcement> announcements, Map<GameKind, GameSettings> games, List<TableLook> tables, Map<String, Map<String, String>> text
});


$MaintenanceCopyWith<$Res>? get maintenance;

}
/// @nodoc
class _$AppConfigCopyWithImpl<$Res>
    implements $AppConfigCopyWith<$Res> {
  _$AppConfigCopyWithImpl(this._self, this._then);

  final AppConfig _self;
  final $Res Function(AppConfig) _then;

/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? maintenance = freezed,Object? off = null,Object? announcements = null,Object? games = null,Object? tables = null,Object? text = null,}) {
  return _then(AppConfig(
maintenance: freezed == maintenance ? _self.maintenance : maintenance // ignore: cast_nullable_to_non_nullable
as Maintenance?,off: null == off ? _self.off : off // ignore: cast_nullable_to_non_nullable
as Set<String>,announcements: null == announcements ? _self.announcements : announcements // ignore: cast_nullable_to_non_nullable
as List<Announcement>,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as Map<GameKind, GameSettings>,tables: null == tables ? _self.tables : tables // ignore: cast_nullable_to_non_nullable
as List<TableLook>,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, String>>,
  ));
}
/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MaintenanceCopyWith<$Res>? get maintenance {
    if (_self.maintenance == null) {
    return null;
  }

  return $MaintenanceCopyWith<$Res>(_self.maintenance!, (value) {
    return _then(_self.copyWith(maintenance: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppConfig].
extension AppConfigPatterns on AppConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppConfig value)  $default,){
final _that = this;
switch (_that) {
case _AppConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppConfig value)?  $default,){
final _that = this;
switch (_that) {
case _AppConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Maintenance? maintenance,  Set<String> off,  List<Announcement> announcements,  Map<GameKind, GameSettings> games,  List<TableLook> tables,  Map<String, Map<String, String>> text)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppConfig() when $default != null:
return $default(_that.maintenance,_that.off,_that.announcements,_that.games,_that.tables,_that.text);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Maintenance? maintenance,  Set<String> off,  List<Announcement> announcements,  Map<GameKind, GameSettings> games,  List<TableLook> tables,  Map<String, Map<String, String>> text)  $default,) {final _that = this;
switch (_that) {
case _AppConfig():
return $default(_that.maintenance,_that.off,_that.announcements,_that.games,_that.tables,_that.text);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Maintenance? maintenance,  Set<String> off,  List<Announcement> announcements,  Map<GameKind, GameSettings> games,  List<TableLook> tables,  Map<String, Map<String, String>> text)?  $default,) {final _that = this;
switch (_that) {
case _AppConfig() when $default != null:
return $default(_that.maintenance,_that.off,_that.announcements,_that.games,_that.tables,_that.text);case _:
  return null;

}
}

}

/// @nodoc


class _AppConfig extends AppConfig {
  const _AppConfig({this.maintenance,  Set<String> off = const <String>{},  List<Announcement> announcements = const <Announcement>[],  Map<GameKind, GameSettings> games = const <GameKind, GameSettings>{},  List<TableLook> tables = const <TableLook>[],  Map<String, Map<String, String>> text = const <String, Map<String, String>>{}}): _off = off,_announcements = announcements,_games = games,_tables = tables,_text = text,super._();
  

/// Set while the game is closed for work.
@override final  Maintenance? maintenance;
/// Features turned off, by name.
 final  Set<String> _off;
/// Features turned off, by name.
@override@JsonKey() Set<String> get off {
  if (_off is EqualUnmodifiableSetView) return _off;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_off);
}

 final  List<Announcement> _announcements;
@override@JsonKey() List<Announcement> get announcements {
  if (_announcements is EqualUnmodifiableListView) return _announcements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_announcements);
}

 final  Map<GameKind, GameSettings> _games;
@override@JsonKey() Map<GameKind, GameSettings> get games {
  if (_games is EqualUnmodifiableMapView) return _games;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_games);
}

/// The coin tables' looks, lowest stake first.
 final  List<TableLook> _tables;
/// The coin tables' looks, lowest stake first.
@override@JsonKey() List<TableLook> get tables {
  if (_tables is EqualUnmodifiableListView) return _tables;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tables);
}

/// Words changed by the team: language, then key.
 final  Map<String, Map<String, String>> _text;
/// Words changed by the team: language, then key.
@override@JsonKey() Map<String, Map<String, String>> get text {
  if (_text is EqualUnmodifiableMapView) return _text;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_text);
}


/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppConfigCopyWith<_AppConfig> get copyWith => __$AppConfigCopyWithImpl<_AppConfig>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppConfig&&(identical(other.maintenance, maintenance) || other.maintenance == maintenance)&&const DeepCollectionEquality().equals(other.off, _off)&&const DeepCollectionEquality().equals(other.announcements, _announcements)&&const DeepCollectionEquality().equals(other.games, _games)&&const DeepCollectionEquality().equals(other.tables, _tables)&&const DeepCollectionEquality().equals(other.text, _text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,maintenance,const DeepCollectionEquality().hash(_off),const DeepCollectionEquality().hash(_announcements),const DeepCollectionEquality().hash(_games),const DeepCollectionEquality().hash(_tables),const DeepCollectionEquality().hash(_text));
}

@override
String toString() {
    return 'AppConfig(maintenance: $maintenance, off: $off, announcements: $announcements, games: $games, tables: $tables, text: $text)';
}


}

/// @nodoc
abstract mixin class _$AppConfigCopyWith<$Res> implements $AppConfigCopyWith<$Res> {
  factory _$AppConfigCopyWith(_AppConfig value, $Res Function(_AppConfig) _then) = __$AppConfigCopyWithImpl;
@override @useResult
$Res call({
 Maintenance? maintenance, Set<String> off, List<Announcement> announcements, Map<GameKind, GameSettings> games, List<TableLook> tables, Map<String, Map<String, String>> text
});


@override $MaintenanceCopyWith<$Res>? get maintenance;

}
/// @nodoc
class __$AppConfigCopyWithImpl<$Res>
    implements _$AppConfigCopyWith<$Res> {
  __$AppConfigCopyWithImpl(this._self, this._then);

  final _AppConfig _self;
  final $Res Function(_AppConfig) _then;

/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? maintenance = freezed,Object? off = null,Object? announcements = null,Object? games = null,Object? tables = null,Object? text = null,}) {
  return _then(_AppConfig(
maintenance: freezed == maintenance ? _self.maintenance : maintenance // ignore: cast_nullable_to_non_nullable
as Maintenance?,off: null == off ? _self._off : off // ignore: cast_nullable_to_non_nullable
as Set<String>,announcements: null == announcements ? _self._announcements : announcements // ignore: cast_nullable_to_non_nullable
as List<Announcement>,games: null == games ? _self._games : games // ignore: cast_nullable_to_non_nullable
as Map<GameKind, GameSettings>,tables: null == tables ? _self._tables : tables // ignore: cast_nullable_to_non_nullable
as List<TableLook>,text: null == text ? _self._text : text // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, String>>,
  ));
}

/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MaintenanceCopyWith<$Res>? get maintenance {
    if (_self.maintenance == null) {
    return null;
  }

  return $MaintenanceCopyWith<$Res>(_self.maintenance!, (value) {
    return _then(_self.copyWith(maintenance: value));
  });
}
}

/// @nodoc
mixin _$Maintenance {

 String? get title; String? get message; DateTime? get until;
/// Create a copy of Maintenance
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MaintenanceCopyWith<Maintenance> get copyWith => _$MaintenanceCopyWithImpl<Maintenance>(this as Maintenance, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Maintenance;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Maintenance&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.until, _this.until) || other.until == _this.until));
}


@override
int get hashCode {
  final _this = this as Maintenance;
  return Object.hash(runtimeType,_this.title,_this.message,_this.until);
}

@override
String toString() {
  final _this = this as Maintenance;
  return 'Maintenance(title: ${_this.title}, message: ${_this.message}, until: ${_this.until})';
}


}

/// @nodoc
abstract mixin class $MaintenanceCopyWith<$Res>  {
  factory $MaintenanceCopyWith(Maintenance value, $Res Function(Maintenance) _then) = _$MaintenanceCopyWithImpl;
@useResult
$Res call({
 String? title, String? message, DateTime? until
});




}
/// @nodoc
class _$MaintenanceCopyWithImpl<$Res>
    implements $MaintenanceCopyWith<$Res> {
  _$MaintenanceCopyWithImpl(this._self, this._then);

  final Maintenance _self;
  final $Res Function(Maintenance) _then;

/// Create a copy of Maintenance
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? message = freezed,Object? until = freezed,}) {
  return _then(Maintenance(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,until: freezed == until ? _self.until : until // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Maintenance].
extension MaintenancePatterns on Maintenance {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Maintenance value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Maintenance() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Maintenance value)  $default,){
final _that = this;
switch (_that) {
case _Maintenance():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Maintenance value)?  $default,){
final _that = this;
switch (_that) {
case _Maintenance() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? title,  String? message,  DateTime? until)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Maintenance() when $default != null:
return $default(_that.title,_that.message,_that.until);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? title,  String? message,  DateTime? until)  $default,) {final _that = this;
switch (_that) {
case _Maintenance():
return $default(_that.title,_that.message,_that.until);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? title,  String? message,  DateTime? until)?  $default,) {final _that = this;
switch (_that) {
case _Maintenance() when $default != null:
return $default(_that.title,_that.message,_that.until);case _:
  return null;

}
}

}

/// @nodoc


class _Maintenance implements Maintenance {
  const _Maintenance({this.title, this.message, this.until});
  

@override final  String? title;
@override final  String? message;
@override final  DateTime? until;

/// Create a copy of Maintenance
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MaintenanceCopyWith<_Maintenance> get copyWith => __$MaintenanceCopyWithImpl<_Maintenance>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Maintenance&&(identical(other.title, title) || other.title == title)&&(identical(other.message, message) || other.message == message)&&(identical(other.until, until) || other.until == until));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,message,until);
}

@override
String toString() {
    return 'Maintenance(title: $title, message: $message, until: $until)';
}


}

/// @nodoc
abstract mixin class _$MaintenanceCopyWith<$Res> implements $MaintenanceCopyWith<$Res> {
  factory _$MaintenanceCopyWith(_Maintenance value, $Res Function(_Maintenance) _then) = __$MaintenanceCopyWithImpl;
@override @useResult
$Res call({
 String? title, String? message, DateTime? until
});




}
/// @nodoc
class __$MaintenanceCopyWithImpl<$Res>
    implements _$MaintenanceCopyWith<$Res> {
  __$MaintenanceCopyWithImpl(this._self, this._then);

  final _Maintenance _self;
  final $Res Function(_Maintenance) _then;

/// Create a copy of Maintenance
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? message = freezed,Object? until = freezed,}) {
  return _then(_Maintenance(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,until: freezed == until ? _self.until : until // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$Announcement {

 String get id; String get title; String? get body; String? get tone; String? get buttonLabel; String? get buttonLink;
/// Create a copy of Announcement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnnouncementCopyWith<Announcement> get copyWith => _$AnnouncementCopyWithImpl<Announcement>(this as Announcement, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Announcement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Announcement&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.tone, _this.tone) || other.tone == _this.tone)&&(identical(other.buttonLabel, _this.buttonLabel) || other.buttonLabel == _this.buttonLabel)&&(identical(other.buttonLink, _this.buttonLink) || other.buttonLink == _this.buttonLink));
}


@override
int get hashCode {
  final _this = this as Announcement;
  return Object.hash(runtimeType,_this.id,_this.title,_this.body,_this.tone,_this.buttonLabel,_this.buttonLink);
}

@override
String toString() {
  final _this = this as Announcement;
  return 'Announcement(id: ${_this.id}, title: ${_this.title}, body: ${_this.body}, tone: ${_this.tone}, buttonLabel: ${_this.buttonLabel}, buttonLink: ${_this.buttonLink})';
}


}

/// @nodoc
abstract mixin class $AnnouncementCopyWith<$Res>  {
  factory $AnnouncementCopyWith(Announcement value, $Res Function(Announcement) _then) = _$AnnouncementCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? body, String? tone, String? buttonLabel, String? buttonLink
});




}
/// @nodoc
class _$AnnouncementCopyWithImpl<$Res>
    implements $AnnouncementCopyWith<$Res> {
  _$AnnouncementCopyWithImpl(this._self, this._then);

  final Announcement _self;
  final $Res Function(Announcement) _then;

/// Create a copy of Announcement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? body = freezed,Object? tone = freezed,Object? buttonLabel = freezed,Object? buttonLink = freezed,}) {
  return _then(Announcement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,tone: freezed == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as String?,buttonLabel: freezed == buttonLabel ? _self.buttonLabel : buttonLabel // ignore: cast_nullable_to_non_nullable
as String?,buttonLink: freezed == buttonLink ? _self.buttonLink : buttonLink // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Announcement].
extension AnnouncementPatterns on Announcement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Announcement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Announcement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Announcement value)  $default,){
final _that = this;
switch (_that) {
case _Announcement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Announcement value)?  $default,){
final _that = this;
switch (_that) {
case _Announcement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? body,  String? tone,  String? buttonLabel,  String? buttonLink)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Announcement() when $default != null:
return $default(_that.id,_that.title,_that.body,_that.tone,_that.buttonLabel,_that.buttonLink);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? body,  String? tone,  String? buttonLabel,  String? buttonLink)  $default,) {final _that = this;
switch (_that) {
case _Announcement():
return $default(_that.id,_that.title,_that.body,_that.tone,_that.buttonLabel,_that.buttonLink);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? body,  String? tone,  String? buttonLabel,  String? buttonLink)?  $default,) {final _that = this;
switch (_that) {
case _Announcement() when $default != null:
return $default(_that.id,_that.title,_that.body,_that.tone,_that.buttonLabel,_that.buttonLink);case _:
  return null;

}
}

}

/// @nodoc


class _Announcement implements Announcement {
  const _Announcement({required this.id, required this.title, this.body, this.tone, this.buttonLabel, this.buttonLink});
  

@override final  String id;
@override final  String title;
@override final  String? body;
@override final  String? tone;
@override final  String? buttonLabel;
@override final  String? buttonLink;

/// Create a copy of Announcement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnnouncementCopyWith<_Announcement> get copyWith => __$AnnouncementCopyWithImpl<_Announcement>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Announcement&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.buttonLabel, buttonLabel) || other.buttonLabel == buttonLabel)&&(identical(other.buttonLink, buttonLink) || other.buttonLink == buttonLink));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,body,tone,buttonLabel,buttonLink);
}

@override
String toString() {
    return 'Announcement(id: $id, title: $title, body: $body, tone: $tone, buttonLabel: $buttonLabel, buttonLink: $buttonLink)';
}


}

/// @nodoc
abstract mixin class _$AnnouncementCopyWith<$Res> implements $AnnouncementCopyWith<$Res> {
  factory _$AnnouncementCopyWith(_Announcement value, $Res Function(_Announcement) _then) = __$AnnouncementCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? body, String? tone, String? buttonLabel, String? buttonLink
});




}
/// @nodoc
class __$AnnouncementCopyWithImpl<$Res>
    implements _$AnnouncementCopyWith<$Res> {
  __$AnnouncementCopyWithImpl(this._self, this._then);

  final _Announcement _self;
  final $Res Function(_Announcement) _then;

/// Create a copy of Announcement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? body = freezed,Object? tone = freezed,Object? buttonLabel = freezed,Object? buttonLink = freezed,}) {
  return _then(_Announcement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,tone: freezed == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as String?,buttonLabel: freezed == buttonLabel ? _self.buttonLabel : buttonLabel // ignore: cast_nullable_to_non_nullable
as String?,buttonLink: freezed == buttonLink ? _self.buttonLink : buttonLink // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$GameSettings {

 Set<PlayMode> get modes;/// Stakes of the open coin tables, lowest first.
 List<int> get tables;/// There is a quick match table without coins.
 bool get freeTable; GameRules get quickRules; GameRules get rankedRules;/// Tournament entry fees to choose from, whether free is one, and the
/// winner's share of the pot in percent.
 List<int> get tournamentFees; bool get freeTournaments; int get winnerPercent;
/// Create a copy of GameSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameSettingsCopyWith<GameSettings> get copyWith => _$GameSettingsCopyWithImpl<GameSettings>(this as GameSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GameSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameSettings&&const DeepCollectionEquality().equals(other.modes, _this.modes)&&const DeepCollectionEquality().equals(other.tables, _this.tables)&&(identical(other.freeTable, _this.freeTable) || other.freeTable == _this.freeTable)&&(identical(other.quickRules, _this.quickRules) || other.quickRules == _this.quickRules)&&(identical(other.rankedRules, _this.rankedRules) || other.rankedRules == _this.rankedRules)&&const DeepCollectionEquality().equals(other.tournamentFees, _this.tournamentFees)&&(identical(other.freeTournaments, _this.freeTournaments) || other.freeTournaments == _this.freeTournaments)&&(identical(other.winnerPercent, _this.winnerPercent) || other.winnerPercent == _this.winnerPercent));
}


@override
int get hashCode {
  final _this = this as GameSettings;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.modes),const DeepCollectionEquality().hash(_this.tables),_this.freeTable,_this.quickRules,_this.rankedRules,const DeepCollectionEquality().hash(_this.tournamentFees),_this.freeTournaments,_this.winnerPercent);
}

@override
String toString() {
  final _this = this as GameSettings;
  return 'GameSettings(modes: ${_this.modes}, tables: ${_this.tables}, freeTable: ${_this.freeTable}, quickRules: ${_this.quickRules}, rankedRules: ${_this.rankedRules}, tournamentFees: ${_this.tournamentFees}, freeTournaments: ${_this.freeTournaments}, winnerPercent: ${_this.winnerPercent})';
}


}

/// @nodoc
abstract mixin class $GameSettingsCopyWith<$Res>  {
  factory $GameSettingsCopyWith(GameSettings value, $Res Function(GameSettings) _then) = _$GameSettingsCopyWithImpl;
@useResult
$Res call({
 Set<PlayMode> modes, List<int> tables, bool freeTable, GameRules quickRules, GameRules rankedRules, List<int> tournamentFees, bool freeTournaments, int winnerPercent
});


$GameRulesCopyWith<$Res> get quickRules;$GameRulesCopyWith<$Res> get rankedRules;

}
/// @nodoc
class _$GameSettingsCopyWithImpl<$Res>
    implements $GameSettingsCopyWith<$Res> {
  _$GameSettingsCopyWithImpl(this._self, this._then);

  final GameSettings _self;
  final $Res Function(GameSettings) _then;

/// Create a copy of GameSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? modes = null,Object? tables = null,Object? freeTable = null,Object? quickRules = null,Object? rankedRules = null,Object? tournamentFees = null,Object? freeTournaments = null,Object? winnerPercent = null,}) {
  return _then(GameSettings(
modes: null == modes ? _self.modes : modes // ignore: cast_nullable_to_non_nullable
as Set<PlayMode>,tables: null == tables ? _self.tables : tables // ignore: cast_nullable_to_non_nullable
as List<int>,freeTable: null == freeTable ? _self.freeTable : freeTable // ignore: cast_nullable_to_non_nullable
as bool,quickRules: null == quickRules ? _self.quickRules : quickRules // ignore: cast_nullable_to_non_nullable
as GameRules,rankedRules: null == rankedRules ? _self.rankedRules : rankedRules // ignore: cast_nullable_to_non_nullable
as GameRules,tournamentFees: null == tournamentFees ? _self.tournamentFees : tournamentFees // ignore: cast_nullable_to_non_nullable
as List<int>,freeTournaments: null == freeTournaments ? _self.freeTournaments : freeTournaments // ignore: cast_nullable_to_non_nullable
as bool,winnerPercent: null == winnerPercent ? _self.winnerPercent : winnerPercent // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of GameSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get quickRules {
  
  return $GameRulesCopyWith<$Res>(_self.quickRules, (value) {
    return _then(_self.copyWith(quickRules: value));
  });
}/// Create a copy of GameSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get rankedRules {
  
  return $GameRulesCopyWith<$Res>(_self.rankedRules, (value) {
    return _then(_self.copyWith(rankedRules: value));
  });
}
}


/// Adds pattern-matching-related methods to [GameSettings].
extension GameSettingsPatterns on GameSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameSettings value)  $default,){
final _that = this;
switch (_that) {
case _GameSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameSettings value)?  $default,){
final _that = this;
switch (_that) {
case _GameSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Set<PlayMode> modes,  List<int> tables,  bool freeTable,  GameRules quickRules,  GameRules rankedRules,  List<int> tournamentFees,  bool freeTournaments,  int winnerPercent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameSettings() when $default != null:
return $default(_that.modes,_that.tables,_that.freeTable,_that.quickRules,_that.rankedRules,_that.tournamentFees,_that.freeTournaments,_that.winnerPercent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Set<PlayMode> modes,  List<int> tables,  bool freeTable,  GameRules quickRules,  GameRules rankedRules,  List<int> tournamentFees,  bool freeTournaments,  int winnerPercent)  $default,) {final _that = this;
switch (_that) {
case _GameSettings():
return $default(_that.modes,_that.tables,_that.freeTable,_that.quickRules,_that.rankedRules,_that.tournamentFees,_that.freeTournaments,_that.winnerPercent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Set<PlayMode> modes,  List<int> tables,  bool freeTable,  GameRules quickRules,  GameRules rankedRules,  List<int> tournamentFees,  bool freeTournaments,  int winnerPercent)?  $default,) {final _that = this;
switch (_that) {
case _GameSettings() when $default != null:
return $default(_that.modes,_that.tables,_that.freeTable,_that.quickRules,_that.rankedRules,_that.tournamentFees,_that.freeTournaments,_that.winnerPercent);case _:
  return null;

}
}

}

/// @nodoc


class _GameSettings implements GameSettings {
  const _GameSettings({required  Set<PlayMode> modes, required  List<int> tables, required this.freeTable, required this.quickRules, required this.rankedRules, required  List<int> tournamentFees, required this.freeTournaments, required this.winnerPercent}): _modes = modes,_tables = tables,_tournamentFees = tournamentFees;
  

 final  Set<PlayMode> _modes;
@override Set<PlayMode> get modes {
  if (_modes is EqualUnmodifiableSetView) return _modes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_modes);
}

/// Stakes of the open coin tables, lowest first.
 final  List<int> _tables;
/// Stakes of the open coin tables, lowest first.
@override List<int> get tables {
  if (_tables is EqualUnmodifiableListView) return _tables;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tables);
}

/// There is a quick match table without coins.
@override final  bool freeTable;
@override final  GameRules quickRules;
@override final  GameRules rankedRules;
/// Tournament entry fees to choose from, whether free is one, and the
/// winner's share of the pot in percent.
 final  List<int> _tournamentFees;
/// Tournament entry fees to choose from, whether free is one, and the
/// winner's share of the pot in percent.
@override List<int> get tournamentFees {
  if (_tournamentFees is EqualUnmodifiableListView) return _tournamentFees;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tournamentFees);
}

@override final  bool freeTournaments;
@override final  int winnerPercent;

/// Create a copy of GameSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameSettingsCopyWith<_GameSettings> get copyWith => __$GameSettingsCopyWithImpl<_GameSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameSettings&&const DeepCollectionEquality().equals(other.modes, _modes)&&const DeepCollectionEquality().equals(other.tables, _tables)&&(identical(other.freeTable, freeTable) || other.freeTable == freeTable)&&(identical(other.quickRules, quickRules) || other.quickRules == quickRules)&&(identical(other.rankedRules, rankedRules) || other.rankedRules == rankedRules)&&const DeepCollectionEquality().equals(other.tournamentFees, _tournamentFees)&&(identical(other.freeTournaments, freeTournaments) || other.freeTournaments == freeTournaments)&&(identical(other.winnerPercent, winnerPercent) || other.winnerPercent == winnerPercent));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_modes),const DeepCollectionEquality().hash(_tables),freeTable,quickRules,rankedRules,const DeepCollectionEquality().hash(_tournamentFees),freeTournaments,winnerPercent);
}

@override
String toString() {
    return 'GameSettings(modes: $modes, tables: $tables, freeTable: $freeTable, quickRules: $quickRules, rankedRules: $rankedRules, tournamentFees: $tournamentFees, freeTournaments: $freeTournaments, winnerPercent: $winnerPercent)';
}


}

/// @nodoc
abstract mixin class _$GameSettingsCopyWith<$Res> implements $GameSettingsCopyWith<$Res> {
  factory _$GameSettingsCopyWith(_GameSettings value, $Res Function(_GameSettings) _then) = __$GameSettingsCopyWithImpl;
@override @useResult
$Res call({
 Set<PlayMode> modes, List<int> tables, bool freeTable, GameRules quickRules, GameRules rankedRules, List<int> tournamentFees, bool freeTournaments, int winnerPercent
});


@override $GameRulesCopyWith<$Res> get quickRules;@override $GameRulesCopyWith<$Res> get rankedRules;

}
/// @nodoc
class __$GameSettingsCopyWithImpl<$Res>
    implements _$GameSettingsCopyWith<$Res> {
  __$GameSettingsCopyWithImpl(this._self, this._then);

  final _GameSettings _self;
  final $Res Function(_GameSettings) _then;

/// Create a copy of GameSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? modes = null,Object? tables = null,Object? freeTable = null,Object? quickRules = null,Object? rankedRules = null,Object? tournamentFees = null,Object? freeTournaments = null,Object? winnerPercent = null,}) {
  return _then(_GameSettings(
modes: null == modes ? _self._modes : modes // ignore: cast_nullable_to_non_nullable
as Set<PlayMode>,tables: null == tables ? _self._tables : tables // ignore: cast_nullable_to_non_nullable
as List<int>,freeTable: null == freeTable ? _self.freeTable : freeTable // ignore: cast_nullable_to_non_nullable
as bool,quickRules: null == quickRules ? _self.quickRules : quickRules // ignore: cast_nullable_to_non_nullable
as GameRules,rankedRules: null == rankedRules ? _self.rankedRules : rankedRules // ignore: cast_nullable_to_non_nullable
as GameRules,tournamentFees: null == tournamentFees ? _self._tournamentFees : tournamentFees // ignore: cast_nullable_to_non_nullable
as List<int>,freeTournaments: null == freeTournaments ? _self.freeTournaments : freeTournaments // ignore: cast_nullable_to_non_nullable
as bool,winnerPercent: null == winnerPercent ? _self.winnerPercent : winnerPercent // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of GameSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get quickRules {
  
  return $GameRulesCopyWith<$Res>(_self.quickRules, (value) {
    return _then(_self.copyWith(quickRules: value));
  });
}/// Create a copy of GameSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameRulesCopyWith<$Res> get rankedRules {
  
  return $GameRulesCopyWith<$Res>(_self.rankedRules, (value) {
    return _then(_self.copyWith(rankedRules: value));
  });
}
}

/// @nodoc
mixin _$TableLook {

 int get stake; String get name; String get tagline; String get icon;/// From light to dark, as `0xAARRGGBB`.
 int get light; int get dark;
/// Create a copy of TableLook
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TableLookCopyWith<TableLook> get copyWith => _$TableLookCopyWithImpl<TableLook>(this as TableLook, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TableLook;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TableLook&&(identical(other.stake, _this.stake) || other.stake == _this.stake)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.tagline, _this.tagline) || other.tagline == _this.tagline)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.light, _this.light) || other.light == _this.light)&&(identical(other.dark, _this.dark) || other.dark == _this.dark));
}


@override
int get hashCode {
  final _this = this as TableLook;
  return Object.hash(runtimeType,_this.stake,_this.name,_this.tagline,_this.icon,_this.light,_this.dark);
}

@override
String toString() {
  final _this = this as TableLook;
  return 'TableLook(stake: ${_this.stake}, name: ${_this.name}, tagline: ${_this.tagline}, icon: ${_this.icon}, light: ${_this.light}, dark: ${_this.dark})';
}


}

/// @nodoc
abstract mixin class $TableLookCopyWith<$Res>  {
  factory $TableLookCopyWith(TableLook value, $Res Function(TableLook) _then) = _$TableLookCopyWithImpl;
@useResult
$Res call({
 int stake, String name, String tagline, String icon, int light, int dark
});




}
/// @nodoc
class _$TableLookCopyWithImpl<$Res>
    implements $TableLookCopyWith<$Res> {
  _$TableLookCopyWithImpl(this._self, this._then);

  final TableLook _self;
  final $Res Function(TableLook) _then;

/// Create a copy of TableLook
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stake = null,Object? name = null,Object? tagline = null,Object? icon = null,Object? light = null,Object? dark = null,}) {
  return _then(TableLook(
stake: null == stake ? _self.stake : stake // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,tagline: null == tagline ? _self.tagline : tagline // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,light: null == light ? _self.light : light // ignore: cast_nullable_to_non_nullable
as int,dark: null == dark ? _self.dark : dark // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TableLook].
extension TableLookPatterns on TableLook {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TableLook value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TableLook() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TableLook value)  $default,){
final _that = this;
switch (_that) {
case _TableLook():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TableLook value)?  $default,){
final _that = this;
switch (_that) {
case _TableLook() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int stake,  String name,  String tagline,  String icon,  int light,  int dark)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TableLook() when $default != null:
return $default(_that.stake,_that.name,_that.tagline,_that.icon,_that.light,_that.dark);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int stake,  String name,  String tagline,  String icon,  int light,  int dark)  $default,) {final _that = this;
switch (_that) {
case _TableLook():
return $default(_that.stake,_that.name,_that.tagline,_that.icon,_that.light,_that.dark);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int stake,  String name,  String tagline,  String icon,  int light,  int dark)?  $default,) {final _that = this;
switch (_that) {
case _TableLook() when $default != null:
return $default(_that.stake,_that.name,_that.tagline,_that.icon,_that.light,_that.dark);case _:
  return null;

}
}

}

/// @nodoc


class _TableLook implements TableLook {
  const _TableLook({required this.stake, required this.name, required this.tagline, required this.icon, required this.light, required this.dark});
  

@override final  int stake;
@override final  String name;
@override final  String tagline;
@override final  String icon;
/// From light to dark, as `0xAARRGGBB`.
@override final  int light;
@override final  int dark;

/// Create a copy of TableLook
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TableLookCopyWith<_TableLook> get copyWith => __$TableLookCopyWithImpl<_TableLook>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TableLook&&(identical(other.stake, stake) || other.stake == stake)&&(identical(other.name, name) || other.name == name)&&(identical(other.tagline, tagline) || other.tagline == tagline)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.light, light) || other.light == light)&&(identical(other.dark, dark) || other.dark == dark));
}


@override
int get hashCode {
    return Object.hash(runtimeType,stake,name,tagline,icon,light,dark);
}

@override
String toString() {
    return 'TableLook(stake: $stake, name: $name, tagline: $tagline, icon: $icon, light: $light, dark: $dark)';
}


}

/// @nodoc
abstract mixin class _$TableLookCopyWith<$Res> implements $TableLookCopyWith<$Res> {
  factory _$TableLookCopyWith(_TableLook value, $Res Function(_TableLook) _then) = __$TableLookCopyWithImpl;
@override @useResult
$Res call({
 int stake, String name, String tagline, String icon, int light, int dark
});




}
/// @nodoc
class __$TableLookCopyWithImpl<$Res>
    implements _$TableLookCopyWith<$Res> {
  __$TableLookCopyWithImpl(this._self, this._then);

  final _TableLook _self;
  final $Res Function(_TableLook) _then;

/// Create a copy of TableLook
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stake = null,Object? name = null,Object? tagline = null,Object? icon = null,Object? light = null,Object? dark = null,}) {
  return _then(_TableLook(
stake: null == stake ? _self.stake : stake // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,tagline: null == tagline ? _self.tagline : tagline // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,light: null == light ? _self.light : light // ignore: cast_nullable_to_non_nullable
as int,dark: null == dark ? _self.dark : dark // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
