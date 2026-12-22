import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  const relay = {
    'urls': ['turn:relay:3478'],
    'username': 'me',
    'credential': 'secret',
  };
  const finder = {'urls': 'stun:finder:3478'};

  Future<Result<List<VoiceServer>>> ask(
    http.Response Function(http.Request request) relays,
  ) => SupabaseVoiceServersRepository(
    fakeBackend(
      (request) async => request.url.path == '/functions/v1/voice-ice'
          ? relays(request)
          : json(request, [finder]),
    ),
  ).all();

  test('uses the relay where there is one', () async {
    final servers = await ask((request) => json(request, [finder, relay]));
    expect(servers.value.map((server) => server.isRelay), [false, true]);
    expect(servers.value.last.urls, ['turn:relay:3478']);
    expect(servers.value.last.credential, 'secret');
  });

  test('falls back to the list of the database', () async {
    for (final status in [200, 503]) {
      final servers = await ask((request) => json(request, [], status));
      expect(servers.value.single.urls, ['stun:finder:3478']);
    }
  });
}
