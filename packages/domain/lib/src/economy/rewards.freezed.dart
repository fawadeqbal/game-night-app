// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rewards.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Stash {

 List<StashItem> get waiting;/// Finished activities whose reward hasn't been taken.
 List<Activity> get activities;/// Collected lately, newest first.
 List<StashItem> get recent;
/// Create a copy of Stash
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StashCopyWith<Stash> get copyWith => _$StashCopyWithImpl<Stash>(this as Stash, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Stash;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Stash&&const DeepCollectionEquality().equals(other.waiting, _this.waiting)&&const DeepCollectionEquality().equals(other.activities, _this.activities)&&const DeepCollectionEquality().equals(other.recent, _this.recent));
}


@override
int get hashCode {
  final _this = this as Stash;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.waiting),const DeepCollectionEquality().hash(_this.activities),const DeepCollectionEquality().hash(_this.recent));
}

@override
String toString() {
  final _this = this as Stash;
  return 'Stash(waiting: ${_this.waiting}, activities: ${_this.activities}, recent: ${_this.recent})';
}


}

/// @nodoc
abstract mixin class $StashCopyWith<$Res>  {
  factory $StashCopyWith(Stash value, $Res Function(Stash) _then) = _$StashCopyWithImpl;
@useResult
$Res call({
 List<StashItem> waiting, List<Activity> activities, List<StashItem> recent
});




}
/// @nodoc
class _$StashCopyWithImpl<$Res>
    implements $StashCopyWith<$Res> {
  _$StashCopyWithImpl(this._self, this._then);

  final Stash _self;
  final $Res Function(Stash) _then;

/// Create a copy of Stash
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? waiting = null,Object? activities = null,Object? recent = null,}) {
  return _then(Stash(
waiting: null == waiting ? _self.waiting : waiting // ignore: cast_nullable_to_non_nullable
as List<StashItem>,activities: null == activities ? _self.activities : activities // ignore: cast_nullable_to_non_nullable
as List<Activity>,recent: null == recent ? _self.recent : recent // ignore: cast_nullable_to_non_nullable
as List<StashItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [Stash].
extension StashPatterns on Stash {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Stash value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Stash() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Stash value)  $default,){
final _that = this;
switch (_that) {
case _Stash():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Stash value)?  $default,){
final _that = this;
switch (_that) {
case _Stash() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<StashItem> waiting,  List<Activity> activities,  List<StashItem> recent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Stash() when $default != null:
return $default(_that.waiting,_that.activities,_that.recent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<StashItem> waiting,  List<Activity> activities,  List<StashItem> recent)  $default,) {final _that = this;
switch (_that) {
case _Stash():
return $default(_that.waiting,_that.activities,_that.recent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<StashItem> waiting,  List<Activity> activities,  List<StashItem> recent)?  $default,) {final _that = this;
switch (_that) {
case _Stash() when $default != null:
return $default(_that.waiting,_that.activities,_that.recent);case _:
  return null;

}
}

}

/// @nodoc


class _Stash extends Stash {
  const _Stash({required  List<StashItem> waiting, required  List<Activity> activities, required  List<StashItem> recent}): _waiting = waiting,_activities = activities,_recent = recent,super._();
  

 final  List<StashItem> _waiting;
@override List<StashItem> get waiting {
  if (_waiting is EqualUnmodifiableListView) return _waiting;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_waiting);
}

/// Finished activities whose reward hasn't been taken.
 final  List<Activity> _activities;
/// Finished activities whose reward hasn't been taken.
@override List<Activity> get activities {
  if (_activities is EqualUnmodifiableListView) return _activities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activities);
}

/// Collected lately, newest first.
 final  List<StashItem> _recent;
/// Collected lately, newest first.
@override List<StashItem> get recent {
  if (_recent is EqualUnmodifiableListView) return _recent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recent);
}


/// Create a copy of Stash
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StashCopyWith<_Stash> get copyWith => __$StashCopyWithImpl<_Stash>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Stash&&const DeepCollectionEquality().equals(other.waiting, _waiting)&&const DeepCollectionEquality().equals(other.activities, _activities)&&const DeepCollectionEquality().equals(other.recent, _recent));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_waiting),const DeepCollectionEquality().hash(_activities),const DeepCollectionEquality().hash(_recent));
}

@override
String toString() {
    return 'Stash(waiting: $waiting, activities: $activities, recent: $recent)';
}


}

/// @nodoc
abstract mixin class _$StashCopyWith<$Res> implements $StashCopyWith<$Res> {
  factory _$StashCopyWith(_Stash value, $Res Function(_Stash) _then) = __$StashCopyWithImpl;
@override @useResult
$Res call({
 List<StashItem> waiting, List<Activity> activities, List<StashItem> recent
});




}
/// @nodoc
class __$StashCopyWithImpl<$Res>
    implements _$StashCopyWith<$Res> {
  __$StashCopyWithImpl(this._self, this._then);

  final _Stash _self;
  final $Res Function(_Stash) _then;

/// Create a copy of Stash
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? waiting = null,Object? activities = null,Object? recent = null,}) {
  return _then(_Stash(
waiting: null == waiting ? _self._waiting : waiting // ignore: cast_nullable_to_non_nullable
as List<StashItem>,activities: null == activities ? _self._activities : activities // ignore: cast_nullable_to_non_nullable
as List<Activity>,recent: null == recent ? _self._recent : recent // ignore: cast_nullable_to_non_nullable
as List<StashItem>,
  ));
}


}

/// @nodoc
mixin _$StashItem {

 int get id; DateTime get at;/// Where it came from, such as `champion:CODE` or `season:2026-11`.
 String get source; Reward get reward; DateTime? get claimedAt;
/// Create a copy of StashItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StashItemCopyWith<StashItem> get copyWith => _$StashItemCopyWithImpl<StashItem>(this as StashItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StashItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StashItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.reward, _this.reward) || other.reward == _this.reward)&&(identical(other.claimedAt, _this.claimedAt) || other.claimedAt == _this.claimedAt));
}


@override
int get hashCode {
  final _this = this as StashItem;
  return Object.hash(runtimeType,_this.id,_this.at,_this.source,_this.reward,_this.claimedAt);
}

@override
String toString() {
  final _this = this as StashItem;
  return 'StashItem(id: ${_this.id}, at: ${_this.at}, source: ${_this.source}, reward: ${_this.reward}, claimedAt: ${_this.claimedAt})';
}


}

