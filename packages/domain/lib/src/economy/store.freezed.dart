// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'store.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Store {

 List<StoreOffer> get offers; List<StoreDeal> get deals; DateTime get dealsEnd;/// Coins in the free gift, and when it can be taken.
 int get giftCoins; DateTime get giftReadyAt;/// Gems for a re-roll in a game.
 int get rerollGems;
/// Create a copy of Store
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreCopyWith<Store> get copyWith => _$StoreCopyWithImpl<Store>(this as Store, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Store;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Store&&const DeepCollectionEquality().equals(other.offers, _this.offers)&&const DeepCollectionEquality().equals(other.deals, _this.deals)&&(identical(other.dealsEnd, _this.dealsEnd) || other.dealsEnd == _this.dealsEnd)&&(identical(other.giftCoins, _this.giftCoins) || other.giftCoins == _this.giftCoins)&&(identical(other.giftReadyAt, _this.giftReadyAt) || other.giftReadyAt == _this.giftReadyAt)&&(identical(other.rerollGems, _this.rerollGems) || other.rerollGems == _this.rerollGems));
}


@override
int get hashCode {
  final _this = this as Store;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.offers),const DeepCollectionEquality().hash(_this.deals),_this.dealsEnd,_this.giftCoins,_this.giftReadyAt,_this.rerollGems);
}

@override
String toString() {
  final _this = this as Store;
  return 'Store(offers: ${_this.offers}, deals: ${_this.deals}, dealsEnd: ${_this.dealsEnd}, giftCoins: ${_this.giftCoins}, giftReadyAt: ${_this.giftReadyAt}, rerollGems: ${_this.rerollGems})';
}


}

/// @nodoc
abstract mixin class $StoreCopyWith<$Res>  {
  factory $StoreCopyWith(Store value, $Res Function(Store) _then) = _$StoreCopyWithImpl;
@useResult
$Res call({
 List<StoreOffer> offers, List<StoreDeal> deals, DateTime dealsEnd, int giftCoins, DateTime giftReadyAt, int rerollGems
});




}
/// @nodoc
class _$StoreCopyWithImpl<$Res>
    implements $StoreCopyWith<$Res> {
  _$StoreCopyWithImpl(this._self, this._then);

  final Store _self;
  final $Res Function(Store) _then;

/// Create a copy of Store
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? offers = null,Object? deals = null,Object? dealsEnd = null,Object? giftCoins = null,Object? giftReadyAt = null,Object? rerollGems = null,}) {
  return _then(Store(
offers: null == offers ? _self.offers : offers // ignore: cast_nullable_to_non_nullable
as List<StoreOffer>,deals: null == deals ? _self.deals : deals // ignore: cast_nullable_to_non_nullable
as List<StoreDeal>,dealsEnd: null == dealsEnd ? _self.dealsEnd : dealsEnd // ignore: cast_nullable_to_non_nullable
as DateTime,giftCoins: null == giftCoins ? _self.giftCoins : giftCoins // ignore: cast_nullable_to_non_nullable
as int,giftReadyAt: null == giftReadyAt ? _self.giftReadyAt : giftReadyAt // ignore: cast_nullable_to_non_nullable
as DateTime,rerollGems: null == rerollGems ? _self.rerollGems : rerollGems // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Store].
extension StorePatterns on Store {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Store value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Store() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Store value)  $default,){
final _that = this;
switch (_that) {
case _Store():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Store value)?  $default,){
final _that = this;
switch (_that) {
case _Store() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<StoreOffer> offers,  List<StoreDeal> deals,  DateTime dealsEnd,  int giftCoins,  DateTime giftReadyAt,  int rerollGems)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Store() when $default != null:
return $default(_that.offers,_that.deals,_that.dealsEnd,_that.giftCoins,_that.giftReadyAt,_that.rerollGems);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<StoreOffer> offers,  List<StoreDeal> deals,  DateTime dealsEnd,  int giftCoins,  DateTime giftReadyAt,  int rerollGems)  $default,) {final _that = this;
switch (_that) {
case _Store():
return $default(_that.offers,_that.deals,_that.dealsEnd,_that.giftCoins,_that.giftReadyAt,_that.rerollGems);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<StoreOffer> offers,  List<StoreDeal> deals,  DateTime dealsEnd,  int giftCoins,  DateTime giftReadyAt,  int rerollGems)?  $default,) {final _that = this;
switch (_that) {
case _Store() when $default != null:
return $default(_that.offers,_that.deals,_that.dealsEnd,_that.giftCoins,_that.giftReadyAt,_that.rerollGems);case _:
  return null;

}
}

}

/// @nodoc


class _Store implements Store {
  const _Store({required  List<StoreOffer> offers, required  List<StoreDeal> deals, required this.dealsEnd, required this.giftCoins, required this.giftReadyAt, required this.rerollGems}): _offers = offers,_deals = deals;
  

 final  List<StoreOffer> _offers;
@override List<StoreOffer> get offers {
  if (_offers is EqualUnmodifiableListView) return _offers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_offers);
}

 final  List<StoreDeal> _deals;
@override List<StoreDeal> get deals {
  if (_deals is EqualUnmodifiableListView) return _deals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_deals);
}

@override final  DateTime dealsEnd;
/// Coins in the free gift, and when it can be taken.
@override final  int giftCoins;
@override final  DateTime giftReadyAt;
/// Gems for a re-roll in a game.
@override final  int rerollGems;

