import 'dart:convert';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A [Backend] whose server is [answer].
Backend fakeBackend(
  Future<http.Response> Function(http.Request request) answer, {
  Duration timeout = const Duration(seconds: 2),
}) => Backend.connect(
  const BackendConfig(url: 'http://test.local', anonKey: 'key'),
  httpClient: MockClient(answer),
  timeout: timeout,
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
