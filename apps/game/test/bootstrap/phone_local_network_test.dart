import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/bootstrap/phone_local_network.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final phone =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const plugin = MethodChannel('fr.skyost.bonsoir');
  final calls = <MethodCall>[];

  /// What the phone says once someone looks around.
  var events = <Map<String, Object?>>[];

  setUp(() {
    calls.clear();
    phone.setMockMethodCallHandler(plugin, (call) async {
      calls.add(call);
      if (call.method == 'discovery.initialize') {
        final id = (call.arguments as Map)['id'];
        phone.setMockStreamHandler(
          EventChannel('fr.skyost.bonsoir.discovery.$id'),
          MockStreamHandler.inline(
            onListen: (_, sink) => events.forEach(sink.success),
          ),
        );
      }
      return null;
    });
  });

  Map<String, Object?> event(String id, {List<String> at = const []}) => {
    'id': id,
    'service': {
      'service.name': 'near-1',
      'service.type': '_gamenight._tcp',
      'service.port': 47810,
      'service.hostAddresses': at,
      'service.attributes': <String, String>{},
    },
  };

  test('puts a table up and takes it down', () async {
    final takeDown = await PhoneLocalNetwork().show('near-1', port: 47810);
    await takeDown();
    expect(calls.map((call) => call.method), [
      'broadcast.initialize',
      'broadcast.start',
      'broadcast.stop',
    ]);
    expect(calls.first.arguments, containsPair('service.port', 47810));
  });

  test('finds a table, asks where it is and sees it go', () async {
    events = [
      event('discoveryServiceFound'),
      event('discoveryServiceResolved', at: ['192.168.4.20']),
      event('discoveryServiceLost'),
    ];
    final seen = await PhoneLocalNetwork().find().take(2).toList();
    expect(seen.first.single.addresses, ['192.168.4.20']);
    expect(seen.first.single.port, 47810);
    expect(seen.last, isEmpty);
    expect(
      calls.map((call) => call.method),
      containsAll(<String>['discovery.resolveService', 'discovery.stop']),
    );
  });

  test('says so when the phone does not allow it', () {
    phone.setMockMethodCallHandler(
      plugin,
      (_) async => throw PlatformException(code: 'denied'),
    );
    expect(PhoneLocalNetwork().find(), emitsError(isA<PlatformException>()));
  });

  group('on Android', () {
    const route = MethodChannel('game_night/wifi_route');
    final asked = <String>[];

    setUp(() {
      asked.clear();
      phone.setMockMethodCallHandler(route, (call) async {
        asked.add(call.method);
        return call.method == 'router' ? '192.168.43.1' : null;
      });
    });

    test('the router is that of the Wi-Fi', () async {
      final network = PhoneLocalNetwork(hasWifiRoute: true);
      expect(await network.router(), '192.168.43.1');
    });

    test('goes over the Wi-Fi until the last one is done', () async {
      final network = PhoneLocalNetwork(hasWifiRoute: true);
      final first = Completer<int>();
      final second = Completer<int>();
      final all = Future.wait([
        network.overWifi(() => first.future),
        network.overWifi(() => second.future),
      ]);
      first.complete(1);
      await pumpEventQueue();
      expect(asked, ['useWifi']);
      second.complete(2);
      expect(await all, [1, 2]);
      expect(asked, ['useWifi', 'useAny']);
    });

    test('lets go of the Wi-Fi when nobody answers', () async {
      final network = PhoneLocalNetwork(hasWifiRoute: true);
      await expectLater(
        network.overWifi<void>(() async => throw StateError('nobody')),
        throwsStateError,
      );
      expect(asked, ['useWifi', 'useAny']);
    });
  });
}
