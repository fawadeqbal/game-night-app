// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'room_channel.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RoomUpdate {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomUpdate);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoomUpdate()';
}


}

/// @nodoc
class $RoomUpdateCopyWith<$Res>  {
$RoomUpdateCopyWith(RoomUpdate _, $Res Function(RoomUpdate) __);
}


/// Adds pattern-matching-related methods to [RoomUpdate].
extension RoomUpdatePatterns on RoomUpdate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RoomChanged value)?  changed,TResult Function( RoomHappened value)?  happened,TResult Function( RoomSaid value)?  said,TResult Function( RoomSignalled value)?  signalled,TResult Function( RoomWatchersChanged value)?  watchers,TResult Function( RoomUnreachable value)?  unreachable,TResult Function( RoomGone value)?  gone,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RoomChanged() when changed != null:
return changed(_that);case RoomHappened() when happened != null:
return happened(_that);case RoomSaid() when said != null:
return said(_that);case RoomSignalled() when signalled != null:
return signalled(_that);case RoomWatchersChanged() when watchers != null:
return watchers(_that);case RoomUnreachable() when unreachable != null:
return unreachable(_that);case RoomGone() when gone != null:
return gone(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RoomChanged value)  changed,required TResult Function( RoomHappened value)  happened,required TResult Function( RoomSaid value)  said,required TResult Function( RoomSignalled value)  signalled,required TResult Function( RoomWatchersChanged value)  watchers,required TResult Function( RoomUnreachable value)  unreachable,required TResult Function( RoomGone value)  gone,}){
final _that = this;
switch (_that) {
case RoomChanged():
return changed(_that);case RoomHappened():
return happened(_that);case RoomSaid():
return said(_that);case RoomSignalled():
return signalled(_that);case RoomWatchersChanged():
return watchers(_that);case RoomUnreachable():
return unreachable(_that);case RoomGone():
return gone(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RoomChanged value)?  changed,TResult? Function( RoomHappened value)?  happened,TResult? Function( RoomSaid value)?  said,TResult? Function( RoomSignalled value)?  signalled,TResult? Function( RoomWatchersChanged value)?  watchers,TResult? Function( RoomUnreachable value)?  unreachable,TResult? Function( RoomGone value)?  gone,}){
final _that = this;
switch (_that) {
case RoomChanged() when changed != null:
return changed(_that);case RoomHappened() when happened != null:
return happened(_that);case RoomSaid() when said != null:
return said(_that);case RoomSignalled() when signalled != null:
return signalled(_that);case RoomWatchersChanged() when watchers != null:
return watchers(_that);case RoomUnreachable() when unreachable != null:
return unreachable(_that);case RoomGone() when gone != null:
return gone(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( RoomSnapshot snapshot)?  changed,TResult Function( RoomEvent event)?  happened,TResult Function( RoomMessage message,  bool old)?  said,TResult Function( RoomSignal signal)?  signalled,TResult Function( List<RoomWatcher> watchers)?  watchers,TResult Function( Failure failure)?  unreachable,TResult Function()?  gone,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RoomChanged() when changed != null:
return changed(_that.snapshot);case RoomHappened() when happened != null:
return happened(_that.event);case RoomSaid() when said != null:
return said(_that.message,_that.old);case RoomSignalled() when signalled != null:
return signalled(_that.signal);case RoomWatchersChanged() when watchers != null:
return watchers(_that.watchers);case RoomUnreachable() when unreachable != null:
return unreachable(_that.failure);case RoomGone() when gone != null:
return gone();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( RoomSnapshot snapshot)  changed,required TResult Function( RoomEvent event)  happened,required TResult Function( RoomMessage message,  bool old)  said,required TResult Function( RoomSignal signal)  signalled,required TResult Function( List<RoomWatcher> watchers)  watchers,required TResult Function( Failure failure)  unreachable,required TResult Function()  gone,}) {final _that = this;
switch (_that) {
case RoomChanged():
return changed(_that.snapshot);case RoomHappened():
return happened(_that.event);case RoomSaid():
return said(_that.message,_that.old);case RoomSignalled():
return signalled(_that.signal);case RoomWatchersChanged():
return watchers(_that.watchers);case RoomUnreachable():
return unreachable(_that.failure);case RoomGone():
return gone();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( RoomSnapshot snapshot)?  changed,TResult? Function( RoomEvent event)?  happened,TResult? Function( RoomMessage message,  bool old)?  said,TResult? Function( RoomSignal signal)?  signalled,TResult? Function( List<RoomWatcher> watchers)?  watchers,TResult? Function( Failure failure)?  unreachable,TResult? Function()?  gone,}) {final _that = this;
switch (_that) {
case RoomChanged() when changed != null:
return changed(_that.snapshot);case RoomHappened() when happened != null:
return happened(_that.event);case RoomSaid() when said != null:
return said(_that.message,_that.old);case RoomSignalled() when signalled != null:
return signalled(_that.signal);case RoomWatchersChanged() when watchers != null:
return watchers(_that.watchers);case RoomUnreachable() when unreachable != null:
return unreachable(_that.failure);case RoomGone() when gone != null:
return gone();case _:
  return null;

}
}

}

