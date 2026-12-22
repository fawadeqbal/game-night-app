import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/bootstrap/phone_nearby_radio.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final phone =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const radio = PhoneNearbyRadio();

  test('reads what Android tells', () async {
    phone.setMockStreamHandler(
      const EventChannel('game_night/nearby_radio/events'),
      MockStreamHandler.inline(
        onListen: (_, sink) => <Map<String, Object?>>[
          {'what': 'found', 'phone': 'X', 'name': 'Ali'},
          {'what': 'from tomorrow', 'phone': 'X'},
          {'what': 'connected', 'phone': 'X', 'cameToUs': true},
          {
            'what': 'heard',
            'phone': 'X',
            'bytes': Uint8List.fromList([7]),
          },
          {'what': 'closed', 'phone': 'X'},
        ].forEach(sink.success),
      ),
    );
    expect(await radio.events.take(4).toList(), [
      isA<RadioFound>().having((it) => it.name, 'name', 'Ali'),
      isA<RadioConnected>().having((it) => it.cameToUs, 'cameToUs', isTrue),
      isA<RadioHeard>().having((it) => it.bytes, 'bytes', [7]),
      isA<RadioClosed>(),
    ]);
  });

  test('asks Android in its words', () async {
    final calls = <MethodCall>[];
    phone.setMockMethodCallHandler(
      const MethodChannel('game_night/nearby_radio'),
      (call) async {
        calls.add(call);
        return call.method == 'askAccess' ? 'refused' : null;
      },
    );
    expect(await radio.askAccess(), NearbyAccess.refused);
    await radio.send('X', Uint8List(3));
    expect(calls.last.arguments, {'phone': 'X', 'bytes': Uint8List(3)});
  });
}
