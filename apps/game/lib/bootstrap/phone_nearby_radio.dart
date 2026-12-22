import 'package:flutter/services.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';

/// Nearby Connections, by way of `NearbyRadio.kt`. Only Android has it.
final class PhoneNearbyRadio implements NearbyRadio {
  const PhoneNearbyRadio();

  static const _calls = MethodChannel('game_night/nearby_radio');
  static const _events = EventChannel('game_night/nearby_radio/events');

  @override
  Future<NearbyAccess> access() => _access('access');
  @override
  Future<NearbyAccess> askAccess() => _access('askAccess');

  Future<NearbyAccess> _access(String method) async =>
      NearbyAccess.values.byName((await _calls.invokeMethod<String>(method))!);

  @override
  Stream<RadioEvent> get events => _events
      .receiveBroadcastStream()
      .map((event) => _event((event as Map).cast()))
      .where((event) => event != null)
      .cast();

  static RadioEvent? _event(Map<String, Object?> event) {
    final phone = event['phone']! as String;
    return switch (event['what']) {
      'found' => RadioFound(phone, event['name']! as String),
      'lost' => RadioLost(phone),
      'connected' => RadioConnected(
        phone,
        cameToUs: event['cameToUs']! as bool,
      ),
      'heard' => RadioHeard(phone, event['bytes']! as Uint8List),
      'closed' => RadioClosed(phone),
      _ => null,
    };
  }

  @override
  Future<void> show(String name) => _calls.invokeMethod('show', {'name': name});
  @override
  Future<void> stopShowing() => _calls.invokeMethod('stopShowing');
  @override
  Future<void> look() => _calls.invokeMethod('look');
  @override
  Future<void> stopLooking() => _calls.invokeMethod('stopLooking');
  @override
  Future<void> connect(String phone) =>
      _calls.invokeMethod('connect', {'phone': phone});
  @override
  Future<void> send(String phone, Uint8List bytes) =>
      _calls.invokeMethod('send', {'phone': phone, 'bytes': bytes});
  @override
  Future<void> disconnect(String phone) =>
      _calls.invokeMethod('disconnect', {'phone': phone});
}