/// @nodoc


class RoomChanged implements RoomUpdate {
  const RoomChanged(this.snapshot);
  

 final  RoomSnapshot snapshot;

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomChangedCopyWith<RoomChanged> get copyWith => _$RoomChangedCopyWithImpl<RoomChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomChanged&&(identical(other.snapshot, snapshot) || other.snapshot == snapshot));
}


@override
int get hashCode {
    return Object.hash(runtimeType,snapshot);
}

@override
String toString() {
    return 'RoomUpdate.changed(snapshot: $snapshot)';
}


}

/// @nodoc
abstract mixin class $RoomChangedCopyWith<$Res> implements $RoomUpdateCopyWith<$Res> {
  factory $RoomChangedCopyWith(RoomChanged value, $Res Function(RoomChanged) _then) = _$RoomChangedCopyWithImpl;
@useResult
$Res call({
 RoomSnapshot snapshot
});


$RoomSnapshotCopyWith<$Res> get snapshot;

}
/// @nodoc
class _$RoomChangedCopyWithImpl<$Res>
    implements $RoomChangedCopyWith<$Res> {
  _$RoomChangedCopyWithImpl(this._self, this._then);

  final RoomChanged _self;
  final $Res Function(RoomChanged) _then;

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? snapshot = null,}) {
  return _then(RoomChanged(
null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as RoomSnapshot,
  ));
}

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoomSnapshotCopyWith<$Res> get snapshot {
  
  return $RoomSnapshotCopyWith<$Res>(_self.snapshot, (value) {
    return _then(_self.copyWith(snapshot: value));
  });
}
}

/// @nodoc


class RoomHappened implements RoomUpdate {
  const RoomHappened(this.event);
  

 final  RoomEvent event;

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomHappenedCopyWith<RoomHappened> get copyWith => _$RoomHappenedCopyWithImpl<RoomHappened>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomHappened&&(identical(other.event, event) || other.event == event));
}


@override
int get hashCode {
    return Object.hash(runtimeType,event);
}

@override
String toString() {
    return 'RoomUpdate.happened(event: $event)';
}


}

/// @nodoc
abstract mixin class $RoomHappenedCopyWith<$Res> implements $RoomUpdateCopyWith<$Res> {
  factory $RoomHappenedCopyWith(RoomHappened value, $Res Function(RoomHappened) _then) = _$RoomHappenedCopyWithImpl;
@useResult
$Res call({
 RoomEvent event
});


$RoomEventCopyWith<$Res> get event;

}
/// @nodoc
class _$RoomHappenedCopyWithImpl<$Res>
    implements $RoomHappenedCopyWith<$Res> {
  _$RoomHappenedCopyWithImpl(this._self, this._then);

  final RoomHappened _self;
  final $Res Function(RoomHappened) _then;

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? event = null,}) {
  return _then(RoomHappened(
null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as RoomEvent,
  ));
}

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoomEventCopyWith<$Res> get event {
  
  return $RoomEventCopyWith<$Res>(_self.event, (value) {
    return _then(_self.copyWith(event: value));
  });
}
}

/// @nodoc


