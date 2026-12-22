import 'dart:typed_data';

import 'package:gn_domain/gn_domain.dart';

/// Something the radio tells. [phone] is its own word for another phone.
sealed class RadioEvent {
  const RadioEvent(this.phone);

  final String phone;
}

/// A phone that shows [name].
final class RadioFound extends RadioEvent {
  const RadioFound(super.phone, this.name);

  final String name;
}

final class RadioLost extends RadioEvent {
  const RadioLost(super.phone);
}

/// Bytes go both ways from here on.
final class RadioConnected extends RadioEvent {
  const RadioConnected(super.phone, {required this.cameToUs});

  final bool cameToUs;
}

final class RadioHeard extends RadioEvent {
  const RadioHeard(super.phone, this.bytes);

  final Uint8List bytes;
}

/// The connection is over, or there was never one.
final class RadioClosed extends RadioEvent {
  const RadioClosed(super.phone);
}

/// Android's Nearby Connections: Bluetooth and Wi-Fi straight from phone to
/// phone, whichever works, with no network around.
abstract interface class NearbyRadio {
  Future<NearbyAccess> access();
  Future<NearbyAccess> askAccess();

  Stream<RadioEvent> get events;

  /// Shows [name] and lets other phones connect. Again with another name
  /// changes it.
  Future<void> show(String name);
  Future<void> stopShowing();

  Future<void> look();
  Future<void> stopLooking();

  Future<void> connect(String phone);

  /// At most [mostBytes] at once. They arrive whole and in order.
  Future<void> send(String phone, Uint8List bytes);
  Future<void> disconnect(String phone);

  static const mostBytes = 32 * 1024;
}
