import 'dart:convert';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../helpers.dart';

/// Enough of the sign-in server for these tests.
class FakeAuth {
  final requests = <http.Request>[];
  bool offline = false;
  Map<String, Object?> user = {
    'id': 'u1',
    'aud': 'authenticated',
    'created_at': '2026-01-01T00:00:00Z',
    'app_metadata': <String, Object?>{},
    'user_metadata': <String, Object?>{},
    'is_anonymous': false,
  };

  Map<String, Object?> session({bool expired = false}) {
    final now = DateTime.utc(2026).millisecondsSinceEpoch ~/ 1000;
    final exp = expired ? now - 9000 : now + 100 * 365 * 86400;
    String part(Object v) =>
        base64Url.encode(utf8.encode(jsonEncode(v))).replaceAll('=', '');
    return {
      'access_token':
          '${part({'alg': 'HS256'})}.${part({'exp': exp, 'sub': 'u1'})}.x',
      'refresh_token': 'r1',
      'token_type': 'bearer',
      'expires_in': 3600,
      'user': user,
    };
  }

  Future<http.Response> call(http.Request r) async {
    requests.add(r);
    if (offline) throw http.ClientException('offline');
    final body = r.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(r.body) as Map<String, dynamic>;
    switch (r.url.path) {
      case '/auth/v1/signup':
        user = {...user, 'is_anonymous': true, 'user_metadata': body['data']};
        return json(r, session());
      case '/auth/v1/otp':
        return json(r, <String, Object?>{});
      case '/auth/v1/verify':
        if (body['token'] != '123456') {
          return json(r, {
            'error_code': 'otp_expired',
            'code': 403,
            'msg': 'Token has expired or is invalid',
          }, 403);
        }
        user = {
          ...user,
          'is_anonymous': false,
          'email': body['email'],
          'new_email': null,
        };
        return json(r, session());
      case '/auth/v1/user':
        user = {
          ...user,
          'new_email': ?body['email'],
          'user_metadata': {
            ...user['user_metadata']! as Map,
            ...?body['data'] as Map?,
          },
        };
        return json(r, user);
      case '/auth/v1/logout':
        return http.Response('', 204, request: r);
    }
    return json(r, {'msg': 'not here'}, 404);
  }
}

void main() {
  late FakeAuth server;
  late MemorySessionStore store;
  late SupabaseAuthRepository auth;

  SupabaseAuthRepository open() => SupabaseAuthRepository(
    fakeBackend(server.call),
    store,
    clock: FixedClock(DateTime.utc(2026, 12, 21)),
  );

  setUp(() {
    server = FakeAuth();
    store = MemorySessionStore();
    auth = open();
  });
  tearDown(() => auth.dispose());

  test('signs in with an email code and keeps the session', () async {
    expect((await auth.sendCode(' Zara@B.co ')).isOk, isTrue);
    expect(bodyOf(server.requests.single)['email'], 'zara@b.co');
    final wrong = await auth.verifyCode(email: 'zara@b.co', code: '000000');
    expect((wrong.failure as AuthFailure).problem, AuthProblem.codeRejected);
    final ok = await auth.verifyCode(email: 'zara@b.co', code: '123456');
    expect(ok.value.step, AccountStep.needsName);
    expect((await auth.setName(' Zara ')).value.step, AccountStep.ready);
    await pumpEventQueue();
    expect(store.value, contains('Zara'));
  });

  test('a guest saves their progress and stays the same player', () async {
    final guest = (await auth.playAsGuest()).value;
    expect(guest.step, AccountStep.guest);
    expect(PlayerName.isGuestName(guest.name), isTrue);

    final sent = (await auth.sendUpgradeCode('zara@b.co')).value;
    expect(sent.step, AccountStep.codeSent);
    expect(sent.pendingEmail, 'zara@b.co');

    final saved = await auth.verifyUpgradeCode(
      email: 'zara@b.co',
      code: '123456',
    );
    expect(saved.value.id, guest.id);
    expect(saved.value.step, AccountStep.needsName);

    final done = (await auth.setName('Zara')).value;
    expect(done.step, AccountStep.ready);
    final sentData = bodyOf(server.requests.last)['data']! as Map;
    expect(sentData['upgrade'], 'done');
    expect(sentData['upgraded_at'], '2026-12-21T00:00:00.000Z');
  });

  test('opens signed in without a connection, even when expired', () async {
    server.user = {
      ...server.user,
      'user_metadata': {'name': 'Zara'},
    };
    store.value = jsonEncode(server.session(expired: true));
    server.offline = true;
    expect((await auth.restore())?.name, 'Zara');
    await pumpEventQueue();
    expect(auth.current?.name, 'Zara');
    expect(store.value, isNotNull);
  });

  test('a broken saved session means signing in again', () async {
    store.value = '{not json';
    expect(await auth.restore(), isNull);
    expect(store.value, isNull);
  });

  test('signs out offline and tells the listeners', () async {
    await auth.playAsGuest();
    final seen = <Account?>[];
    final sub = auth.watch().listen(seen.add);
    await pumpEventQueue();
    server.offline = true;
    await auth.signOut();
    await pumpEventQueue();
    expect(auth.current, isNull);
    expect(store.value, isNull);
    expect(seen.last, isNull);
    await sub.cancel();
  });
}