/// @nodoc
abstract mixin class $StashItemCopyWith<$Res>  {
  factory $StashItemCopyWith(StashItem value, $Res Function(StashItem) _then) = _$StashItemCopyWithImpl;
@useResult
$Res call({
 int id, DateTime at, String source, Reward reward, DateTime? claimedAt
});


$RewardCopyWith<$Res> get reward;

}
/// @nodoc
class _$StashItemCopyWithImpl<$Res>
    implements $StashItemCopyWith<$Res> {
  _$StashItemCopyWithImpl(this._self, this._then);

  final StashItem _self;
  final $Res Function(StashItem) _then;

/// Create a copy of StashItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? at = null,Object? source = null,Object? reward = null,Object? claimedAt = freezed,}) {
  return _then(StashItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as Reward,claimedAt: freezed == claimedAt ? _self.claimedAt : claimedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of StashItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RewardCopyWith<$Res> get reward {
  
  return $RewardCopyWith<$Res>(_self.reward, (value) {
    return _then(_self.copyWith(reward: value));
  });
}
}


/// Adds pattern-matching-related methods to [StashItem].
extension StashItemPatterns on StashItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StashItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StashItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StashItem value)  $default,){
final _that = this;
switch (_that) {
case _StashItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StashItem value)?  $default,){
final _that = this;
switch (_that) {
case _StashItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  DateTime at,  String source,  Reward reward,  DateTime? claimedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StashItem() when $default != null:
return $default(_that.id,_that.at,_that.source,_that.reward,_that.claimedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  DateTime at,  String source,  Reward reward,  DateTime? claimedAt)  $default,) {final _that = this;
switch (_that) {
case _StashItem():
return $default(_that.id,_that.at,_that.source,_that.reward,_that.claimedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  DateTime at,  String source,  Reward reward,  DateTime? claimedAt)?  $default,) {final _that = this;
switch (_that) {
case _StashItem() when $default != null:
return $default(_that.id,_that.at,_that.source,_that.reward,_that.claimedAt);case _:
  return null;

}
}

}

/// @nodoc


class _StashItem implements StashItem {
  const _StashItem({required this.id, required this.at, required this.source, required this.reward, this.claimedAt});
  

@override final  int id;
@override final  DateTime at;
/// Where it came from, such as `champion:CODE` or `season:2026-11`.
@override final  String source;
@override final  Reward reward;
@override final  DateTime? claimedAt;

/// Create a copy of StashItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StashItemCopyWith<_StashItem> get copyWith => __$StashItemCopyWithImpl<_StashItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StashItem&&(identical(other.id, id) || other.id == id)&&(identical(other.at, at) || other.at == at)&&(identical(other.source, source) || other.source == source)&&(identical(other.reward, reward) || other.reward == reward)&&(identical(other.claimedAt, claimedAt) || other.claimedAt == claimedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,at,source,reward,claimedAt);
}

@override
String toString() {
    return 'StashItem(id: $id, at: $at, source: $source, reward: $reward, claimedAt: $claimedAt)';
}


}

/// @nodoc
abstract mixin class _$StashItemCopyWith<$Res> implements $StashItemCopyWith<$Res> {
  factory _$StashItemCopyWith(_StashItem value, $Res Function(_StashItem) _then) = __$StashItemCopyWithImpl;
@override @useResult
$Res call({
 int id, DateTime at, String source, Reward reward, DateTime? claimedAt
});


@override $RewardCopyWith<$Res> get reward;

}
/// @nodoc
class __$StashItemCopyWithImpl<$Res>
    implements _$StashItemCopyWith<$Res> {
  __$StashItemCopyWithImpl(this._self, this._then);

  final _StashItem _self;
  final $Res Function(_StashItem) _then;

/// Create a copy of StashItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? at = null,Object? source = null,Object? reward = null,Object? claimedAt = freezed,}) {
  return _then(_StashItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as Reward,claimedAt: freezed == claimedAt ? _self.claimedAt : claimedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of StashItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RewardCopyWith<$Res> get reward {
  
  return $RewardCopyWith<$Res>(_self.reward, (value) {
    return _then(_self.copyWith(reward: value));
  });
}
}

/// @nodoc
mixin _$Activity {

 String get id; ActivityKind get kind; String get title; String get icon; Reward get reward; int get tier; int get goal; int get progress; bool get claimed;/// What it counts, such as `games`. The tiers of a milestone share it.
 String get metric;
/// Create a copy of Activity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivityCopyWith<Activity> get copyWith => _$ActivityCopyWithImpl<Activity>(this as Activity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Activity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Activity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.reward, _this.reward) || other.reward == _this.reward)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.goal, _this.goal) || other.goal == _this.goal)&&(identical(other.progress, _this.progress) || other.progress == _this.progress)&&(identical(other.claimed, _this.claimed) || other.claimed == _this.claimed)&&(identical(other.metric, _this.metric) || other.metric == _this.metric));
}


@override
int get hashCode {
  final _this = this as Activity;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.title,_this.icon,_this.reward,_this.tier,_this.goal,_this.progress,_this.claimed,_this.metric);
}

@override
String toString() {
  final _this = this as Activity;
  return 'Activity(id: ${_this.id}, kind: ${_this.kind}, title: ${_this.title}, icon: ${_this.icon}, reward: ${_this.reward}, tier: ${_this.tier}, goal: ${_this.goal}, progress: ${_this.progress}, claimed: ${_this.claimed}, metric: ${_this.metric})';
}


}

/// @nodoc
abstract mixin class $ActivityCopyWith<$Res>  {
  factory $ActivityCopyWith(Activity value, $Res Function(Activity) _then) = _$ActivityCopyWithImpl;
@useResult
$Res call({
 String id, ActivityKind kind, String title, String icon, Reward reward, int tier, int goal, int progress, bool claimed, String metric
});


$RewardCopyWith<$Res> get reward;

}
/// @nodoc
class _$ActivityCopyWithImpl<$Res>
    implements $ActivityCopyWith<$Res> {
  _$ActivityCopyWithImpl(this._self, this._then);

  final Activity _self;
  final $Res Function(Activity) _then;

/// Create a copy of Activity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? icon = null,Object? reward = null,Object? tier = null,Object? goal = null,Object? progress = null,Object? claimed = null,Object? metric = null,}) {
  return _then(Activity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ActivityKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as Reward,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as int,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as int,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,claimed: null == claimed ? _self.claimed : claimed // ignore: cast_nullable_to_non_nullable
as bool,metric: null == metric ? _self.metric : metric // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of Activity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RewardCopyWith<$Res> get reward {
  
  return $RewardCopyWith<$Res>(_self.reward, (value) {
    return _then(_self.copyWith(reward: value));
  });
}
}


