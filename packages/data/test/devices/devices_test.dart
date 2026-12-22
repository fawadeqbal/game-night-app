import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  late LocalDatabase database;
  late List<Map<String, Object?>> sent;
  var status = 200;

  setUp(() {
    database = LocalDatabase.inMemory();
    sent = [];
    status = 200;
  });
  tearDown(() => database.close());

  Future<(Backend, SupabaseDevicesRepository)> phone({
    DeviceFacts facts = const DeviceFacts(platform: DevicePlatform.android),
    String player = 'ali',
  }) async {
    final backend = fakeBackend((request) async {
      if (!request.url.path.endsWith('/device_seen')) {
        return json(request, sessionOf(userWithId(player)));
      }
      sent.add(bodyOf(request));
      return status == 200
          ? http.Response('', 204, request: request)
          : json(request, {'message': 'no'}, status);
    });
    return (
      backend,
      SupabaseDevicesRepository(
        backend,
        SettingsStore(database),
        () async => facts,
      ),
    );
  }

  Future<void> signIn(Backend backend) =>
      backend.client.auth.signInWithPassword(email: 'a@b.c', password: 'x');

  test('sends what the privacy page lists, and nothing else', () async {
    final (backend, devices) = await phone(
      facts: const DeviceFacts(
        platform: DevicePlatform.android,
        brand: 'samsung',
        model: 'SM-A546E',
        system: '16',
        appVersion: '1.4.1',
        appBuild: '38',
        language: 'ur-PK',
        timeZone: 'Asia/Karachi',
        screen: (1080, 2340),
        memory: 7500,
      ),
    );
    await signIn(backend);
    expect(await devices.tell(), isA<Ok<void>>());
    expect(sent.single['p'], {
      'platform': 'android',
      'brand': 'samsung',
      'model': 'SM-A546E',
      'os': '16',
      'version': '1.4.1',
      'build': '38',
      'language': 'ur-PK',
      'zone': 'Asia/Karachi',
      'screen': '1080 × 2340',
      'memory': 7500,
      'tablet': false,
      'emulator': false,
    });
  });

  test('once per start, with the same install after the next one', () async {
    final (backend, devices) = await phone();
    await devices.tell();
    expect(sent, isEmpty, reason: 'nobody is signed in');
    await signIn(backend);
    await devices.tell();
    await devices.tell();
    expect(sent, hasLength(1));
    final (again, next) = await phone();
    await signIn(again);
    await next.tell();
    expect(sent, hasLength(2));
    expect(sent.last['p_install'], sent.first['p_install']);
  });

  test('tries again after a failure', () async {
    final (backend, devices) = await phone();
    await signIn(backend);
    status = 500;
    expect(await devices.tell(), isA<Err<void>>());
    status = 200;
    await devices.tell();
    expect(sent, hasLength(2));
  });
}
