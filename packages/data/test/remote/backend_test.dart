import 'dart:async';
import 'dart:convert';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  test('sends the params that are set and decodes the answer', () async {
    late http.Request sent;
    final backend = fakeBackend((r) async {
      sent = r;
      return json(r, {'coins': 40});
    });
    final result = await backend.rpc(
      'wallet',
      params: {'p_user': 'u1', 'p_before': null},
      decode: (j) => asJson(j)['coins']! as int,
    );
    expect(result.value, 40);
    expect(sent.url.path, '/rest/v1/rpc/wallet');
    expect(jsonDecode(sent.body), {'p_user': 'u1'});
  });

  test('a function without an answer is Ok', () async {
    final backend = fakeBackend(
      (r) async => http.Response('', 204, request: r),
    );
    expect((await backend.run('room_leave', {'p_room': 'r'})).isOk, isTrue);
  });

  test("the server's refusal is a RuleFailure with a stable code", () async {
    final backend = fakeBackend(
      (r) async =>
          json(r, {'code': 'P0001', 'message': 'You need 50 more coins'}, 400),
    );
    final failure = (await backend.run('item_buy')).failure as RuleFailure;
    expect(failure.code, 'you_need_n_more_coins');
    expect(failure.message, 'You need 50 more coins');
  });

  test('an answer that takes too long is a NetworkFailure', () async {
    final backend = fakeBackend(
      (_) => Completer<http.Response>().future,
      timeout: const Duration(milliseconds: 20),
    );
    expect((await backend.run('slow')).failure, isA<NetworkFailure>());
  });

  test('no connection is a NetworkFailure', () async {
    final backend = fakeBackend((_) => throw http.ClientException('offline'));
    expect((await backend.run('x')).failure, isA<NetworkFailure>());
  });

  test('an answer we cannot read never throws', () async {
    final backend = fakeBackend((r) async => json(r, [1, 2]));
    final result = await backend.rpc('x', decode: asJson);
    expect(result.failure, isA<UnexpectedFailure>());
  });
}
