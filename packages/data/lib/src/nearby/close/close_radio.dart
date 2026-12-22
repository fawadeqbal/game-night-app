import 'dart:typed_data';

import 'package:gn_domain/gn_domain.dart';

sealed class CloseEvent {
  const CloseEvent();
}

/// A phone that shows [code]. It comes several times a second, with how strong
/// it is in dBm: about -40 side by side, -80 across a room.
final class CloseSeen extends CloseEvent {
  const CloseSeen(this.code, this.strength);

  final String code;
  final int strength;
}

/// Bytes another phone handed over. The radio doesn't know which one.
final class CloseHeard extends CloseEvent {
  const CloseHeard(this.bytes);

  final Uint8List bytes;
}

/// Something knocked against this phone just now, perhaps another phone.
final class CloseKnocked extends CloseEvent {
  const CloseKnocked();
}

/// Bluetooth as both Android and iPhone have it: a phone shows eight letters,
/// sees those of others, and hands them a few bytes at a time.
abstract interface class CloseRadio {
  Future<NearbyAccess> access();
  Future<NearbyAccess> askAccess();

  Stream<CloseEvent> get events;

  /// Shows [code] and looks for others. Again with another code changes it.
  Future<void> start(String code);
  Future<void> stop();

  /// Hands [bytes] to the phone that shows [code], at most [mostBytes] and one
  /// call at a time for each phone. Throws when they didn't arrive.
  Future<void> say(String code, Uint8List bytes);

  /// More doesn't fit between every pair of phones.
  static const mostBytes = 150;
}