/// Adds pattern-matching-related methods to [Activity].
extension ActivityPatterns on Activity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Activity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Activity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Activity value)  $default,){
final _that = this;
switch (_that) {
case _Activity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Activity value)?  $default,){
final _that = this;
switch (_that) {
case _Activity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ActivityKind kind,  String title,  String icon,  Reward reward,  int tier,  int goal,  int progress,  bool claimed,  String metric)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Activity() when $default != null:
return $default(_that.id,_that.kind,_that.title,_that.icon,_that.reward,_that.tier,_that.goal,_that.progress,_that.claimed,_that.metric);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ActivityKind kind,  String title,  String icon,  Reward reward,  int tier,  int goal,  int progress,  bool claimed,  String metric)  $default,) {final _that = this;
switch (_that) {
case _Activity():
return $default(_that.id,_that.kind,_that.title,_that.icon,_that.reward,_that.tier,_that.goal,_that.progress,_that.claimed,_that.metric);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ActivityKind kind,  String title,  String icon,  Reward reward,  int tier,  int goal,  int progress,  bool claimed,  String metric)?  $default,) {final _that = this;
switch (_that) {
case _Activity() when $default != null:
return $default(_that.id,_that.kind,_that.title,_that.icon,_that.reward,_that.tier,_that.goal,_that.progress,_that.claimed,_that.metric);case _:
  return null;

}
}

}

/// @nodoc


class _Activity extends Activity {
  const _Activity({required this.id, required this.kind, required this.title, required this.icon, required this.reward, this.tier = 1, this.goal = 1, this.progress = 1, this.claimed = false, this.metric = ''}): super._();
  

@override final  String id;
@override final  ActivityKind kind;
@override final  String title;
@override final  String icon;
@override final  Reward reward;
@override@JsonKey() final  int tier;
@override@JsonKey() final  int goal;
@override@JsonKey() final  int progress;
@override@JsonKey() final  bool claimed;
/// What it counts, such as `games`. The tiers of a milestone share it.
@override@JsonKey() final  String metric;

/// Create a copy of Activity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActivityCopyWith<_Activity> get copyWith => __$ActivityCopyWithImpl<_Activity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Activity&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.reward, reward) || other.reward == reward)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.claimed, claimed) || other.claimed == claimed)&&(identical(other.metric, metric) || other.metric == metric));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,title,icon,reward,tier,goal,progress,claimed,metric);
}

@override
String toString() {
    return 'Activity(id: $id, kind: $kind, title: $title, icon: $icon, reward: $reward, tier: $tier, goal: $goal, progress: $progress, claimed: $claimed, metric: $metric)';
}


}

/// @nodoc
abstract mixin class _$ActivityCopyWith<$Res> implements $ActivityCopyWith<$Res> {
  factory _$ActivityCopyWith(_Activity value, $Res Function(_Activity) _then) = __$ActivityCopyWithImpl;
@override @useResult
$Res call({
 String id, ActivityKind kind, String title, String icon, Reward reward, int tier, int goal, int progress, bool claimed, String metric
});


@override $RewardCopyWith<$Res> get reward;

}
/// @nodoc
class __$ActivityCopyWithImpl<$Res>
    implements _$ActivityCopyWith<$Res> {
  __$ActivityCopyWithImpl(this._self, this._then);

  final _Activity _self;
  final $Res Function(_Activity) _then;

/// Create a copy of Activity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? icon = null,Object? reward = null,Object? tier = null,Object? goal = null,Object? progress = null,Object? claimed = null,Object? metric = null,}) {
  return _then(_Activity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ActivityKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as Reward,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as int,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as int,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,claimed: null == claimed ? _self.claimed : claimed // ignore: cast_nullable_to_non_nullable
as bool,metric: null == metric ? _self.metric : metric // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of Activity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RewardCopyWith<$Res> get reward {
  
  return $RewardCopyWith<$Res>(_self.reward, (value) {
    return _then(_self.copyWith(reward: value));
  });
}
}

/// @nodoc
mixin _$Activities {

 List<Activity> get all; DateTime get dayEnds; DateTime get weekEnds;
/// Create a copy of Activities
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivitiesCopyWith<Activities> get copyWith => _$ActivitiesCopyWithImpl<Activities>(this as Activities, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Activities;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Activities&&const DeepCollectionEquality().equals(other.all, _this.all)&&(identical(other.dayEnds, _this.dayEnds) || other.dayEnds == _this.dayEnds)&&(identical(other.weekEnds, _this.weekEnds) || other.weekEnds == _this.weekEnds));
}


@override
int get hashCode {
  final _this = this as Activities;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.all),_this.dayEnds,_this.weekEnds);
}

@override
String toString() {
  final _this = this as Activities;
  return 'Activities(all: ${_this.all}, dayEnds: ${_this.dayEnds}, weekEnds: ${_this.weekEnds})';
}


}

/// @nodoc
abstract mixin class $ActivitiesCopyWith<$Res>  {
  factory $ActivitiesCopyWith(Activities value, $Res Function(Activities) _then) = _$ActivitiesCopyWithImpl;
@useResult
$Res call({
 List<Activity> all, DateTime dayEnds, DateTime weekEnds
});




}
/// @nodoc
class _$ActivitiesCopyWithImpl<$Res>
    implements $ActivitiesCopyWith<$Res> {
  _$ActivitiesCopyWithImpl(this._self, this._then);

  final Activities _self;
  final $Res Function(Activities) _then;

/// Create a copy of Activities
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? all = null,Object? dayEnds = null,Object? weekEnds = null,}) {
  return _then(Activities(
all: null == all ? _self.all : all // ignore: cast_nullable_to_non_nullable
as List<Activity>,dayEnds: null == dayEnds ? _self.dayEnds : dayEnds // ignore: cast_nullable_to_non_nullable
as DateTime,weekEnds: null == weekEnds ? _self.weekEnds : weekEnds // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Activities].
extension ActivitiesPatterns on Activities {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Activities value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Activities() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Activities value)  $default,){
final _that = this;
switch (_that) {
case _Activities():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Activities value)?  $default,){
final _that = this;
switch (_that) {
case _Activities() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Activity> all,  DateTime dayEnds,  DateTime weekEnds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Activities() when $default != null:
return $default(_that.all,_that.dayEnds,_that.weekEnds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Activity> all,  DateTime dayEnds,  DateTime weekEnds)  $default,) {final _that = this;
switch (_that) {
case _Activities():
return $default(_that.all,_that.dayEnds,_that.weekEnds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Activity> all,  DateTime dayEnds,  DateTime weekEnds)?  $default,) {final _that = this;
switch (_that) {
case _Activities() when $default != null:
return $default(_that.all,_that.dayEnds,_that.weekEnds);case _:
  return null;

}
}

}

/// @nodoc


class _Activities extends Activities {
  const _Activities({required  List<Activity> all, required this.dayEnds, required this.weekEnds}): _all = all,super._();
  

 final  List<Activity> _all;
@override List<Activity> get all {
  if (_all is EqualUnmodifiableListView) return _all;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_all);
}

@override final  DateTime dayEnds;
@override final  DateTime weekEnds;

/// Create a copy of Activities
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActivitiesCopyWith<_Activities> get copyWith => __$ActivitiesCopyWithImpl<_Activities>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Activities&&const DeepCollectionEquality().equals(other.all, _all)&&(identical(other.dayEnds, dayEnds) || other.dayEnds == dayEnds)&&(identical(other.weekEnds, weekEnds) || other.weekEnds == weekEnds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_all),dayEnds,weekEnds);
}

@override
String toString() {
    return 'Activities(all: $all, dayEnds: $dayEnds, weekEnds: $weekEnds)';
}


}