class RoomSaid implements RoomUpdate {
  const RoomSaid(this.message, {required this.old});
  

 final  RoomMessage message;
 final  bool old;

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomSaidCopyWith<RoomSaid> get copyWith => _$RoomSaidCopyWithImpl<RoomSaid>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomSaid&&(identical(other.message, message) || other.message == message)&&(identical(other.old, old) || other.old == old));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message,old);
}

@override
String toString() {
    return 'RoomUpdate.said(message: $message, old: $old)';
}


}

/// @nodoc
abstract mixin class $RoomSaidCopyWith<$Res> implements $RoomUpdateCopyWith<$Res> {
  factory $RoomSaidCopyWith(RoomSaid value, $Res Function(RoomSaid) _then) = _$RoomSaidCopyWithImpl;
@useResult
$Res call({
 RoomMessage message, bool old
});


$RoomMessageCopyWith<$Res> get message;

}
/// @nodoc
class _$RoomSaidCopyWithImpl<$Res>
    implements $RoomSaidCopyWith<$Res> {
  _$RoomSaidCopyWithImpl(this._self, this._then);

  final RoomSaid _self;
  final $Res Function(RoomSaid) _then;

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,Object? old = null,}) {
  return _then(RoomSaid(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as RoomMessage,old: null == old ? _self.old : old // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoomMessageCopyWith<$Res> get message {
  
  return $RoomMessageCopyWith<$Res>(_self.message, (value) {
    return _then(_self.copyWith(message: value));
  });
}
}

/// @nodoc


class RoomSignalled implements RoomUpdate {
  const RoomSignalled(this.signal);
  

 final  RoomSignal signal;

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomSignalledCopyWith<RoomSignalled> get copyWith => _$RoomSignalledCopyWithImpl<RoomSignalled>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomSignalled&&(identical(other.signal, signal) || other.signal == signal));
}


@override
int get hashCode {
    return Object.hash(runtimeType,signal);
}

@override
String toString() {
    return 'RoomUpdate.signalled(signal: $signal)';
}


}

/// @nodoc
abstract mixin class $RoomSignalledCopyWith<$Res> implements $RoomUpdateCopyWith<$Res> {
  factory $RoomSignalledCopyWith(RoomSignalled value, $Res Function(RoomSignalled) _then) = _$RoomSignalledCopyWithImpl;
@useResult
$Res call({
 RoomSignal signal
});


$RoomSignalCopyWith<$Res> get signal;

}
/// @nodoc
class _$RoomSignalledCopyWithImpl<$Res>
    implements $RoomSignalledCopyWith<$Res> {
  _$RoomSignalledCopyWithImpl(this._self, this._then);

  final RoomSignalled _self;
  final $Res Function(RoomSignalled) _then;

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? signal = null,}) {
  return _then(RoomSignalled(
null == signal ? _self.signal : signal // ignore: cast_nullable_to_non_nullable
as RoomSignal,
  ));
}

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoomSignalCopyWith<$Res> get signal {
  
  return $RoomSignalCopyWith<$Res>(_self.signal, (value) {
    return _then(_self.copyWith(signal: value));
  });
}
}

/// @nodoc


class RoomWatchersChanged implements RoomUpdate {
  const RoomWatchersChanged( List<RoomWatcher> watchers): _watchers = watchers;
  

 final  List<RoomWatcher> _watchers;
 List<RoomWatcher> get watchers {
  if (_watchers is EqualUnmodifiableListView) return _watchers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_watchers);
}


/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomWatchersChangedCopyWith<RoomWatchersChanged> get copyWith => _$RoomWatchersChangedCopyWithImpl<RoomWatchersChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomWatchersChanged&&const DeepCollectionEquality().equals(other.watchers, _watchers));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_watchers));
}

@override
String toString() {
    return 'RoomUpdate.watchers(watchers: $watchers)';
}


}

