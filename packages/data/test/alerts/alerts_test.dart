import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  const address = AlertAddress(
    endpoint: 'https://push.example/1',
    publicKey: 'key',
    secret: 'secret',
  );

  test(
    'saves and removes where a browser takes them, as the web app does',
    () async {
      final sent = <Object>[];
      final alerts = SupabaseAlertsRepository(
        fakeBackend((request) async {
          sent.addAll([request.url.pathSegments.last, bodyOf(request)]);
          return http.Response('', 204, request: request);
        }),
      );
      expect(await alerts.save(address), isA<Ok<void>>());
      expect(await alerts.remove(address), isA<Ok<void>>());
      expect(sent, [
        'push_subscribe',
        {
          'p_endpoint': 'https://push.example/1',
          'p_p256dh': 'key',
          'p_auth': 'secret',
        },
        'push_unsubscribe',
        {'p_endpoint': 'https://push.example/1'},
      ]);
    },
  );

  test('says so when the server has none of it', () async {
    final alerts = SupabaseAlertsRepository(
      fakeBackend((request) async => json(request, {'message': 'no'}, 400)),
    );
    expect(await alerts.save(address), isA<Err<void>>());
  });
}
