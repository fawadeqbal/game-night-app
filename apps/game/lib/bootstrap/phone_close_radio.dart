import 'package:flutter/services.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';

/// Bluetooth, by way of `CloseRadio.kt` and `CloseRadio.swift`.
final class PhoneCloseRadio implements CloseRadio {
  const PhoneCloseRadio();

  static const _calls = MethodChannel('game_night/close_radio');
  static const _events = EventChannel('game_night/close_radio/events');

  @override
  Future<NearbyAccess> access() => _access('access');
  @override
  Future<NearbyAccess> askAccess() => _access('askAccess');

  Future<NearbyAccess> _access(String method) async =>
      NearbyAccess.values.byName((await _calls.invokeMethod<String>(method))!);

  @override
  Stream<CloseEvent> get events => _events
      .receiveBroadcastStream()
      .map((event) => _event((event as Map).cast()))
      .where((event) => event != null)
      .cast();

  static CloseEvent? _event(Map<String, Object?> event) =>
      switch (event['what']) {
        'seen' => CloseSeen(
          event['code']! as String,
          event['strength']! as int,
        ),
        'heard' => CloseHeard(event['bytes']! as Uint8List),
        'knocked' => const CloseKnocked(),
        _ => null,
      };

  @override
  Future<void> start(String code) =>
      _calls.invokeMethod('start', {'code': code});
  @override
  Future<void> stop() => _calls.invokeMethod('stop');
  @override
  Future<void> say(String code, Uint8List bytes) =>
      _calls.invokeMethod('say', {'code': code, 'bytes': bytes});
}