/// Create a copy of Store
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoreCopyWith<_Store> get copyWith => __$StoreCopyWithImpl<_Store>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Store&&const DeepCollectionEquality().equals(other.offers, _offers)&&const DeepCollectionEquality().equals(other.deals, _deals)&&(identical(other.dealsEnd, dealsEnd) || other.dealsEnd == dealsEnd)&&(identical(other.giftCoins, giftCoins) || other.giftCoins == giftCoins)&&(identical(other.giftReadyAt, giftReadyAt) || other.giftReadyAt == giftReadyAt)&&(identical(other.rerollGems, rerollGems) || other.rerollGems == rerollGems));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_offers),const DeepCollectionEquality().hash(_deals),dealsEnd,giftCoins,giftReadyAt,rerollGems);
}

@override
String toString() {
    return 'Store(offers: $offers, deals: $deals, dealsEnd: $dealsEnd, giftCoins: $giftCoins, giftReadyAt: $giftReadyAt, rerollGems: $rerollGems)';
}


}

/// @nodoc
abstract mixin class _$StoreCopyWith<$Res> implements $StoreCopyWith<$Res> {
  factory _$StoreCopyWith(_Store value, $Res Function(_Store) _then) = __$StoreCopyWithImpl;
@override @useResult
$Res call({
 List<StoreOffer> offers, List<StoreDeal> deals, DateTime dealsEnd, int giftCoins, DateTime giftReadyAt, int rerollGems
});




}
/// @nodoc
class __$StoreCopyWithImpl<$Res>
    implements _$StoreCopyWith<$Res> {
  __$StoreCopyWithImpl(this._self, this._then);

  final _Store _self;
  final $Res Function(_Store) _then;

/// Create a copy of Store
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? offers = null,Object? deals = null,Object? dealsEnd = null,Object? giftCoins = null,Object? giftReadyAt = null,Object? rerollGems = null,}) {
  return _then(_Store(
offers: null == offers ? _self._offers : offers // ignore: cast_nullable_to_non_nullable
as List<StoreOffer>,deals: null == deals ? _self._deals : deals // ignore: cast_nullable_to_non_nullable
as List<StoreDeal>,dealsEnd: null == dealsEnd ? _self.dealsEnd : dealsEnd // ignore: cast_nullable_to_non_nullable
as DateTime,giftCoins: null == giftCoins ? _self.giftCoins : giftCoins // ignore: cast_nullable_to_non_nullable
as int,giftReadyAt: null == giftReadyAt ? _self.giftReadyAt : giftReadyAt // ignore: cast_nullable_to_non_nullable
as DateTime,rerollGems: null == rerollGems ? _self.rerollGems : rerollGems // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$StoreOffer {

 String get id;/// Where it sits: `boxes`, `bundles`, `gems`, `coins` or `items`.
 String get section; String get title; String get icon; Money get cost; Reward get reward;/// Can be bought only once, ever.
 bool get once;/// How many more can be bought today. Null for no limit.
 int? get left;/// A few words on a ribbon, such as "Save 20%".
 String? get tag;
/// Create a copy of StoreOffer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreOfferCopyWith<StoreOffer> get copyWith => _$StoreOfferCopyWithImpl<StoreOffer>(this as StoreOffer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StoreOffer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreOffer&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.section, _this.section) || other.section == _this.section)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.cost, _this.cost) || other.cost == _this.cost)&&(identical(other.reward, _this.reward) || other.reward == _this.reward)&&(identical(other.once, _this.once) || other.once == _this.once)&&(identical(other.left, _this.left) || other.left == _this.left)&&(identical(other.tag, _this.tag) || other.tag == _this.tag));
}


@override
int get hashCode {
  final _this = this as StoreOffer;
  return Object.hash(runtimeType,_this.id,_this.section,_this.title,_this.icon,_this.cost,_this.reward,_this.once,_this.left,_this.tag);
}

@override
String toString() {
  final _this = this as StoreOffer;
  return 'StoreOffer(id: ${_this.id}, section: ${_this.section}, title: ${_this.title}, icon: ${_this.icon}, cost: ${_this.cost}, reward: ${_this.reward}, once: ${_this.once}, left: ${_this.left}, tag: ${_this.tag})';
}


}

/// @nodoc
abstract mixin class $StoreOfferCopyWith<$Res>  {
  factory $StoreOfferCopyWith(StoreOffer value, $Res Function(StoreOffer) _then) = _$StoreOfferCopyWithImpl;
@useResult
$Res call({
 String id, String section, String title, String icon, Money cost, Reward reward, bool once, int? left, String? tag
});


$MoneyCopyWith<$Res> get cost;$RewardCopyWith<$Res> get reward;

}
/// @nodoc
class _$StoreOfferCopyWithImpl<$Res>
    implements $StoreOfferCopyWith<$Res> {
  _$StoreOfferCopyWithImpl(this._self, this._then);

  final StoreOffer _self;
  final $Res Function(StoreOffer) _then;

/// Create a copy of StoreOffer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? section = null,Object? title = null,Object? icon = null,Object? cost = null,Object? reward = null,Object? once = null,Object? left = freezed,Object? tag = freezed,}) {
  return _then(StoreOffer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,cost: null == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as Money,reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as Reward,once: null == once ? _self.once : once // ignore: cast_nullable_to_non_nullable
as bool,left: freezed == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as int?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of StoreOffer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get cost {
  
  return $MoneyCopyWith<$Res>(_self.cost, (value) {
    return _then(_self.copyWith(cost: value));
  });
}/// Create a copy of StoreOffer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RewardCopyWith<$Res> get reward {
  
  return $RewardCopyWith<$Res>(_self.reward, (value) {
    return _then(_self.copyWith(reward: value));
  });
}
}


/// Adds pattern-matching-related methods to [StoreOffer].
extension StoreOfferPatterns on StoreOffer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoreOffer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoreOffer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoreOffer value)  $default,){
final _that = this;
switch (_that) {
case _StoreOffer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoreOffer value)?  $default,){
final _that = this;
switch (_that) {
case _StoreOffer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String section,  String title,  String icon,  Money cost,  Reward reward,  bool once,  int? left,  String? tag)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoreOffer() when $default != null:
return $default(_that.id,_that.section,_that.title,_that.icon,_that.cost,_that.reward,_that.once,_that.left,_that.tag);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String section,  String title,  String icon,  Money cost,  Reward reward,  bool once,  int? left,  String? tag)  $default,) {final _that = this;
switch (_that) {
case _StoreOffer():
return $default(_that.id,_that.section,_that.title,_that.icon,_that.cost,_that.reward,_that.once,_that.left,_that.tag);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String section,  String title,  String icon,  Money cost,  Reward reward,  bool once,  int? left,  String? tag)?  $default,) {final _that = this;
switch (_that) {
case _StoreOffer() when $default != null:
return $default(_that.id,_that.section,_that.title,_that.icon,_that.cost,_that.reward,_that.once,_that.left,_that.tag);case _:
  return null;

}
}

}

