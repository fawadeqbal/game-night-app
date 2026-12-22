import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/nearby/nearby_transport.dart';
import 'package:meta/meta.dart';

/// What a phone tells of its player, only to phones held close to it.
@immutable
final class CloseCard {
  const CloseCard({required this.userId, required this.name});

  final String userId;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is CloseCard && other.userId == userId && other.name == name;
  @override
  int get hashCode => Object.hash(userId, name);
}

/// A phone that is held close right now.
@immutable
final class ClosePhone {
  const ClosePhone(this.code, this.card);

  /// Its name for a few minutes. It says nothing about the player.
  final String code;
  final CloseCard card;

  @override
  bool operator ==(Object other) =>
      other is ClosePhone && other.code == code && other.card == card;
  @override
  int get hashCode => Object.hash(code, card);
}

/// Finds the phone a player holds next to this one. It makes the introduction
/// and no more: the game goes on over the internet or a [NearbyTransport].
///
/// How close is a guess, so it decides who is shown, never who is connected.
abstract interface class ProximityFinder {
  Future<NearbyAccess> access();

  /// Asks the player. Nothing is asked when there is no need to.
  Future<NearbyAccess> askAccess();

  /// Lets phones held close see [card], and tells which those are, the closest
  /// first, now and whenever that changes. It stops with its one listener. A
  /// failure is why it can't look.
  Stream<Result<List<ClosePhone>>> around(CloseCard card);

  /// What phones say with [tell]. Only those that are close are heard.
  Stream<(ClosePhone, NearbyNote)> get notes;

  /// Phones that were knocked against this one: both felt it at the same
  /// moment. That finds the right one when several are close.
  Stream<ClosePhone> get bumps;

  /// Whether it arrived.
  Future<bool> tell(ClosePhone phone, NearbyNote note);
}
