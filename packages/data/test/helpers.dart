import 'dart:convert';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A [Backend] whose server is [answer].
Backend fakeBackend(
  Future<http.Response> Function(http.Request request) answer, {
  Duration timeout = const Duration(seconds: 2),
  LocalCopies? copies,
}) => Backend.connect(
  const BackendConfig(url: 'http://test.local', anonKey: 'key'),
  httpClient: MockClient(answer),
  timeout: timeout,
  copies: copies,
);

/// What [request] sent, read as JSON.
Map<String, Object?> bodyOf(http.Request request) =>
    (jsonDecode(request.body) as Map).cast();

/// A JSON answer that keeps [request], as Postgrest needs it.
http.Response json(http.Request request, Object? body, [int status = 200]) =>
    http.Response(
      jsonEncode(body),
      status,
      request: request,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

extension FailureOf<T> on Result<T> {
  Failure get failure => fold((v) => throw StateError('was Ok($v)'), (f) => f);

  T get value => fold((v) => v, (f) => throw StateError('was Err($f)'));
}

/// A user as the sign-in server sends them.
Map<String, Object?> userWithId(String id) => {
  'id': id,
  'aud': 'authenticated',
  'created_at': '2026-01-01T00:00:00Z',
  'app_metadata': <String, Object?>{},
  'user_metadata': <String, Object?>{},
  'is_anonymous': false,
};

/// A session for [user] that lasts long after these tests, or has [expired].
Map<String, Object?> sessionOf(
  Map<String, Object?> user, {
  bool expired = false,
}) {
  final now = DateTime.utc(2026).millisecondsSinceEpoch ~/ 1000;
  final exp = expired ? now - 9000 : now + 100 * 365 * 86400;
  String part(Object v) =>
      base64Url.encode(utf8.encode(jsonEncode(v))).replaceAll('=', '');
  return {
    'access_token':
        '${part({'alg': 'HS256'})}.${part({'exp': exp, 'sub': user['id']})}.x',
    'refresh_token': 'r1',
    'token_type': 'bearer',
    'expires_in': 3600,
    'user': user,
  };
}