/// @nodoc


class _StoreOffer implements StoreOffer {
  const _StoreOffer({required this.id, required this.section, required this.title, required this.icon, required this.cost, required this.reward, required this.once, this.left, this.tag});
  

@override final  String id;
/// Where it sits: `boxes`, `bundles`, `gems`, `coins` or `items`.
@override final  String section;
@override final  String title;
@override final  String icon;
@override final  Money cost;
@override final  Reward reward;
/// Can be bought only once, ever.
@override final  bool once;
/// How many more can be bought today. Null for no limit.
@override final  int? left;
/// A few words on a ribbon, such as "Save 20%".
@override final  String? tag;

/// Create a copy of StoreOffer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoreOfferCopyWith<_StoreOffer> get copyWith => __$StoreOfferCopyWithImpl<_StoreOffer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoreOffer&&(identical(other.id, id) || other.id == id)&&(identical(other.section, section) || other.section == section)&&(identical(other.title, title) || other.title == title)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.cost, cost) || other.cost == cost)&&(identical(other.reward, reward) || other.reward == reward)&&(identical(other.once, once) || other.once == once)&&(identical(other.left, left) || other.left == left)&&(identical(other.tag, tag) || other.tag == tag));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,section,title,icon,cost,reward,once,left,tag);
}

@override
String toString() {
    return 'StoreOffer(id: $id, section: $section, title: $title, icon: $icon, cost: $cost, reward: $reward, once: $once, left: $left, tag: $tag)';
}


}

/// @nodoc
abstract mixin class _$StoreOfferCopyWith<$Res> implements $StoreOfferCopyWith<$Res> {
  factory _$StoreOfferCopyWith(_StoreOffer value, $Res Function(_StoreOffer) _then) = __$StoreOfferCopyWithImpl;
@override @useResult
$Res call({
 String id, String section, String title, String icon, Money cost, Reward reward, bool once, int? left, String? tag
});


@override $MoneyCopyWith<$Res> get cost;@override $RewardCopyWith<$Res> get reward;

}
/// @nodoc
class __$StoreOfferCopyWithImpl<$Res>
    implements _$StoreOfferCopyWith<$Res> {
  __$StoreOfferCopyWithImpl(this._self, this._then);

  final _StoreOffer _self;
  final $Res Function(_StoreOffer) _then;

/// Create a copy of StoreOffer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? section = null,Object? title = null,Object? icon = null,Object? cost = null,Object? reward = null,Object? once = null,Object? left = freezed,Object? tag = freezed,}) {
  return _then(_StoreOffer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,cost: null == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as Money,reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as Reward,once: null == once ? _self.once : once // ignore: cast_nullable_to_non_nullable
as bool,left: freezed == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as int?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of StoreOffer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get cost {
  
  return $MoneyCopyWith<$Res>(_self.cost, (value) {
    return _then(_self.copyWith(cost: value));
  });
}/// Create a copy of StoreOffer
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
mixin _$StoreDeal {

 LookId get look; int get price; int get was; bool get owned;
/// Create a copy of StoreDeal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreDealCopyWith<StoreDeal> get copyWith => _$StoreDealCopyWithImpl<StoreDeal>(this as StoreDeal, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StoreDeal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreDeal&&(identical(other.look, _this.look) || other.look == _this.look)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.was, _this.was) || other.was == _this.was)&&(identical(other.owned, _this.owned) || other.owned == _this.owned));
}


@override
int get hashCode {
  final _this = this as StoreDeal;
  return Object.hash(runtimeType,_this.look,_this.price,_this.was,_this.owned);
}

@override
String toString() {
  final _this = this as StoreDeal;
  return 'StoreDeal(look: ${_this.look}, price: ${_this.price}, was: ${_this.was}, owned: ${_this.owned})';
}


}

/// @nodoc
abstract mixin class $StoreDealCopyWith<$Res>  {
  factory $StoreDealCopyWith(StoreDeal value, $Res Function(StoreDeal) _then) = _$StoreDealCopyWithImpl;
@useResult
$Res call({
 LookId look, int price, int was, bool owned
});


$LookIdCopyWith<$Res> get look;

}
/// @nodoc
class _$StoreDealCopyWithImpl<$Res>
    implements $StoreDealCopyWith<$Res> {
  _$StoreDealCopyWithImpl(this._self, this._then);

  final StoreDeal _self;
  final $Res Function(StoreDeal) _then;

/// Create a copy of StoreDeal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? look = null,Object? price = null,Object? was = null,Object? owned = null,}) {
  return _then(StoreDeal(
look: null == look ? _self.look : look // ignore: cast_nullable_to_non_nullable
as LookId,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,was: null == was ? _self.was : was // ignore: cast_nullable_to_non_nullable
as int,owned: null == owned ? _self.owned : owned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of StoreDeal
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LookIdCopyWith<$Res> get look {
  
  return $LookIdCopyWith<$Res>(_self.look, (value) {
    return _then(_self.copyWith(look: value));
  });
}
}


/// Adds pattern-matching-related methods to [StoreDeal].
extension StoreDealPatterns on StoreDeal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoreDeal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoreDeal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoreDeal value)  $default,){
final _that = this;
switch (_that) {
case _StoreDeal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoreDeal value)?  $default,){
final _that = this;
switch (_that) {
case _StoreDeal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LookId look,  int price,  int was,  bool owned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoreDeal() when $default != null:
return $default(_that.look,_that.price,_that.was,_that.owned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LookId look,  int price,  int was,  bool owned)  $default,) {final _that = this;
switch (_that) {
case _StoreDeal():
return $default(_that.look,_that.price,_that.was,_that.owned);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LookId look,  int price,  int was,  bool owned)?  $default,) {final _that = this;
switch (_that) {
case _StoreDeal() when $default != null:
return $default(_that.look,_that.price,_that.was,_that.owned);case _:
  return null;

}
}

}

/// @nodoc


class _StoreDeal implements StoreDeal {
  const _StoreDeal({required this.look, required this.price, required this.was, required this.owned});
  

@override final  LookId look;
@override final  int price;
@override final  int was;
@override final  bool owned;

/// Create a copy of StoreDeal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoreDealCopyWith<_StoreDeal> get copyWith => __$StoreDealCopyWithImpl<_StoreDeal>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoreDeal&&(identical(other.look, look) || other.look == look)&&(identical(other.price, price) || other.price == price)&&(identical(other.was, was) || other.was == was)&&(identical(other.owned, owned) || other.owned == owned));
}


@override
int get hashCode {
    return Object.hash(runtimeType,look,price,was,owned);
}

@override
String toString() {
    return 'StoreDeal(look: $look, price: $price, was: $was, owned: $owned)';
}


}

