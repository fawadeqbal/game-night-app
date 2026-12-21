// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reward.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LookId {

 String get kind; String get id;
/// Create a copy of LookId
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LookIdCopyWith<LookId> get copyWith => _$LookIdCopyWithImpl<LookId>(this as LookId, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LookId;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LookId&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.id, _this.id) || other.id == _this.id));
}


@override
int get hashCode {
  final _this = this as LookId;
  return Object.hash(runtimeType,_this.kind,_this.id);
}



}

/// @nodoc
abstract mixin class $LookIdCopyWith<$Res>  {
  factory $LookIdCopyWith(LookId value, $Res Function(LookId) _then) = _$LookIdCopyWithImpl;
@useResult
$Res call({
 String kind, String id
});




}
/// @nodoc
class _$LookIdCopyWithImpl<$Res>
    implements $LookIdCopyWith<$Res> {
  _$LookIdCopyWithImpl(this._self, this._then);

  final LookId _self;
  final $Res Function(LookId) _then;

/// Create a copy of LookId
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? id = null,}) {
  return _then(LookId(
null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LookId].
extension LookIdPatterns on LookId {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LookId value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LookId() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LookId value)  $default,){
final _that = this;
switch (_that) {
case _LookId():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LookId value)?  $default,){
final _that = this;
switch (_that) {
case _LookId() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String kind,  String id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LookId() when $default != null:
return $default(_that.kind,_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String kind,  String id)  $default,) {final _that = this;
switch (_that) {
case _LookId():
return $default(_that.kind,_that.id);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String kind,  String id)?  $default,) {final _that = this;
switch (_that) {
case _LookId() when $default != null:
return $default(_that.kind,_that.id);case _:
  return null;

}
}

}

/// @nodoc


class _LookId extends LookId {
  const _LookId(this.kind, this.id): super._();
  

@override final  String kind;
@override final  String id;

/// Create a copy of LookId
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LookIdCopyWith<_LookId> get copyWith => __$LookIdCopyWithImpl<_LookId>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LookId&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,id);
}



}

/// @nodoc
abstract mixin class _$LookIdCopyWith<$Res> implements $LookIdCopyWith<$Res> {
  factory _$LookIdCopyWith(_LookId value, $Res Function(_LookId) _then) = __$LookIdCopyWithImpl;
@override @useResult
$Res call({
 String kind, String id
});




}
/// @nodoc
class __$LookIdCopyWithImpl<$Res>
    implements _$LookIdCopyWith<$Res> {
  __$LookIdCopyWithImpl(this._self, this._then);

  final _LookId _self;
  final $Res Function(_LookId) _then;

/// Create a copy of LookId
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? id = null,}) {
  return _then(_LookId(
null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$Reward {

 Money get money;/// Consumables by id, such as `freeze` or `box_gold`.
 Map<String, int> get items; LookId? get look;
/// Create a copy of Reward
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RewardCopyWith<Reward> get copyWith => _$RewardCopyWithImpl<Reward>(this as Reward, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Reward;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Reward&&(identical(other.money, _this.money) || other.money == _this.money)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.look, _this.look) || other.look == _this.look));
}


@override
int get hashCode {
  final _this = this as Reward;
  return Object.hash(runtimeType,_this.money,const DeepCollectionEquality().hash(_this.items),_this.look);
}

@override
String toString() {
  final _this = this as Reward;
  return 'Reward(money: ${_this.money}, items: ${_this.items}, look: ${_this.look})';
}


}