/// @nodoc
abstract mixin class $RoomWatchersChangedCopyWith<$Res> implements $RoomUpdateCopyWith<$Res> {
  factory $RoomWatchersChangedCopyWith(RoomWatchersChanged value, $Res Function(RoomWatchersChanged) _then) = _$RoomWatchersChangedCopyWithImpl;
@useResult
$Res call({
 List<RoomWatcher> watchers
});




}
/// @nodoc
class _$RoomWatchersChangedCopyWithImpl<$Res>
    implements $RoomWatchersChangedCopyWith<$Res> {
  _$RoomWatchersChangedCopyWithImpl(this._self, this._then);

  final RoomWatchersChanged _self;
  final $Res Function(RoomWatchersChanged) _then;

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? watchers = null,}) {
  return _then(RoomWatchersChanged(
null == watchers ? _self._watchers : watchers // ignore: cast_nullable_to_non_nullable
as List<RoomWatcher>,
  ));
}


}

/// @nodoc


class RoomUnreachable implements RoomUpdate {
  const RoomUnreachable(this.failure);
  

 final  Failure failure;

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomUnreachableCopyWith<RoomUnreachable> get copyWith => _$RoomUnreachableCopyWithImpl<RoomUnreachable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomUnreachable&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'RoomUpdate.unreachable(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $RoomUnreachableCopyWith<$Res> implements $RoomUpdateCopyWith<$Res> {
  factory $RoomUnreachableCopyWith(RoomUnreachable value, $Res Function(RoomUnreachable) _then) = _$RoomUnreachableCopyWithImpl;
@useResult
$Res call({
 Failure failure
});




}
/// @nodoc
class _$RoomUnreachableCopyWithImpl<$Res>
    implements $RoomUnreachableCopyWith<$Res> {
  _$RoomUnreachableCopyWithImpl(this._self, this._then);

  final RoomUnreachable _self;
  final $Res Function(RoomUnreachable) _then;

/// Create a copy of RoomUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(RoomUnreachable(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}


}

/// @nodoc


class RoomGone implements RoomUpdate {
  const RoomGone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomGone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoomUpdate.gone()';
}


}




/// @nodoc
mixin _$RoomSignal {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomSignal);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoomSignal()';
}


}

/// @nodoc
class $RoomSignalCopyWith<$Res>  {
$RoomSignalCopyWith(RoomSignal _, $Res Function(RoomSignal) __);
}