/// @nodoc
abstract mixin class _$StoreDealCopyWith<$Res> implements $StoreDealCopyWith<$Res> {
  factory _$StoreDealCopyWith(_StoreDeal value, $Res Function(_StoreDeal) _then) = __$StoreDealCopyWithImpl;
@override @useResult
$Res call({
 LookId look, int price, int was, bool owned
});


@override $LookIdCopyWith<$Res> get look;

}
/// @nodoc
class __$StoreDealCopyWithImpl<$Res>
    implements _$StoreDealCopyWith<$Res> {
  __$StoreDealCopyWithImpl(this._self, this._then);

  final _StoreDeal _self;
  final $Res Function(_StoreDeal) _then;

/// Create a copy of StoreDeal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? look = null,Object? price = null,Object? was = null,Object? owned = null,}) {
  return _then(_StoreDeal(
look: null == look ? _self.look : look // ignore: cast_nullable_to_non_nullable
as LookId,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,was: null == was ? _self.was : was // ignore: cast_nullable_to_non_nullable
as int,owned: null == owned ? _self.owned : owned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of StoreDeal
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LookIdCopyWith<$Res> get look {
  
  return $LookIdCopyWith<$Res>(_self.look, (value) {
    return _then(_self.copyWith(look: value));
  });
}
}

/// @nodoc
mixin _$PriceList {

 Map<LookId, LookPrice> get looks;/// By item id. A null price can't be paid that way.
 Map<String, ({int? coins, int? gems,})> get items;/// Coins for day 1 to 7 of the daily reward.
 List<int> get dailyCoins; int get daySevenGems; int get coinsPerGame; int get coinsPerWin;/// Gems for finishing all of a day's challenges.
 int get allChallengesGems;
/// Create a copy of PriceList
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PriceListCopyWith<PriceList> get copyWith => _$PriceListCopyWithImpl<PriceList>(this as PriceList, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PriceList;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PriceList&&const DeepCollectionEquality().equals(other.looks, _this.looks)&&const DeepCollectionEquality().equals(other.items, _this.items)&&const DeepCollectionEquality().equals(other.dailyCoins, _this.dailyCoins)&&(identical(other.daySevenGems, _this.daySevenGems) || other.daySevenGems == _this.daySevenGems)&&(identical(other.coinsPerGame, _this.coinsPerGame) || other.coinsPerGame == _this.coinsPerGame)&&(identical(other.coinsPerWin, _this.coinsPerWin) || other.coinsPerWin == _this.coinsPerWin)&&(identical(other.allChallengesGems, _this.allChallengesGems) || other.allChallengesGems == _this.allChallengesGems));
}


@override
int get hashCode {
  final _this = this as PriceList;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.looks),const DeepCollectionEquality().hash(_this.items),const DeepCollectionEquality().hash(_this.dailyCoins),_this.daySevenGems,_this.coinsPerGame,_this.coinsPerWin,_this.allChallengesGems);
}

@override
String toString() {
  final _this = this as PriceList;
  return 'PriceList(looks: ${_this.looks}, items: ${_this.items}, dailyCoins: ${_this.dailyCoins}, daySevenGems: ${_this.daySevenGems}, coinsPerGame: ${_this.coinsPerGame}, coinsPerWin: ${_this.coinsPerWin}, allChallengesGems: ${_this.allChallengesGems})';
}


}