/// @nodoc
abstract mixin class $RewardCopyWith<$Res>  {
  factory $RewardCopyWith(Reward value, $Res Function(Reward) _then) = _$RewardCopyWithImpl;
@useResult
$Res call({
 Money money, Map<String, int> items, LookId? look
});


$MoneyCopyWith<$Res> get money;$LookIdCopyWith<$Res>? get look;

}
/// @nodoc
class _$RewardCopyWithImpl<$Res>
    implements $RewardCopyWith<$Res> {
  _$RewardCopyWithImpl(this._self, this._then);

  final Reward _self;
  final $Res Function(Reward) _then;

/// Create a copy of Reward
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? money = null,Object? items = null,Object? look = freezed,}) {
  return _then(Reward(
money: null == money ? _self.money : money // ignore: cast_nullable_to_non_nullable
as Money,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as Map<String, int>,look: freezed == look ? _self.look : look // ignore: cast_nullable_to_non_nullable
as LookId?,
  ));
}
/// Create a copy of Reward
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get money {
  
  return $MoneyCopyWith<$Res>(_self.money, (value) {
    return _then(_self.copyWith(money: value));
  });
}/// Create a copy of Reward
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LookIdCopyWith<$Res>? get look {
    if (_self.look == null) {
    return null;
  }

  return $LookIdCopyWith<$Res>(_self.look!, (value) {
    return _then(_self.copyWith(look: value));
  });
}
}


/// Adds pattern-matching-related methods to [Reward].
extension RewardPatterns on Reward {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Reward value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Reward() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Reward value)  $default,){
final _that = this;
switch (_that) {
case _Reward():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Reward value)?  $default,){
final _that = this;
switch (_that) {
case _Reward() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Money money,  Map<String, int> items,  LookId? look)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Reward() when $default != null:
return $default(_that.money,_that.items,_that.look);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Money money,  Map<String, int> items,  LookId? look)  $default,) {final _that = this;
switch (_that) {
case _Reward():
return $default(_that.money,_that.items,_that.look);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Money money,  Map<String, int> items,  LookId? look)?  $default,) {final _that = this;
switch (_that) {
case _Reward() when $default != null:
return $default(_that.money,_that.items,_that.look);case _:
  return null;

}
}

}

/// @nodoc


class _Reward implements Reward {
  const _Reward({this.money = const Money(),  Map<String, int> items = const <String, int>{}, this.look}): _items = items;
  

@override@JsonKey() final  Money money;
/// Consumables by id, such as `freeze` or `box_gold`.
 final  Map<String, int> _items;
/// Consumables by id, such as `freeze` or `box_gold`.
@override@JsonKey() Map<String, int> get items {
  if (_items is EqualUnmodifiableMapView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_items);
}

@override final  LookId? look;

/// Create a copy of Reward
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RewardCopyWith<_Reward> get copyWith => __$RewardCopyWithImpl<_Reward>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Reward&&(identical(other.money, money) || other.money == money)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.look, look) || other.look == look));
}


@override
int get hashCode {
    return Object.hash(runtimeType,money,const DeepCollectionEquality().hash(_items),look);
}

@override
String toString() {
    return 'Reward(money: $money, items: $items, look: $look)';
}


}

/// @nodoc
abstract mixin class _$RewardCopyWith<$Res> implements $RewardCopyWith<$Res> {
  factory _$RewardCopyWith(_Reward value, $Res Function(_Reward) _then) = __$RewardCopyWithImpl;
@override @useResult
$Res call({
 Money money, Map<String, int> items, LookId? look
});


@override $MoneyCopyWith<$Res> get money;@override $LookIdCopyWith<$Res>? get look;

}
/// @nodoc
class __$RewardCopyWithImpl<$Res>
    implements _$RewardCopyWith<$Res> {
  __$RewardCopyWithImpl(this._self, this._then);

  final _Reward _self;
  final $Res Function(_Reward) _then;

/// Create a copy of Reward
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? money = null,Object? items = null,Object? look = freezed,}) {
  return _then(_Reward(
money: null == money ? _self.money : money // ignore: cast_nullable_to_non_nullable
as Money,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as Map<String, int>,look: freezed == look ? _self.look : look // ignore: cast_nullable_to_non_nullable
as LookId?,
  ));
}

/// Create a copy of Reward
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MoneyCopyWith<$Res> get money {
  
  return $MoneyCopyWith<$Res>(_self.money, (value) {
    return _then(_self.copyWith(money: value));
  });
}/// Create a copy of Reward
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LookIdCopyWith<$Res>? get look {
    if (_self.look == null) {
    return null;
  }

  return $LookIdCopyWith<$Res>(_self.look!, (value) {
    return _then(_self.copyWith(look: value));
  });
}
}

// dart format on
