import 'dart:async';
import 'dart:io';

import 'package:bonsoir/bonsoir.dart';
import 'package:flutter/services.dart';
import 'package:gn_data/gn_data.dart';
import 'package:network_info_plus/network_info_plus.dart';

/// The local network as iPhone and Android offer it: Bonjour and NSD, which
/// know each other.
final class PhoneLocalNetwork implements LocalNetwork {
  PhoneLocalNetwork({bool? hasWifiRoute})
    : _hasWifiRoute = hasWifiRoute ?? Platform.isAndroid;

  /// `WifiRoute.kt`. iPhones reach the Wi-Fi in any case.
  final bool _hasWifiRoute;
  static const _route = MethodChannel('game_night/wifi_route');

  /// How much is going over the Wi-Fi now, and when that began.
  int _busy = 0;
  Future<void> _isOnWifi = Future.value();

  /// Also in `ios/Runner/Info.plist`, or iPhones find nothing.
  static const _type = '_gamenight._tcp';

  @override
  Future<Future<void> Function()> show(String name, {required int port}) async {
    final broadcast = BonsoirBroadcast(
      service: BonsoirService(name: name, type: _type, port: port),
    );
    await broadcast.initialize();
    await broadcast.start();
    return broadcast.stop;
  }

  @override
  Stream<List<NetworkSpot>> find() {
    final search = BonsoirDiscovery(type: _type);
    final spots = <String, NetworkSpot>{};
    StreamSubscription<BonsoirDiscoveryEvent>? events;
    // Closed by whoever listens.
    // ignore: close_sinks
    late final StreamController<List<NetworkSpot>> found;

    void onEvent(BonsoirDiscoveryEvent event) {
      switch (event) {
        case BonsoirDiscoveryServiceFoundEvent(:final service):
          unawaited(service.resolve(search.serviceResolver));
        case BonsoirDiscoveryServiceResolvedEvent(:final service) ||
            BonsoirDiscoveryServiceUpdatedEvent(:final service):
          final addresses = [...service.hostAddresses, ?service.hostname];
          if (addresses.isEmpty) return;
          spots[service.name] = (addresses: addresses, port: service.port);
          found.add([...spots.values]);
        case BonsoirDiscoveryServiceLostEvent(:final service):
          if (spots.remove(service.name) != null) {
            found.add([...spots.values]);
          }
        default:
      }
    }

    found = StreamController(
      onListen: () async {
        try {
          await search.initialize();
          events = search.eventStream!.listen(onEvent, onError: found.addError);
          await search.start();
        } on Object catch (error) {
          found.addError(error);
        }
      },
      onCancel: () async {
        await events?.cancel();
        if (search.isReady) await search.stop();
      },
    );
    return found.stream;
  }

  @override
  Future<String?> router() => _hasWifiRoute
      ? _route.invokeMethod<String>('router')
      : NetworkInfo().getWifiGatewayIP();

  @override
  Future<T> overWifi<T>(Future<T> Function() work) async {
    if (!_hasWifiRoute) return work();
    if (_busy++ == 0) _isOnWifi = _tell('useWifi');
    try {
      await _isOnWifi;
      return await work();
    } finally {
      if (--_busy == 0) await _tell('useAny');
    }
  }

  static Future<void> _tell(String method) async {
    try {
      await _route.invokeMethod<void>(method);
    } on PlatformException {
      // Then it goes the way Android prefers.
      return;
    }
  }
}