/// @nodoc
abstract mixin class $PriceListCopyWith<$Res>  {
  factory $PriceListCopyWith(PriceList value, $Res Function(PriceList) _then) = _$PriceListCopyWithImpl;
@useResult
$Res call({
 Map<LookId, LookPrice> looks, Map<String, ({int? coins, int? gems,})> items, List<int> dailyCoins, int daySevenGems, int coinsPerGame, int coinsPerWin, int allChallengesGems
});




}
/// @nodoc
class _$PriceListCopyWithImpl<$Res>
    implements $PriceListCopyWith<$Res> {
  _$PriceListCopyWithImpl(this._self, this._then);

  final PriceList _self;
  final $Res Function(PriceList) _then;

/// Create a copy of PriceList
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? looks = null,Object? items = null,Object? dailyCoins = null,Object? daySevenGems = null,Object? coinsPerGame = null,Object? coinsPerWin = null,Object? allChallengesGems = null,}) {
  return _then(PriceList(
looks: null == looks ? _self.looks : looks // ignore: cast_nullable_to_non_nullable
as Map<LookId, LookPrice>,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as Map<String, ({int? coins, int? gems,})>,dailyCoins: null == dailyCoins ? _self.dailyCoins : dailyCoins // ignore: cast_nullable_to_non_nullable
as List<int>,daySevenGems: null == daySevenGems ? _self.daySevenGems : daySevenGems // ignore: cast_nullable_to_non_nullable
as int,coinsPerGame: null == coinsPerGame ? _self.coinsPerGame : coinsPerGame // ignore: cast_nullable_to_non_nullable
as int,coinsPerWin: null == coinsPerWin ? _self.coinsPerWin : coinsPerWin // ignore: cast_nullable_to_non_nullable
as int,allChallengesGems: null == allChallengesGems ? _self.allChallengesGems : allChallengesGems // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PriceList].
extension PriceListPatterns on PriceList {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PriceList value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PriceList() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PriceList value)  $default,){
final _that = this;
switch (_that) {
case _PriceList():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PriceList value)?  $default,){
final _that = this;
switch (_that) {
case _PriceList() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<LookId, LookPrice> looks,  Map<String, ({int? coins, int? gems,})> items,  List<int> dailyCoins,  int daySevenGems,  int coinsPerGame,  int coinsPerWin,  int allChallengesGems)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PriceList() when $default != null:
return $default(_that.looks,_that.items,_that.dailyCoins,_that.daySevenGems,_that.coinsPerGame,_that.coinsPerWin,_that.allChallengesGems);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<LookId, LookPrice> looks,  Map<String, ({int? coins, int? gems,})> items,  List<int> dailyCoins,  int daySevenGems,  int coinsPerGame,  int coinsPerWin,  int allChallengesGems)  $default,) {final _that = this;
switch (_that) {
case _PriceList():
return $default(_that.looks,_that.items,_that.dailyCoins,_that.daySevenGems,_that.coinsPerGame,_that.coinsPerWin,_that.allChallengesGems);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<LookId, LookPrice> looks,  Map<String, ({int? coins, int? gems,})> items,  List<int> dailyCoins,  int daySevenGems,  int coinsPerGame,  int coinsPerWin,  int allChallengesGems)?  $default,) {final _that = this;
switch (_that) {
case _PriceList() when $default != null:
return $default(_that.looks,_that.items,_that.dailyCoins,_that.daySevenGems,_that.coinsPerGame,_that.coinsPerWin,_that.allChallengesGems);case _:
  return null;

}
}

}

/// @nodoc


class _PriceList implements PriceList {
  const _PriceList({required  Map<LookId, LookPrice> looks, required  Map<String, ({int? coins, int? gems,})> items, required  List<int> dailyCoins, required this.daySevenGems, required this.coinsPerGame, required this.coinsPerWin, required this.allChallengesGems}): _looks = looks,_items = items,_dailyCoins = dailyCoins;
  

 final  Map<LookId, LookPrice> _looks;
@override Map<LookId, LookPrice> get looks {
  if (_looks is EqualUnmodifiableMapView) return _looks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_looks);
}

/// By item id. A null price can't be paid that way.
 final  Map<String, ({int? coins, int? gems,})> _items;
/// By item id. A null price can't be paid that way.
@override Map<String, ({int? coins, int? gems,})> get items {
  if (_items is EqualUnmodifiableMapView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_items);
}

/// Coins for day 1 to 7 of the daily reward.
 final  List<int> _dailyCoins;
/// Coins for day 1 to 7 of the daily reward.
@override List<int> get dailyCoins {
  if (_dailyCoins is EqualUnmodifiableListView) return _dailyCoins;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dailyCoins);
}

@override final  int daySevenGems;
@override final  int coinsPerGame;
@override final  int coinsPerWin;
/// Gems for finishing all of a day's challenges.
@override final  int allChallengesGems;

/// Create a copy of PriceList
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PriceListCopyWith<_PriceList> get copyWith => __$PriceListCopyWithImpl<_PriceList>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PriceList&&const DeepCollectionEquality().equals(other.looks, _looks)&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.dailyCoins, _dailyCoins)&&(identical(other.daySevenGems, daySevenGems) || other.daySevenGems == daySevenGems)&&(identical(other.coinsPerGame, coinsPerGame) || other.coinsPerGame == coinsPerGame)&&(identical(other.coinsPerWin, coinsPerWin) || other.coinsPerWin == coinsPerWin)&&(identical(other.allChallengesGems, allChallengesGems) || other.allChallengesGems == allChallengesGems));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_looks),const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_dailyCoins),daySevenGems,coinsPerGame,coinsPerWin,allChallengesGems);
}