/// @nodoc
abstract mixin class _$ActivitiesCopyWith<$Res> implements $ActivitiesCopyWith<$Res> {
  factory _$ActivitiesCopyWith(_Activities value, $Res Function(_Activities) _then) = __$ActivitiesCopyWithImpl;
@override @useResult
$Res call({
 List<Activity> all, DateTime dayEnds, DateTime weekEnds
});




}
/// @nodoc
class __$ActivitiesCopyWithImpl<$Res>
    implements _$ActivitiesCopyWith<$Res> {
  __$ActivitiesCopyWithImpl(this._self, this._then);

  final _Activities _self;
  final $Res Function(_Activities) _then;

/// Create a copy of Activities
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? all = null,Object? dayEnds = null,Object? weekEnds = null,}) {
  return _then(_Activities(
all: null == all ? _self._all : all // ignore: cast_nullable_to_non_nullable
as List<Activity>,dayEnds: null == dayEnds ? _self.dayEnds : dayEnds // ignore: cast_nullable_to_non_nullable
as DateTime,weekEnds: null == weekEnds ? _self.weekEnds : weekEnds // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$RewardCalendar {

/// Such as `2026-12`.
 String get month; int get today;/// Rewards taken so far this month. The next one is `claims + 1`.
 int get claims; bool get claimedToday; List<CalendarDay> get days;
/// Create a copy of RewardCalendar
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RewardCalendarCopyWith<RewardCalendar> get copyWith => _$RewardCalendarCopyWithImpl<RewardCalendar>(this as RewardCalendar, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RewardCalendar;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RewardCalendar&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.today, _this.today) || other.today == _this.today)&&(identical(other.claims, _this.claims) || other.claims == _this.claims)&&(identical(other.claimedToday, _this.claimedToday) || other.claimedToday == _this.claimedToday)&&const DeepCollectionEquality().equals(other.days, _this.days));
}


@override
int get hashCode {
  final _this = this as RewardCalendar;
  return Object.hash(runtimeType,_this.month,_this.today,_this.claims,_this.claimedToday,const DeepCollectionEquality().hash(_this.days));
}

@override
String toString() {
  final _this = this as RewardCalendar;
  return 'RewardCalendar(month: ${_this.month}, today: ${_this.today}, claims: ${_this.claims}, claimedToday: ${_this.claimedToday}, days: ${_this.days})';
}


}

/// @nodoc
abstract mixin class $RewardCalendarCopyWith<$Res>  {
  factory $RewardCalendarCopyWith(RewardCalendar value, $Res Function(RewardCalendar) _then) = _$RewardCalendarCopyWithImpl;
@useResult
$Res call({
 String month, int today, int claims, bool claimedToday, List<CalendarDay> days
});




}
/// @nodoc
class _$RewardCalendarCopyWithImpl<$Res>
    implements $RewardCalendarCopyWith<$Res> {
  _$RewardCalendarCopyWithImpl(this._self, this._then);

  final RewardCalendar _self;
  final $Res Function(RewardCalendar) _then;

/// Create a copy of RewardCalendar
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? today = null,Object? claims = null,Object? claimedToday = null,Object? days = null,}) {
  return _then(RewardCalendar(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as int,claims: null == claims ? _self.claims : claims // ignore: cast_nullable_to_non_nullable
as int,claimedToday: null == claimedToday ? _self.claimedToday : claimedToday // ignore: cast_nullable_to_non_nullable
as bool,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<CalendarDay>,
  ));
}

}


/// Adds pattern-matching-related methods to [RewardCalendar].
extension RewardCalendarPatterns on RewardCalendar {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RewardCalendar value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RewardCalendar() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RewardCalendar value)  $default,){
final _that = this;
switch (_that) {
case _RewardCalendar():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RewardCalendar value)?  $default,){
final _that = this;
switch (_that) {
case _RewardCalendar() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String month,  int today,  int claims,  bool claimedToday,  List<CalendarDay> days)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RewardCalendar() when $default != null:
return $default(_that.month,_that.today,_that.claims,_that.claimedToday,_that.days);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String month,  int today,  int claims,  bool claimedToday,  List<CalendarDay> days)  $default,) {final _that = this;
switch (_that) {
case _RewardCalendar():
return $default(_that.month,_that.today,_that.claims,_that.claimedToday,_that.days);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String month,  int today,  int claims,  bool claimedToday,  List<CalendarDay> days)?  $default,) {final _that = this;
switch (_that) {
case _RewardCalendar() when $default != null:
return $default(_that.month,_that.today,_that.claims,_that.claimedToday,_that.days);case _:
  return null;

}
}

}

/// @nodoc


class _RewardCalendar extends RewardCalendar {
  const _RewardCalendar({required this.month, required this.today, required this.claims, required this.claimedToday, required  List<CalendarDay> days}): _days = days,super._();
  

/// Such as `2026-12`.
@override final  String month;
@override final  int today;
/// Rewards taken so far this month. The next one is `claims + 1`.
@override final  int claims;
@override final  bool claimedToday;
 final  List<CalendarDay> _days;
@override List<CalendarDay> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}


/// Create a copy of RewardCalendar
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RewardCalendarCopyWith<_RewardCalendar> get copyWith => __$RewardCalendarCopyWithImpl<_RewardCalendar>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RewardCalendar&&(identical(other.month, month) || other.month == month)&&(identical(other.today, today) || other.today == today)&&(identical(other.claims, claims) || other.claims == claims)&&(identical(other.claimedToday, claimedToday) || other.claimedToday == claimedToday)&&const DeepCollectionEquality().equals(other.days, _days));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month,today,claims,claimedToday,const DeepCollectionEquality().hash(_days));
}

@override
String toString() {
    return 'RewardCalendar(month: $month, today: $today, claims: $claims, claimedToday: $claimedToday, days: $days)';
}


}

/// @nodoc
abstract mixin class _$RewardCalendarCopyWith<$Res> implements $RewardCalendarCopyWith<$Res> {
  factory _$RewardCalendarCopyWith(_RewardCalendar value, $Res Function(_RewardCalendar) _then) = __$RewardCalendarCopyWithImpl;
@override @useResult
$Res call({
 String month, int today, int claims, bool claimedToday, List<CalendarDay> days
});




}
/// @nodoc
class __$RewardCalendarCopyWithImpl<$Res>
    implements _$RewardCalendarCopyWith<$Res> {
  __$RewardCalendarCopyWithImpl(this._self, this._then);

  final _RewardCalendar _self;
  final $Res Function(_RewardCalendar) _then;

/// Create a copy of RewardCalendar
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? today = null,Object? claims = null,Object? claimedToday = null,Object? days = null,}) {
  return _then(_RewardCalendar(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as int,claims: null == claims ? _self.claims : claims // ignore: cast_nullable_to_non_nullable
as int,claimedToday: null == claimedToday ? _self.claimedToday : claimedToday // ignore: cast_nullable_to_non_nullable
as bool,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<CalendarDay>,
  ));
}


}

