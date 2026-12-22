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
    final takeDown = await const PhoneLocalNetwork().show(
      'near-1',
      port: 47810,
    );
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
    final seen = await const PhoneLocalNetwork().find().take(2).toList();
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
    expect(
      const PhoneLocalNetwork().find(),
      emitsError(isA<PlatformException>()),
    );
  });
}