@override
String toString() {
    return 'PriceList(looks: $looks, items: $items, dailyCoins: $dailyCoins, daySevenGems: $daySevenGems, coinsPerGame: $coinsPerGame, coinsPerWin: $coinsPerWin, allChallengesGems: $allChallengesGems)';
}


}

/// @nodoc
abstract mixin class _$PriceListCopyWith<$Res> implements $PriceListCopyWith<$Res> {
  factory _$PriceListCopyWith(_PriceList value, $Res Function(_PriceList) _then) = __$PriceListCopyWithImpl;
@override @useResult
$Res call({
 Map<LookId, LookPrice> looks, Map<String, ({int? coins, int? gems,})> items, List<int> dailyCoins, int daySevenGems, int coinsPerGame, int coinsPerWin, int allChallengesGems
});




}
/// @nodoc
class __$PriceListCopyWithImpl<$Res>
    implements _$PriceListCopyWith<$Res> {
  __$PriceListCopyWithImpl(this._self, this._then);

  final _PriceList _self;
  final $Res Function(_PriceList) _then;

/// Create a copy of PriceList
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? looks = null,Object? items = null,Object? dailyCoins = null,Object? daySevenGems = null,Object? coinsPerGame = null,Object? coinsPerWin = null,Object? allChallengesGems = null,}) {
  return _then(_PriceList(
looks: null == looks ? _self._looks : looks // ignore: cast_nullable_to_non_nullable
as Map<LookId, LookPrice>,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as Map<String, ({int? coins, int? gems,})>,dailyCoins: null == dailyCoins ? _self._dailyCoins : dailyCoins // ignore: cast_nullable_to_non_nullable
as List<int>,daySevenGems: null == daySevenGems ? _self.daySevenGems : daySevenGems // ignore: cast_nullable_to_non_nullable
as int,coinsPerGame: null == coinsPerGame ? _self.coinsPerGame : coinsPerGame // ignore: cast_nullable_to_non_nullable
as int,coinsPerWin: null == coinsPerWin ? _self.coinsPerWin : coinsPerWin // ignore: cast_nullable_to_non_nullable
as int,allChallengesGems: null == allChallengesGems ? _self.allChallengesGems : allChallengesGems // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$LookPrice {

/// Not sold any more. Players who have it keep it.
 bool get retired;/// Null when it can't be bought with coins.
 int? get coins; int? get gems;/// The level that unlocks it.
 int? get level;
/// Create a copy of LookPrice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LookPriceCopyWith<LookPrice> get copyWith => _$LookPriceCopyWithImpl<LookPrice>(this as LookPrice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LookPrice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LookPrice&&(identical(other.retired, _this.retired) || other.retired == _this.retired)&&(identical(other.coins, _this.coins) || other.coins == _this.coins)&&(identical(other.gems, _this.gems) || other.gems == _this.gems)&&(identical(other.level, _this.level) || other.level == _this.level));
}


@override
int get hashCode {
  final _this = this as LookPrice;
  return Object.hash(runtimeType,_this.retired,_this.coins,_this.gems,_this.level);
}

@override
String toString() {
  final _this = this as LookPrice;
  return 'LookPrice(retired: ${_this.retired}, coins: ${_this.coins}, gems: ${_this.gems}, level: ${_this.level})';
}


}

/// @nodoc
abstract mixin class $LookPriceCopyWith<$Res>  {
  factory $LookPriceCopyWith(LookPrice value, $Res Function(LookPrice) _then) = _$LookPriceCopyWithImpl;
@useResult
$Res call({
 bool retired, int? coins, int? gems, int? level
});




}
/// @nodoc
class _$LookPriceCopyWithImpl<$Res>
    implements $LookPriceCopyWith<$Res> {
  _$LookPriceCopyWithImpl(this._self, this._then);

  final LookPrice _self;
  final $Res Function(LookPrice) _then;

/// Create a copy of LookPrice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? retired = null,Object? coins = freezed,Object? gems = freezed,Object? level = freezed,}) {
  return _then(LookPrice(
retired: null == retired ? _self.retired : retired // ignore: cast_nullable_to_non_nullable
as bool,coins: freezed == coins ? _self.coins : coins // ignore: cast_nullable_to_non_nullable
as int?,gems: freezed == gems ? _self.gems : gems // ignore: cast_nullable_to_non_nullable
as int?,level: freezed == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [LookPrice].
extension LookPricePatterns on LookPrice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LookPrice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LookPrice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LookPrice value)  $default,){
final _that = this;
switch (_that) {
case _LookPrice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LookPrice value)?  $default,){
final _that = this;
switch (_that) {
case _LookPrice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool retired,  int? coins,  int? gems,  int? level)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LookPrice() when $default != null:
return $default(_that.retired,_that.coins,_that.gems,_that.level);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool retired,  int? coins,  int? gems,  int? level)  $default,) {final _that = this;
switch (_that) {
case _LookPrice():
return $default(_that.retired,_that.coins,_that.gems,_that.level);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool retired,  int? coins,  int? gems,  int? level)?  $default,) {final _that = this;
switch (_that) {
case _LookPrice() when $default != null:
return $default(_that.retired,_that.coins,_that.gems,_that.level);case _:
  return null;

}
}

}

/// @nodoc


class _LookPrice implements LookPrice {
  const _LookPrice({required this.retired, this.coins, this.gems, this.level});
  

/// Not sold any more. Players who have it keep it.
@override final  bool retired;
/// Null when it can't be bought with coins.
@override final  int? coins;
@override final  int? gems;
/// The level that unlocks it.
@override final  int? level;

/// Create a copy of LookPrice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LookPriceCopyWith<_LookPrice> get copyWith => __$LookPriceCopyWithImpl<_LookPrice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LookPrice&&(identical(other.retired, retired) || other.retired == retired)&&(identical(other.coins, coins) || other.coins == coins)&&(identical(other.gems, gems) || other.gems == gems)&&(identical(other.level, level) || other.level == level));
}