/// @nodoc
mixin _$CalendarDay {

 int get day; Reward get reward; bool get rare;/// Gems given instead when the player already has the look.
 int get gemsIfOwned; bool get owned;
/// Create a copy of CalendarDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CalendarDayCopyWith<CalendarDay> get copyWith => _$CalendarDayCopyWithImpl<CalendarDay>(this as CalendarDay, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CalendarDay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CalendarDay&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.reward, _this.reward) || other.reward == _this.reward)&&(identical(other.rare, _this.rare) || other.rare == _this.rare)&&(identical(other.gemsIfOwned, _this.gemsIfOwned) || other.gemsIfOwned == _this.gemsIfOwned)&&(identical(other.owned, _this.owned) || other.owned == _this.owned));
}


@override
int get hashCode {
  final _this = this as CalendarDay;
  return Object.hash(runtimeType,_this.day,_this.reward,_this.rare,_this.gemsIfOwned,_this.owned);
}

@override
String toString() {
  final _this = this as CalendarDay;
  return 'CalendarDay(day: ${_this.day}, reward: ${_this.reward}, rare: ${_this.rare}, gemsIfOwned: ${_this.gemsIfOwned}, owned: ${_this.owned})';
}


}

/// @nodoc
abstract mixin class $CalendarDayCopyWith<$Res>  {
  factory $CalendarDayCopyWith(CalendarDay value, $Res Function(CalendarDay) _then) = _$CalendarDayCopyWithImpl;
@useResult
$Res call({
 int day, Reward reward, bool rare, int gemsIfOwned, bool owned
});


$RewardCopyWith<$Res> get reward;

}
/// @nodoc
class _$CalendarDayCopyWithImpl<$Res>
    implements $CalendarDayCopyWith<$Res> {
  _$CalendarDayCopyWithImpl(this._self, this._then);

  final CalendarDay _self;
  final $Res Function(CalendarDay) _then;

/// Create a copy of CalendarDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? reward = null,Object? rare = null,Object? gemsIfOwned = null,Object? owned = null,}) {
  return _then(CalendarDay(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as Reward,rare: null == rare ? _self.rare : rare // ignore: cast_nullable_to_non_nullable
as bool,gemsIfOwned: null == gemsIfOwned ? _self.gemsIfOwned : gemsIfOwned // ignore: cast_nullable_to_non_nullable
as int,owned: null == owned ? _self.owned : owned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of CalendarDay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RewardCopyWith<$Res> get reward {
  
  return $RewardCopyWith<$Res>(_self.reward, (value) {
    return _then(_self.copyWith(reward: value));
  });
}
}


/// Adds pattern-matching-related methods to [CalendarDay].
extension CalendarDayPatterns on CalendarDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CalendarDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CalendarDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CalendarDay value)  $default,){
final _that = this;
switch (_that) {
case _CalendarDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CalendarDay value)?  $default,){
final _that = this;
switch (_that) {
case _CalendarDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int day,  Reward reward,  bool rare,  int gemsIfOwned,  bool owned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CalendarDay() when $default != null:
return $default(_that.day,_that.reward,_that.rare,_that.gemsIfOwned,_that.owned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int day,  Reward reward,  bool rare,  int gemsIfOwned,  bool owned)  $default,) {final _that = this;
switch (_that) {
case _CalendarDay():
return $default(_that.day,_that.reward,_that.rare,_that.gemsIfOwned,_that.owned);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int day,  Reward reward,  bool rare,  int gemsIfOwned,  bool owned)?  $default,) {final _that = this;
switch (_that) {
case _CalendarDay() when $default != null:
return $default(_that.day,_that.reward,_that.rare,_that.gemsIfOwned,_that.owned);case _:
  return null;

}
}

}

/// @nodoc


class _CalendarDay implements CalendarDay {
  const _CalendarDay({required this.day, required this.reward, required this.rare, this.gemsIfOwned = 0, this.owned = false});
  

@override final  int day;
@override final  Reward reward;
@override final  bool rare;
/// Gems given instead when the player already has the look.
@override@JsonKey() final  int gemsIfOwned;
@override@JsonKey() final  bool owned;

/// Create a copy of CalendarDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CalendarDayCopyWith<_CalendarDay> get copyWith => __$CalendarDayCopyWithImpl<_CalendarDay>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CalendarDay&&(identical(other.day, day) || other.day == day)&&(identical(other.reward, reward) || other.reward == reward)&&(identical(other.rare, rare) || other.rare == rare)&&(identical(other.gemsIfOwned, gemsIfOwned) || other.gemsIfOwned == gemsIfOwned)&&(identical(other.owned, owned) || other.owned == owned));
}


@override
int get hashCode {
    return Object.hash(runtimeType,day,reward,rare,gemsIfOwned,owned);
}

@override
String toString() {
    return 'CalendarDay(day: $day, reward: $reward, rare: $rare, gemsIfOwned: $gemsIfOwned, owned: $owned)';
}


}

/// @nodoc
abstract mixin class _$CalendarDayCopyWith<$Res> implements $CalendarDayCopyWith<$Res> {
  factory _$CalendarDayCopyWith(_CalendarDay value, $Res Function(_CalendarDay) _then) = __$CalendarDayCopyWithImpl;
@override @useResult
$Res call({
 int day, Reward reward, bool rare, int gemsIfOwned, bool owned
});


@override $RewardCopyWith<$Res> get reward;

}
/// @nodoc
class __$CalendarDayCopyWithImpl<$Res>
    implements _$CalendarDayCopyWith<$Res> {
  __$CalendarDayCopyWithImpl(this._self, this._then);

  final _CalendarDay _self;
  final $Res Function(_CalendarDay) _then;

/// Create a copy of CalendarDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? reward = null,Object? rare = null,Object? gemsIfOwned = null,Object? owned = null,}) {
  return _then(_CalendarDay(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as Reward,rare: null == rare ? _self.rare : rare // ignore: cast_nullable_to_non_nullable
as bool,gemsIfOwned: null == gemsIfOwned ? _self.gemsIfOwned : gemsIfOwned // ignore: cast_nullable_to_non_nullable
as int,owned: null == owned ? _self.owned : owned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of CalendarDay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RewardCopyWith<$Res> get reward {
  
  return $RewardCopyWith<$Res>(_self.reward, (value) {
    return _then(_self.copyWith(reward: value));
  });
}
}

/// @nodoc
mixin _$Invites {

 String get code; bool get isGuest; bool get canRedeem; DateTime get redeemUntil; List<InviteStep> get steps; List<InvitedFriend> get friends;/// Friends who joined, how many of them have played, and the most allowed.
 int get joined; int get qualified; int get most; String? get invitedBy;
/// Create a copy of Invites
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvitesCopyWith<Invites> get copyWith => _$InvitesCopyWithImpl<Invites>(this as Invites, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Invites;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Invites&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.isGuest, _this.isGuest) || other.isGuest == _this.isGuest)&&(identical(other.canRedeem, _this.canRedeem) || other.canRedeem == _this.canRedeem)&&(identical(other.redeemUntil, _this.redeemUntil) || other.redeemUntil == _this.redeemUntil)&&const DeepCollectionEquality().equals(other.steps, _this.steps)&&const DeepCollectionEquality().equals(other.friends, _this.friends)&&(identical(other.joined, _this.joined) || other.joined == _this.joined)&&(identical(other.qualified, _this.qualified) || other.qualified == _this.qualified)&&(identical(other.most, _this.most) || other.most == _this.most)&&(identical(other.invitedBy, _this.invitedBy) || other.invitedBy == _this.invitedBy));
}