/// Adds pattern-matching-related methods to [RoomSignal].
extension RoomSignalPatterns on RoomSignal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RollingSignal value)?  rolling,TResult Function( AimSignal value)?  aim,TResult Function( EmoteSignal value)?  emote,TResult Function( CheerSignal value)?  cheer,TResult Function( VoiceSignal value)?  voice,TResult Function( ClosedSignal value)?  closed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RollingSignal() when rolling != null:
return rolling(_that);case AimSignal() when aim != null:
return aim(_that);case EmoteSignal() when emote != null:
return emote(_that);case CheerSignal() when cheer != null:
return cheer(_that);case VoiceSignal() when voice != null:
return voice(_that);case ClosedSignal() when closed != null:
return closed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RollingSignal value)  rolling,required TResult Function( AimSignal value)  aim,required TResult Function( EmoteSignal value)  emote,required TResult Function( CheerSignal value)  cheer,required TResult Function( VoiceSignal value)  voice,required TResult Function( ClosedSignal value)  closed,}){
final _that = this;
switch (_that) {
case RollingSignal():
return rolling(_that);case AimSignal():
return aim(_that);case EmoteSignal():
return emote(_that);case CheerSignal():
return cheer(_that);case VoiceSignal():
return voice(_that);case ClosedSignal():
return closed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RollingSignal value)?  rolling,TResult? Function( AimSignal value)?  aim,TResult? Function( EmoteSignal value)?  emote,TResult? Function( CheerSignal value)?  cheer,TResult? Function( VoiceSignal value)?  voice,TResult? Function( ClosedSignal value)?  closed,}){
final _that = this;
switch (_that) {
case RollingSignal() when rolling != null:
return rolling(_that);case AimSignal() when aim != null:
return aim(_that);case EmoteSignal() when emote != null:
return emote(_that);case CheerSignal() when cheer != null:
return cheer(_that);case VoiceSignal() when voice != null:
return voice(_that);case ClosedSignal() when closed != null:
return closed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int seat,  String userId)?  rolling,TResult Function( Map<String, Object?> aim)?  aim,TResult Function( String emoteId,  String userId,  String name)?  emote,TResult Function( String emoji,  String name)?  cheer,TResult Function( Map<String, Object?> data)?  voice,TResult Function()?  closed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RollingSignal() when rolling != null:
return rolling(_that.seat,_that.userId);case AimSignal() when aim != null:
return aim(_that.aim);case EmoteSignal() when emote != null:
return emote(_that.emoteId,_that.userId,_that.name);case CheerSignal() when cheer != null:
return cheer(_that.emoji,_that.name);case VoiceSignal() when voice != null:
return voice(_that.data);case ClosedSignal() when closed != null:
return closed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int seat,  String userId)  rolling,required TResult Function( Map<String, Object?> aim)  aim,required TResult Function( String emoteId,  String userId,  String name)  emote,required TResult Function( String emoji,  String name)  cheer,required TResult Function( Map<String, Object?> data)  voice,required TResult Function()  closed,}) {final _that = this;
switch (_that) {
case RollingSignal():
return rolling(_that.seat,_that.userId);case AimSignal():
return aim(_that.aim);case EmoteSignal():
return emote(_that.emoteId,_that.userId,_that.name);case CheerSignal():
return cheer(_that.emoji,_that.name);case VoiceSignal():
return voice(_that.data);case ClosedSignal():
return closed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int seat,  String userId)?  rolling,TResult? Function( Map<String, Object?> aim)?  aim,TResult? Function( String emoteId,  String userId,  String name)?  emote,TResult? Function( String emoji,  String name)?  cheer,TResult? Function( Map<String, Object?> data)?  voice,TResult? Function()?  closed,}) {final _that = this;
switch (_that) {
case RollingSignal() when rolling != null:
return rolling(_that.seat,_that.userId);case AimSignal() when aim != null:
return aim(_that.aim);case EmoteSignal() when emote != null:
return emote(_that.emoteId,_that.userId,_that.name);case CheerSignal() when cheer != null:
return cheer(_that.emoji,_that.name);case VoiceSignal() when voice != null:
return voice(_that.data);case ClosedSignal() when closed != null:
return closed();case _:
  return null;

}
}

}

/// @nodoc


class RollingSignal implements RoomSignal {
  const RollingSignal({required this.seat, required this.userId});
  

 final  int seat;
 final  String userId;

/// Create a copy of RoomSignal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RollingSignalCopyWith<RollingSignal> get copyWith => _$RollingSignalCopyWithImpl<RollingSignal>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RollingSignal&&(identical(other.seat, seat) || other.seat == seat)&&(identical(other.userId, userId) || other.userId == userId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,seat,userId);
}

@override
String toString() {
    return 'RoomSignal.rolling(seat: $seat, userId: $userId)';
}


}