@override
int get hashCode {
    return Object.hash(runtimeType,retired,coins,gems,level);
}

@override
String toString() {
    return 'LookPrice(retired: $retired, coins: $coins, gems: $gems, level: $level)';
}


}

/// @nodoc
abstract mixin class _$LookPriceCopyWith<$Res> implements $LookPriceCopyWith<$Res> {
  factory _$LookPriceCopyWith(_LookPrice value, $Res Function(_LookPrice) _then) = __$LookPriceCopyWithImpl;
@override @useResult
$Res call({
 bool retired, int? coins, int? gems, int? level
});




}
/// @nodoc
class __$LookPriceCopyWithImpl<$Res>
    implements _$LookPriceCopyWith<$Res> {
  __$LookPriceCopyWithImpl(this._self, this._then);

  final _LookPrice _self;
  final $Res Function(_LookPrice) _then;

/// Create a copy of LookPrice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? retired = null,Object? coins = freezed,Object? gems = freezed,Object? level = freezed,}) {
  return _then(_LookPrice(
retired: null == retired ? _self.retired : retired // ignore: cast_nullable_to_non_nullable
as bool,coins: freezed == coins ? _self.coins : coins // ignore: cast_nullable_to_non_nullable
as int?,gems: freezed == gems ? _self.gems : gems // ignore: cast_nullable_to_non_nullable
as int?,level: freezed == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$BoxOdds {

 String get prize; double get percent; Reward get reward;
/// Create a copy of BoxOdds
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BoxOddsCopyWith<BoxOdds> get copyWith => _$BoxOddsCopyWithImpl<BoxOdds>(this as BoxOdds, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BoxOdds;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BoxOdds&&(identical(other.prize, _this.prize) || other.prize == _this.prize)&&(identical(other.percent, _this.percent) || other.percent == _this.percent)&&(identical(other.reward, _this.reward) || other.reward == _this.reward));
}


@override
int get hashCode {
  final _this = this as BoxOdds;
  return Object.hash(runtimeType,_this.prize,_this.percent,_this.reward);
}

@override
String toString() {
  final _this = this as BoxOdds;
  return 'BoxOdds(prize: ${_this.prize}, percent: ${_this.percent}, reward: ${_this.reward})';
}


}

/// @nodoc
abstract mixin class $BoxOddsCopyWith<$Res>  {
  factory $BoxOddsCopyWith(BoxOdds value, $Res Function(BoxOdds) _then) = _$BoxOddsCopyWithImpl;
@useResult
$Res call({
 String prize, double percent, Reward reward
});


$RewardCopyWith<$Res> get reward;

}
/// @nodoc
class _$BoxOddsCopyWithImpl<$Res>
    implements $BoxOddsCopyWith<$Res> {
  _$BoxOddsCopyWithImpl(this._self, this._then);

  final BoxOdds _self;
  final $Res Function(BoxOdds) _then;

/// Create a copy of BoxOdds
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? prize = null,Object? percent = null,Object? reward = null,}) {
  return _then(BoxOdds(
prize: null == prize ? _self.prize : prize // ignore: cast_nullable_to_non_nullable
as String,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as double,reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as Reward,
  ));
}
/// Create a copy of BoxOdds
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RewardCopyWith<$Res> get reward {
  
  return $RewardCopyWith<$Res>(_self.reward, (value) {
    return _then(_self.copyWith(reward: value));
  });
}
}


/// Adds pattern-matching-related methods to [BoxOdds].
extension BoxOddsPatterns on BoxOdds {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BoxOdds value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BoxOdds() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BoxOdds value)  $default,){
final _that = this;
switch (_that) {
case _BoxOdds():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BoxOdds value)?  $default,){
final _that = this;
switch (_that) {
case _BoxOdds() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String prize,  double percent,  Reward reward)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BoxOdds() when $default != null:
return $default(_that.prize,_that.percent,_that.reward);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String prize,  double percent,  Reward reward)  $default,) {final _that = this;
switch (_that) {
case _BoxOdds():
return $default(_that.prize,_that.percent,_that.reward);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String prize,  double percent,  Reward reward)?  $default,) {final _that = this;
switch (_that) {
case _BoxOdds() when $default != null:
return $default(_that.prize,_that.percent,_that.reward);case _:
  return null;

}
}

}

/// @nodoc


class _BoxOdds implements BoxOdds {
  const _BoxOdds({required this.prize, required this.percent, required this.reward});
  

@override final  String prize;
@override final  double percent;
@override final  Reward reward;

/// Create a copy of BoxOdds
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BoxOddsCopyWith<_BoxOdds> get copyWith => __$BoxOddsCopyWithImpl<_BoxOdds>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BoxOdds&&(identical(other.prize, prize) || other.prize == prize)&&(identical(other.percent, percent) || other.percent == percent)&&(identical(other.reward, reward) || other.reward == reward));
}


@override
int get hashCode {
    return Object.hash(runtimeType,prize,percent,reward);
}

@override
String toString() {
    return 'BoxOdds(prize: $prize, percent: $percent, reward: $reward)';
}


}