@override
int get hashCode {
  final _this = this as Invites;
  return Object.hash(runtimeType,_this.code,_this.isGuest,_this.canRedeem,_this.redeemUntil,const DeepCollectionEquality().hash(_this.steps),const DeepCollectionEquality().hash(_this.friends),_this.joined,_this.qualified,_this.most,_this.invitedBy);
}

@override
String toString() {
  final _this = this as Invites;
  return 'Invites(code: ${_this.code}, isGuest: ${_this.isGuest}, canRedeem: ${_this.canRedeem}, redeemUntil: ${_this.redeemUntil}, steps: ${_this.steps}, friends: ${_this.friends}, joined: ${_this.joined}, qualified: ${_this.qualified}, most: ${_this.most}, invitedBy: ${_this.invitedBy})';
}


}

/// @nodoc
abstract mixin class $InvitesCopyWith<$Res>  {
  factory $InvitesCopyWith(Invites value, $Res Function(Invites) _then) = _$InvitesCopyWithImpl;
@useResult
$Res call({
 String code, bool isGuest, bool canRedeem, DateTime redeemUntil, List<InviteStep> steps, List<InvitedFriend> friends, int joined, int qualified, int most, String? invitedBy
});




}
/// @nodoc
class _$InvitesCopyWithImpl<$Res>
    implements $InvitesCopyWith<$Res> {
  _$InvitesCopyWithImpl(this._self, this._then);

  final Invites _self;
  final $Res Function(Invites) _then;

/// Create a copy of Invites
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? isGuest = null,Object? canRedeem = null,Object? redeemUntil = null,Object? steps = null,Object? friends = null,Object? joined = null,Object? qualified = null,Object? most = null,Object? invitedBy = freezed,}) {
  return _then(Invites(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,isGuest: null == isGuest ? _self.isGuest : isGuest // ignore: cast_nullable_to_non_nullable
as bool,canRedeem: null == canRedeem ? _self.canRedeem : canRedeem // ignore: cast_nullable_to_non_nullable
as bool,redeemUntil: null == redeemUntil ? _self.redeemUntil : redeemUntil // ignore: cast_nullable_to_non_nullable
as DateTime,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as List<InviteStep>,friends: null == friends ? _self.friends : friends // ignore: cast_nullable_to_non_nullable
as List<InvitedFriend>,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as int,qualified: null == qualified ? _self.qualified : qualified // ignore: cast_nullable_to_non_nullable
as int,most: null == most ? _self.most : most // ignore: cast_nullable_to_non_nullable
as int,invitedBy: freezed == invitedBy ? _self.invitedBy : invitedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Invites].
extension InvitesPatterns on Invites {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Invites value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Invites() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Invites value)  $default,){
final _that = this;
switch (_that) {
case _Invites():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Invites value)?  $default,){
final _that = this;
switch (_that) {
case _Invites() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  bool isGuest,  bool canRedeem,  DateTime redeemUntil,  List<InviteStep> steps,  List<InvitedFriend> friends,  int joined,  int qualified,  int most,  String? invitedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Invites() when $default != null:
return $default(_that.code,_that.isGuest,_that.canRedeem,_that.redeemUntil,_that.steps,_that.friends,_that.joined,_that.qualified,_that.most,_that.invitedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  bool isGuest,  bool canRedeem,  DateTime redeemUntil,  List<InviteStep> steps,  List<InvitedFriend> friends,  int joined,  int qualified,  int most,  String? invitedBy)  $default,) {final _that = this;
switch (_that) {
case _Invites():
return $default(_that.code,_that.isGuest,_that.canRedeem,_that.redeemUntil,_that.steps,_that.friends,_that.joined,_that.qualified,_that.most,_that.invitedBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  bool isGuest,  bool canRedeem,  DateTime redeemUntil,  List<InviteStep> steps,  List<InvitedFriend> friends,  int joined,  int qualified,  int most,  String? invitedBy)?  $default,) {final _that = this;
switch (_that) {
case _Invites() when $default != null:
return $default(_that.code,_that.isGuest,_that.canRedeem,_that.redeemUntil,_that.steps,_that.friends,_that.joined,_that.qualified,_that.most,_that.invitedBy);case _:
  return null;

}
}

}

/// @nodoc


class _Invites implements Invites {
  const _Invites({required this.code, required this.isGuest, required this.canRedeem, required this.redeemUntil, required  List<InviteStep> steps, required  List<InvitedFriend> friends, required this.joined, required this.qualified, required this.most, this.invitedBy}): _steps = steps,_friends = friends;
  

@override final  String code;
@override final  bool isGuest;
@override final  bool canRedeem;
@override final  DateTime redeemUntil;
 final  List<InviteStep> _steps;
@override List<InviteStep> get steps {
  if (_steps is EqualUnmodifiableListView) return _steps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_steps);
}

 final  List<InvitedFriend> _friends;
@override List<InvitedFriend> get friends {
  if (_friends is EqualUnmodifiableListView) return _friends;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_friends);
}

/// Friends who joined, how many of them have played, and the most allowed.
@override final  int joined;
@override final  int qualified;
@override final  int most;
@override final  String? invitedBy;

/// Create a copy of Invites
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvitesCopyWith<_Invites> get copyWith => __$InvitesCopyWithImpl<_Invites>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Invites&&(identical(other.code, code) || other.code == code)&&(identical(other.isGuest, isGuest) || other.isGuest == isGuest)&&(identical(other.canRedeem, canRedeem) || other.canRedeem == canRedeem)&&(identical(other.redeemUntil, redeemUntil) || other.redeemUntil == redeemUntil)&&const DeepCollectionEquality().equals(other.steps, _steps)&&const DeepCollectionEquality().equals(other.friends, _friends)&&(identical(other.joined, joined) || other.joined == joined)&&(identical(other.qualified, qualified) || other.qualified == qualified)&&(identical(other.most, most) || other.most == most)&&(identical(other.invitedBy, invitedBy) || other.invitedBy == invitedBy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,isGuest,canRedeem,redeemUntil,const DeepCollectionEquality().hash(_steps),const DeepCollectionEquality().hash(_friends),joined,qualified,most,invitedBy);
}