/// @nodoc
abstract mixin class $RollingSignalCopyWith<$Res> implements $RoomSignalCopyWith<$Res> {
  factory $RollingSignalCopyWith(RollingSignal value, $Res Function(RollingSignal) _then) = _$RollingSignalCopyWithImpl;
@useResult
$Res call({
 int seat, String userId
});




}
/// @nodoc
class _$RollingSignalCopyWithImpl<$Res>
    implements $RollingSignalCopyWith<$Res> {
  _$RollingSignalCopyWithImpl(this._self, this._then);

  final RollingSignal _self;
  final $Res Function(RollingSignal) _then;

/// Create a copy of RoomSignal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? seat = null,Object? userId = null,}) {
  return _then(RollingSignal(
seat: null == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AimSignal implements RoomSignal {
  const AimSignal( Map<String, Object?> aim): _aim = aim;
  

 final  Map<String, Object?> _aim;
 Map<String, Object?> get aim {
  if (_aim is EqualUnmodifiableMapView) return _aim;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_aim);
}


/// Create a copy of RoomSignal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AimSignalCopyWith<AimSignal> get copyWith => _$AimSignalCopyWithImpl<AimSignal>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AimSignal&&const DeepCollectionEquality().equals(other.aim, _aim));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_aim));
}

@override
String toString() {
    return 'RoomSignal.aim(aim: $aim)';
}


}

/// @nodoc
abstract mixin class $AimSignalCopyWith<$Res> implements $RoomSignalCopyWith<$Res> {
  factory $AimSignalCopyWith(AimSignal value, $Res Function(AimSignal) _then) = _$AimSignalCopyWithImpl;
@useResult
$Res call({
 Map<String, Object?> aim
});




}
/// @nodoc
class _$AimSignalCopyWithImpl<$Res>
    implements $AimSignalCopyWith<$Res> {
  _$AimSignalCopyWithImpl(this._self, this._then);

  final AimSignal _self;
  final $Res Function(AimSignal) _then;

/// Create a copy of RoomSignal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? aim = null,}) {
  return _then(AimSignal(
null == aim ? _self._aim : aim // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}


}

/// @nodoc


class EmoteSignal implements RoomSignal {
  const EmoteSignal({required this.emoteId, required this.userId, required this.name});
  

 final  String emoteId;
 final  String userId;
 final  String name;

/// Create a copy of RoomSignal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EmoteSignalCopyWith<EmoteSignal> get copyWith => _$EmoteSignalCopyWithImpl<EmoteSignal>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EmoteSignal&&(identical(other.emoteId, emoteId) || other.emoteId == emoteId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,emoteId,userId,name);
}

@override
String toString() {
    return 'RoomSignal.emote(emoteId: $emoteId, userId: $userId, name: $name)';
}


}

/// @nodoc
abstract mixin class $EmoteSignalCopyWith<$Res> implements $RoomSignalCopyWith<$Res> {
  factory $EmoteSignalCopyWith(EmoteSignal value, $Res Function(EmoteSignal) _then) = _$EmoteSignalCopyWithImpl;
@useResult
$Res call({
 String emoteId, String userId, String name
});




}
/// @nodoc
class _$EmoteSignalCopyWithImpl<$Res>
    implements $EmoteSignalCopyWith<$Res> {
  _$EmoteSignalCopyWithImpl(this._self, this._then);

  final EmoteSignal _self;
  final $Res Function(EmoteSignal) _then;

/// Create a copy of RoomSignal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? emoteId = null,Object? userId = null,Object? name = null,}) {
  return _then(EmoteSignal(
emoteId: null == emoteId ? _self.emoteId : emoteId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CheerSignal implements RoomSignal {
  const CheerSignal({required this.emoji, required this.name});
  

 final  String emoji;
 final  String name;

/// Create a copy of RoomSignal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheerSignalCopyWith<CheerSignal> get copyWith => _$CheerSignalCopyWithImpl<CheerSignal>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheerSignal&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,emoji,name);
}

@override
String toString() {
    return 'RoomSignal.cheer(emoji: $emoji, name: $name)';
}


}

/// @nodoc
abstract mixin class $CheerSignalCopyWith<$Res> implements $RoomSignalCopyWith<$Res> {
  factory $CheerSignalCopyWith(CheerSignal value, $Res Function(CheerSignal) _then) = _$CheerSignalCopyWithImpl;
@useResult
$Res call({
 String emoji, String name
});




}
/// @nodoc
class _$CheerSignalCopyWithImpl<$Res>
    implements $CheerSignalCopyWith<$Res> {
  _$CheerSignalCopyWithImpl(this._self, this._then);

  final CheerSignal _self;
  final $Res Function(CheerSignal) _then;

/// Create a copy of RoomSignal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? emoji = null,Object? name = null,}) {
  return _then(CheerSignal(
emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class VoiceSignal implements RoomSignal {
  const VoiceSignal( Map<String, Object?> data): _data = data;
  

 final  Map<String, Object?> _data;
 Map<String, Object?> get data {
  if (_data is EqualUnmodifiableMapView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_data);
}


/// Create a copy of RoomSignal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceSignalCopyWith<VoiceSignal> get copyWith => _$VoiceSignalCopyWithImpl<VoiceSignal>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceSignal&&const DeepCollectionEquality().equals(other.data, _data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'RoomSignal.voice(data: $data)';
}


}

/// @nodoc
abstract mixin class $VoiceSignalCopyWith<$Res> implements $RoomSignalCopyWith<$Res> {
  factory $VoiceSignalCopyWith(VoiceSignal value, $Res Function(VoiceSignal) _then) = _$VoiceSignalCopyWithImpl;
@useResult
$Res call({
 Map<String, Object?> data
});




}
/// @nodoc
class _$VoiceSignalCopyWithImpl<$Res>
    implements $VoiceSignalCopyWith<$Res> {
  _$VoiceSignalCopyWithImpl(this._self, this._then);

  final VoiceSignal _self;
  final $Res Function(VoiceSignal) _then;

/// Create a copy of RoomSignal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(VoiceSignal(
null == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}


}

/// @nodoc


class ClosedSignal implements RoomSignal {
  const ClosedSignal();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ClosedSignal);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoomSignal.closed()';
}


}




/// @nodoc
mixin _$RoomMessage {

 int get id; String get userId; String get name; RoomMessageKind get kind;/// The text, the emoji, or the sticker's id.
 String get body; DateTime get at;
/// Create a copy of RoomMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomMessageCopyWith<RoomMessage> get copyWith => _$RoomMessageCopyWithImpl<RoomMessage>(this as RoomMessage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoomMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomMessage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.at, _this.at) || other.at == _this.at));
}


@override
int get hashCode {
  final _this = this as RoomMessage;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.name,_this.kind,_this.body,_this.at);
}

@override
String toString() {
  final _this = this as RoomMessage;
  return 'RoomMessage(id: ${_this.id}, userId: ${_this.userId}, name: ${_this.name}, kind: ${_this.kind}, body: ${_this.body}, at: ${_this.at})';
}


}

/// @nodoc
abstract mixin class $RoomMessageCopyWith<$Res>  {
  factory $RoomMessageCopyWith(RoomMessage value, $Res Function(RoomMessage) _then) = _$RoomMessageCopyWithImpl;
@useResult
$Res call({
 int id, String userId, String name, RoomMessageKind kind, String body, DateTime at
});




}
/// @nodoc
class _$RoomMessageCopyWithImpl<$Res>
    implements $RoomMessageCopyWith<$Res> {
  _$RoomMessageCopyWithImpl(this._self, this._then);

  final RoomMessage _self;
  final $Res Function(RoomMessage) _then;

/// Create a copy of RoomMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? name = null,Object? kind = null,Object? body = null,Object? at = null,}) {
  return _then(RoomMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoomMessageKind,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [RoomMessage].
extension RoomMessagePatterns on RoomMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomMessage value)  $default,){
final _that = this;
switch (_that) {
case _RoomMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomMessage value)?  $default,){
final _that = this;
switch (_that) {
case _RoomMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String userId,  String name,  RoomMessageKind kind,  String body,  DateTime at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomMessage() when $default != null:
return $default(_that.id,_that.userId,_that.name,_that.kind,_that.body,_that.at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String userId,  String name,  RoomMessageKind kind,  String body,  DateTime at)  $default,) {final _that = this;
switch (_that) {
case _RoomMessage():
return $default(_that.id,_that.userId,_that.name,_that.kind,_that.body,_that.at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String userId,  String name,  RoomMessageKind kind,  String body,  DateTime at)?  $default,) {final _that = this;
switch (_that) {
case _RoomMessage() when $default != null:
return $default(_that.id,_that.userId,_that.name,_that.kind,_that.body,_that.at);case _:
  return null;

}
}

}

/// @nodoc


class _RoomMessage implements RoomMessage {
  const _RoomMessage({required this.id, required this.userId, required this.name, required this.kind, required this.body, required this.at});
  

@override final  int id;
@override final  String userId;
@override final  String name;
@override final  RoomMessageKind kind;
/// The text, the emoji, or the sticker's id.
@override final  String body;
@override final  DateTime at;

/// Create a copy of RoomMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomMessageCopyWith<_RoomMessage> get copyWith => __$RoomMessageCopyWithImpl<_RoomMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.body, body) || other.body == body)&&(identical(other.at, at) || other.at == at));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,name,kind,body,at);
}

@override
String toString() {
    return 'RoomMessage(id: $id, userId: $userId, name: $name, kind: $kind, body: $body, at: $at)';
}


}

/// @nodoc
abstract mixin class _$RoomMessageCopyWith<$Res> implements $RoomMessageCopyWith<$Res> {
  factory _$RoomMessageCopyWith(_RoomMessage value, $Res Function(_RoomMessage) _then) = __$RoomMessageCopyWithImpl;
@override @useResult
$Res call({
 int id, String userId, String name, RoomMessageKind kind, String body, DateTime at
});




}
/// @nodoc
class __$RoomMessageCopyWithImpl<$Res>
    implements _$RoomMessageCopyWith<$Res> {
  __$RoomMessageCopyWithImpl(this._self, this._then);

  final _RoomMessage _self;
  final $Res Function(_RoomMessage) _then;

/// Create a copy of RoomMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? name = null,Object? kind = null,Object? body = null,Object? at = null,}) {
  return _then(_RoomMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoomMessageKind,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$RoomWatcher {

 String get userId; String get name;
/// Create a copy of RoomWatcher
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomWatcherCopyWith<RoomWatcher> get copyWith => _$RoomWatcherCopyWithImpl<RoomWatcher>(this as RoomWatcher, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoomWatcher;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomWatcher&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name));
}


@override
int get hashCode {
  final _this = this as RoomWatcher;
  return Object.hash(runtimeType,_this.userId,_this.name);
}

@override
String toString() {
  final _this = this as RoomWatcher;
  return 'RoomWatcher(userId: ${_this.userId}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $RoomWatcherCopyWith<$Res>  {
  factory $RoomWatcherCopyWith(RoomWatcher value, $Res Function(RoomWatcher) _then) = _$RoomWatcherCopyWithImpl;
@useResult
$Res call({
 String userId, String name
});




}
/// @nodoc
class _$RoomWatcherCopyWithImpl<$Res>
    implements $RoomWatcherCopyWith<$Res> {
  _$RoomWatcherCopyWithImpl(this._self, this._then);

  final RoomWatcher _self;
  final $Res Function(RoomWatcher) _then;

/// Create a copy of RoomWatcher
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? name = null,}) {
  return _then(RoomWatcher(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RoomWatcher].
extension RoomWatcherPatterns on RoomWatcher {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomWatcher value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomWatcher() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomWatcher value)  $default,){
final _that = this;
switch (_that) {
case _RoomWatcher():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomWatcher value)?  $default,){
final _that = this;
switch (_that) {
case _RoomWatcher() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomWatcher() when $default != null:
return $default(_that.userId,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String name)  $default,) {final _that = this;
switch (_that) {
case _RoomWatcher():
return $default(_that.userId,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String name)?  $default,) {final _that = this;
switch (_that) {
case _RoomWatcher() when $default != null:
return $default(_that.userId,_that.name);case _:
  return null;

}
}

}

/// @nodoc


class _RoomWatcher implements RoomWatcher {
  const _RoomWatcher({required this.userId, required this.name});
  

@override final  String userId;
@override final  String name;

/// Create a copy of RoomWatcher
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomWatcherCopyWith<_RoomWatcher> get copyWith => __$RoomWatcherCopyWithImpl<_RoomWatcher>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomWatcher&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,name);
}

@override
String toString() {
    return 'RoomWatcher(userId: $userId, name: $name)';
}


}

/// @nodoc
abstract mixin class _$RoomWatcherCopyWith<$Res> implements $RoomWatcherCopyWith<$Res> {
  factory _$RoomWatcherCopyWith(_RoomWatcher value, $Res Function(_RoomWatcher) _then) = __$RoomWatcherCopyWithImpl;
@override @useResult
$Res call({
 String userId, String name
});




}
/// @nodoc
class __$RoomWatcherCopyWithImpl<$Res>
    implements _$RoomWatcherCopyWith<$Res> {
  __$RoomWatcherCopyWithImpl(this._self, this._then);

  final _RoomWatcher _self;
  final $Res Function(_RoomWatcher) _then;

/// Create a copy of RoomWatcher
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? name = null,}) {
  return _then(_RoomWatcher(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