/// @nodoc
abstract mixin class _$BoxOddsCopyWith<$Res> implements $BoxOddsCopyWith<$Res> {
  factory _$BoxOddsCopyWith(_BoxOdds value, $Res Function(_BoxOdds) _then) = __$BoxOddsCopyWithImpl;
@override @useResult
$Res call({
 String prize, double percent, Reward reward
});


@override $RewardCopyWith<$Res> get reward;

}
/// @nodoc
class __$BoxOddsCopyWithImpl<$Res>
    implements _$BoxOddsCopyWith<$Res> {
  __$BoxOddsCopyWithImpl(this._self, this._then);

  final _BoxOdds _self;
  final $Res Function(_BoxOdds) _then;

/// Create a copy of BoxOdds
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? prize = null,Object? percent = null,Object? reward = null,}) {
  return _then(_BoxOdds(
prize: null == prize ? _self.prize : prize // ignore: cast_nullable_to_non_nullable
as String,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as double,reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as Reward,
  ));
}

/// Create a copy of BoxOdds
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
mixin _$OpenedBox {

 Reward get reward; Progress get progress;/// Why the prize is coins instead, when it is.
 String? get note;
/// Create a copy of OpenedBox
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpenedBoxCopyWith<OpenedBox> get copyWith => _$OpenedBoxCopyWithImpl<OpenedBox>(this as OpenedBox, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OpenedBox;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpenedBox&&(identical(other.reward, _this.reward) || other.reward == _this.reward)&&(identical(other.progress, _this.progress) || other.progress == _this.progress)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as OpenedBox;
  return Object.hash(runtimeType,_this.reward,_this.progress,_this.note);
}

@override
String toString() {
  final _this = this as OpenedBox;
  return 'OpenedBox(reward: ${_this.reward}, progress: ${_this.progress}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $OpenedBoxCopyWith<$Res>  {
  factory $OpenedBoxCopyWith(OpenedBox value, $Res Function(OpenedBox) _then) = _$OpenedBoxCopyWithImpl;
@useResult
$Res call({
 Reward reward, Progress progress, String? note
});


$RewardCopyWith<$Res> get reward;$ProgressCopyWith<$Res> get progress;

}
/// @nodoc
class _$OpenedBoxCopyWithImpl<$Res>
    implements $OpenedBoxCopyWith<$Res> {
  _$OpenedBoxCopyWithImpl(this._self, this._then);

  final OpenedBox _self;
  final $Res Function(OpenedBox) _then;

/// Create a copy of OpenedBox
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reward = null,Object? progress = null,Object? note = freezed,}) {
  return _then(OpenedBox(
reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as Reward,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as Progress,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of OpenedBox
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RewardCopyWith<$Res> get reward {
  
  return $RewardCopyWith<$Res>(_self.reward, (value) {
    return _then(_self.copyWith(reward: value));
  });
}/// Create a copy of OpenedBox
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProgressCopyWith<$Res> get progress {
  
  return $ProgressCopyWith<$Res>(_self.progress, (value) {
    return _then(_self.copyWith(progress: value));
  });
}
}


/// Adds pattern-matching-related methods to [OpenedBox].
extension OpenedBoxPatterns on OpenedBox {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpenedBox value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpenedBox() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpenedBox value)  $default,){
final _that = this;
switch (_that) {
case _OpenedBox():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpenedBox value)?  $default,){
final _that = this;
switch (_that) {
case _OpenedBox() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Reward reward,  Progress progress,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpenedBox() when $default != null:
return $default(_that.reward,_that.progress,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Reward reward,  Progress progress,  String? note)  $default,) {final _that = this;
switch (_that) {
case _OpenedBox():
return $default(_that.reward,_that.progress,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Reward reward,  Progress progress,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _OpenedBox() when $default != null:
return $default(_that.reward,_that.progress,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _OpenedBox implements OpenedBox {
  const _OpenedBox({required this.reward, required this.progress, this.note});
  

@override final  Reward reward;
@override final  Progress progress;
/// Why the prize is coins instead, when it is.
@override final  String? note;

/// Create a copy of OpenedBox
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpenedBoxCopyWith<_OpenedBox> get copyWith => __$OpenedBoxCopyWithImpl<_OpenedBox>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenedBox&&(identical(other.reward, reward) || other.reward == reward)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reward,progress,note);
}

@override
String toString() {
    return 'OpenedBox(reward: $reward, progress: $progress, note: $note)';
}


}

/// @nodoc
abstract mixin class _$OpenedBoxCopyWith<$Res> implements $OpenedBoxCopyWith<$Res> {
  factory _$OpenedBoxCopyWith(_OpenedBox value, $Res Function(_OpenedBox) _then) = __$OpenedBoxCopyWithImpl;
@override @useResult
$Res call({
 Reward reward, Progress progress, String? note
});


@override $RewardCopyWith<$Res> get reward;@override $ProgressCopyWith<$Res> get progress;

}
/// @nodoc
class __$OpenedBoxCopyWithImpl<$Res>
    implements _$OpenedBoxCopyWith<$Res> {
  __$OpenedBoxCopyWithImpl(this._self, this._then);

  final _OpenedBox _self;
  final $Res Function(_OpenedBox) _then;

/// Create a copy of OpenedBox
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reward = null,Object? progress = null,Object? note = freezed,}) {
  return _then(_OpenedBox(
reward: null == reward ? _self.reward : reward // ignore: cast_nullable_to_non_nullable
as Reward,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as Progress,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of OpenedBox
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RewardCopyWith<$Res> get reward {
  
  return $RewardCopyWith<$Res>(_self.reward, (value) {
    return _then(_self.copyWith(reward: value));
  });
}/// Create a copy of OpenedBox
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProgressCopyWith<$Res> get progress {
  
  return $ProgressCopyWith<$Res>(_self.progress, (value) {
    return _then(_self.copyWith(progress: value));
  });
}
}

// dart format on