@override
String toString() {
    return 'Invites(code: $code, isGuest: $isGuest, canRedeem: $canRedeem, redeemUntil: $redeemUntil, steps: $steps, friends: $friends, joined: $joined, qualified: $qualified, most: $most, invitedBy: $invitedBy)';
}


}

/// @nodoc
abstract mixin class _$InvitesCopyWith<$Res> implements $InvitesCopyWith<$Res> {
  factory _$InvitesCopyWith(_Invites value, $Res Function(_Invites) _then) = __$InvitesCopyWithImpl;
@override @useResult
$Res call({
 String code, bool isGuest, bool canRedeem, DateTime redeemUntil, List<InviteStep> steps, List<InvitedFriend> friends, int joined, int qualified, int most, String? invitedBy
});




}
/// @nodoc
class __$InvitesCopyWithImpl<$Res>
    implements _$InvitesCopyWith<$Res> {
  __$InvitesCopyWithImpl(this._self, this._then);

  final _Invites _self;
  final $Res Function(_Invites) _then;

/// Create a copy of Invites
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? isGuest = null,Object? canRedeem = null,Object? redeemUntil = null,Object? steps = null,Object? friends = null,Object? joined = null,Object? qualified = null,Object? most = null,Object? invitedBy = freezed,}) {
  return _then(_Invites(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,isGuest: null == isGuest ? _self.isGuest : isGuest // ignore: cast_nullable_to_non_nullable
as bool,canRedeem: null == canRedeem ? _self.canRedeem : canRedeem // ignore: cast_nullable_to_non_nullable
as bool,redeemUntil: null == redeemUntil ? _self.redeemUntil : redeemUntil // ignore: cast_nullable_to_non_nullable
as DateTime,steps: null == steps ? _self._steps : steps // ignore: cast_nullable_to_non_nullable
as List<InviteStep>,friends: null == friends ? _self._friends : friends // ignore: cast_nullable_to_non_nullable
as List<InvitedFriend>,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as int,qualified: null == qualified ? _self.qualified : qualified // ignore: cast_nullable_to_non_nullable
as int,most: null == most ? _self.most : most // ignore: cast_nullable_to_non_nullable
as int,invitedBy: freezed == invitedBy ? _self.invitedBy : invitedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$InviteStep {

 String get id; String get title; Reward get forInviter; Reward get forFriend;
/// Create a copy of InviteStep
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InviteStepCopyWith<InviteStep> get copyWith => _$InviteStepCopyWithImpl<InviteStep>(this as InviteStep, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InviteStep;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteStep&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.forInviter, _this.forInviter) || other.forInviter == _this.forInviter)&&(identical(other.forFriend, _this.forFriend) || other.forFriend == _this.forFriend));
}


@override
int get hashCode {
  final _this = this as InviteStep;
  return Object.hash(runtimeType,_this.id,_this.title,_this.forInviter,_this.forFriend);
}

@override
String toString() {
  final _this = this as InviteStep;
  return 'InviteStep(id: ${_this.id}, title: ${_this.title}, forInviter: ${_this.forInviter}, forFriend: ${_this.forFriend})';
}


}

/// @nodoc
abstract mixin class $InviteStepCopyWith<$Res>  {
  factory $InviteStepCopyWith(InviteStep value, $Res Function(InviteStep) _then) = _$InviteStepCopyWithImpl;
@useResult
$Res call({
 String id, String title, Reward forInviter, Reward forFriend
});


$RewardCopyWith<$Res> get forInviter;$RewardCopyWith<$Res> get forFriend;

}
/// @nodoc
class _$InviteStepCopyWithImpl<$Res>
    implements $InviteStepCopyWith<$Res> {
  _$InviteStepCopyWithImpl(this._self, this._then);

  final InviteStep _self;
  final $Res Function(InviteStep) _then;

/// Create a copy of InviteStep
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? forInviter = null,Object? forFriend = null,}) {
  return _then(InviteStep(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,forInviter: null == forInviter ? _self.forInviter : forInviter // ignore: cast_nullable_to_non_nullable
as Reward,forFriend: null == forFriend ? _self.forFriend : forFriend // ignore: cast_nullable_to_non_nullable
as Reward,
  ));
}
/// Create a copy of InviteStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RewardCopyWith<$Res> get forInviter {
  
  return $RewardCopyWith<$Res>(_self.forInviter, (value) {
    return _then(_self.copyWith(forInviter: value));
  });
}/// Create a copy of InviteStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RewardCopyWith<$Res> get forFriend {
  
  return $RewardCopyWith<$Res>(_self.forFriend, (value) {
    return _then(_self.copyWith(forFriend: value));
  });
}
}


/// Adds pattern-matching-related methods to [InviteStep].
extension InviteStepPatterns on InviteStep {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InviteStep value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InviteStep() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InviteStep value)  $default,){
final _that = this;
switch (_that) {
case _InviteStep():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InviteStep value)?  $default,){
final _that = this;
switch (_that) {
case _InviteStep() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  Reward forInviter,  Reward forFriend)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InviteStep() when $default != null:
return $default(_that.id,_that.title,_that.forInviter,_that.forFriend);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  Reward forInviter,  Reward forFriend)  $default,) {final _that = this;
switch (_that) {
case _InviteStep():
return $default(_that.id,_that.title,_that.forInviter,_that.forFriend);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  Reward forInviter,  Reward forFriend)?  $default,) {final _that = this;
switch (_that) {
case _InviteStep() when $default != null:
return $default(_that.id,_that.title,_that.forInviter,_that.forFriend);case _:
  return null;

}
}

}

/// @nodoc


class _InviteStep implements InviteStep {
  const _InviteStep({required this.id, required this.title, required this.forInviter, required this.forFriend});
  

@override final  String id;
@override final  String title;
@override final  Reward forInviter;
@override final  Reward forFriend;

/// Create a copy of InviteStep
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InviteStepCopyWith<_InviteStep> get copyWith => __$InviteStepCopyWithImpl<_InviteStep>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InviteStep&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.forInviter, forInviter) || other.forInviter == forInviter)&&(identical(other.forFriend, forFriend) || other.forFriend == forFriend));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,forInviter,forFriend);
}

@override
String toString() {
    return 'InviteStep(id: $id, title: $title, forInviter: $forInviter, forFriend: $forFriend)';
}


}

/// @nodoc
abstract mixin class _$InviteStepCopyWith<$Res> implements $InviteStepCopyWith<$Res> {
  factory _$InviteStepCopyWith(_InviteStep value, $Res Function(_InviteStep) _then) = __$InviteStepCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, Reward forInviter, Reward forFriend
});


@override $RewardCopyWith<$Res> get forInviter;@override $RewardCopyWith<$Res> get forFriend;

}
/// @nodoc
class __$InviteStepCopyWithImpl<$Res>
    implements _$InviteStepCopyWith<$Res> {
  __$InviteStepCopyWithImpl(this._self, this._then);

  final _InviteStep _self;
  final $Res Function(_InviteStep) _then;

/// Create a copy of InviteStep
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? forInviter = null,Object? forFriend = null,}) {
  return _then(_InviteStep(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,forInviter: null == forInviter ? _self.forInviter : forInviter // ignore: cast_nullable_to_non_nullable
as Reward,forFriend: null == forFriend ? _self.forFriend : forFriend // ignore: cast_nullable_to_non_nullable
as Reward,
  ));
}

/// Create a copy of InviteStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RewardCopyWith<$Res> get forInviter {
  
  return $RewardCopyWith<$Res>(_self.forInviter, (value) {
    return _then(_self.copyWith(forInviter: value));
  });
}/// Create a copy of InviteStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RewardCopyWith<$Res> get forFriend {
  
  return $RewardCopyWith<$Res>(_self.forFriend, (value) {
    return _then(_self.copyWith(forFriend: value));
  });
}
}

/// @nodoc
mixin _$InvitedFriend {

 String get userId; String get name; DateTime get at; int get games; int get level; bool get played; bool get leveledUp;
/// Create a copy of InvitedFriend
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvitedFriendCopyWith<InvitedFriend> get copyWith => _$InvitedFriendCopyWithImpl<InvitedFriend>(this as InvitedFriend, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InvitedFriend;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvitedFriend&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.games, _this.games) || other.games == _this.games)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.played, _this.played) || other.played == _this.played)&&(identical(other.leveledUp, _this.leveledUp) || other.leveledUp == _this.leveledUp));
}


@override
int get hashCode {
  final _this = this as InvitedFriend;
  return Object.hash(runtimeType,_this.userId,_this.name,_this.at,_this.games,_this.level,_this.played,_this.leveledUp);
}

@override
String toString() {
  final _this = this as InvitedFriend;
  return 'InvitedFriend(userId: ${_this.userId}, name: ${_this.name}, at: ${_this.at}, games: ${_this.games}, level: ${_this.level}, played: ${_this.played}, leveledUp: ${_this.leveledUp})';
}


}

/// @nodoc
abstract mixin class $InvitedFriendCopyWith<$Res>  {
  factory $InvitedFriendCopyWith(InvitedFriend value, $Res Function(InvitedFriend) _then) = _$InvitedFriendCopyWithImpl;
@useResult
$Res call({
 String userId, String name, DateTime at, int games, int level, bool played, bool leveledUp
});




}
/// @nodoc
class _$InvitedFriendCopyWithImpl<$Res>
    implements $InvitedFriendCopyWith<$Res> {
  _$InvitedFriendCopyWithImpl(this._self, this._then);

  final InvitedFriend _self;
  final $Res Function(InvitedFriend) _then;

/// Create a copy of InvitedFriend
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? name = null,Object? at = null,Object? games = null,Object? level = null,Object? played = null,Object? leveledUp = null,}) {
  return _then(InvitedFriend(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,played: null == played ? _self.played : played // ignore: cast_nullable_to_non_nullable
as bool,leveledUp: null == leveledUp ? _self.leveledUp : leveledUp // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [InvitedFriend].
extension InvitedFriendPatterns on InvitedFriend {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InvitedFriend value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InvitedFriend() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InvitedFriend value)  $default,){
final _that = this;
switch (_that) {
case _InvitedFriend():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InvitedFriend value)?  $default,){
final _that = this;
switch (_that) {
case _InvitedFriend() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String name,  DateTime at,  int games,  int level,  bool played,  bool leveledUp)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InvitedFriend() when $default != null:
return $default(_that.userId,_that.name,_that.at,_that.games,_that.level,_that.played,_that.leveledUp);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String name,  DateTime at,  int games,  int level,  bool played,  bool leveledUp)  $default,) {final _that = this;
switch (_that) {
case _InvitedFriend():
return $default(_that.userId,_that.name,_that.at,_that.games,_that.level,_that.played,_that.leveledUp);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String name,  DateTime at,  int games,  int level,  bool played,  bool leveledUp)?  $default,) {final _that = this;
switch (_that) {
case _InvitedFriend() when $default != null:
return $default(_that.userId,_that.name,_that.at,_that.games,_that.level,_that.played,_that.leveledUp);case _:
  return null;

}
}

}

/// @nodoc


class _InvitedFriend implements InvitedFriend {
  const _InvitedFriend({required this.userId, required this.name, required this.at, required this.games, required this.level, required this.played, required this.leveledUp});
  

@override final  String userId;
@override final  String name;
@override final  DateTime at;
@override final  int games;
@override final  int level;
@override final  bool played;
@override final  bool leveledUp;

/// Create a copy of InvitedFriend
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvitedFriendCopyWith<_InvitedFriend> get copyWith => __$InvitedFriendCopyWithImpl<_InvitedFriend>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InvitedFriend&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.at, at) || other.at == at)&&(identical(other.games, games) || other.games == games)&&(identical(other.level, level) || other.level == level)&&(identical(other.played, played) || other.played == played)&&(identical(other.leveledUp, leveledUp) || other.leveledUp == leveledUp));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,name,at,games,level,played,leveledUp);
}

@override
String toString() {
    return 'InvitedFriend(userId: $userId, name: $name, at: $at, games: $games, level: $level, played: $played, leveledUp: $leveledUp)';
}


}

/// @nodoc
abstract mixin class _$InvitedFriendCopyWith<$Res> implements $InvitedFriendCopyWith<$Res> {
  factory _$InvitedFriendCopyWith(_InvitedFriend value, $Res Function(_InvitedFriend) _then) = __$InvitedFriendCopyWithImpl;
@override @useResult
$Res call({
 String userId, String name, DateTime at, int games, int level, bool played, bool leveledUp
});




}
/// @nodoc
class __$InvitedFriendCopyWithImpl<$Res>
    implements _$InvitedFriendCopyWith<$Res> {
  __$InvitedFriendCopyWithImpl(this._self, this._then);

  final _InvitedFriend _self;
  final $Res Function(_InvitedFriend) _then;

/// Create a copy of InvitedFriend
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? name = null,Object? at = null,Object? games = null,Object? level = null,Object? played = null,Object? leveledUp = null,}) {
  return _then(_InvitedFriend(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,played: null == played ? _self.played : played // ignore: cast_nullable_to_non_nullable
as bool,leveledUp: null == leveledUp ? _self.leveledUp : leveledUp // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
