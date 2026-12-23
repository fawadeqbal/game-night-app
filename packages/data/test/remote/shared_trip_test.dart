import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  /// The functions that were called, each as a request of its own.
  late List<String> trips;

  /// What `read_many` answers to these names.
  late http.Response Function(http.Request request, List<String> names) many;

  late Backend backend;

  setUp(() {
    trips = [];
    many = (request, names) => json(request, {
      for (final name in names) name: {'ok': 'shared $name'},
    });
    backend = fakeBackend((request) async {
      final name = request.url.pathSegments.last;
      trips.add(name);
      if (name != 'read_many') return json(request, 'own $name');
      return many(
        request,
        (bodyOf(request)['p_names']! as List).cast<String>(),
      );
    });
  });

  Future<Result<String>> ask(
    String name, [
    Map<String, Object?> params = const {},
  ]) => backend
      .kept(name, params: params, decode: (json) => json! as String)
      .load();

  test('questions of the same moment share one trip', () async {
    final answers = await Future.wait([
      ask('store'),
      ask('my_progress'),
      ask('store'),
    ]);
    expect(trips, ['read_many']);
    expect(answers.map((a) => a.value), [
      'shared store',
      'shared my_progress',
      'shared store',
    ]);
  });

  test('one question goes by itself', () async {
    expect((await ask('store')).value, 'own store');
    expect((await ask('store')).value, 'own store');
    expect(trips, ['store', 'store']);
  });

  test('with parameters, or not known to read_many, it goes alone', () async {
    await Future.wait([
      ask('store'),
      ask('club_card', {'p_club': 'c1'}),
      ask('box_odds'),
    ]);
    expect(trips, unorderedEquals(['store', 'club_card', 'box_odds']));
  });

  test('one refusal is only for who asked', () async {
    many = (request, names) => json(request, {
      'store': {'ok': 'open'},
      'my_ranked': {
        'error': {'code': 'P0001', 'message': 'Ranked is closed'},
      },
    });
    final [store, ranked] = await Future.wait([ask('store'), ask('my_ranked')]);
    expect(store.value, 'open');
    expect(ranked.failure, isA<RuleFailure>());
  });

  test('an answer that is left out is asked for by itself', () async {
    many = (request, names) => json(request, {
      'store': {'ok': 'open'},
    });
    final [store, prices] = await Future.wait([
      ask('store'),
      ask('game_prices'),
    ]);
    expect(store.value, 'open');
    expect(prices.value, 'own game_prices');
  });

  test('a server without read_many is asked one by one from then on', () async {
    many = (request, _) =>
        json(request, {'code': 'PGRST202', 'message': 'no function'}, 404);
    for (var n = 0; n < 2; n++) {
      final answers = await Future.wait([ask('store'), ask('my_progress')]);
      expect(answers.map((a) => a.value), ['own store', 'own my_progress']);
    }
    expect(trips.where((name) => name == 'read_many'), hasLength(1));
  });

  test('no connection is a NetworkFailure for all', () async {
    many = (_, _) => throw http.ClientException('offline');
    final answers = await Future.wait([ask('store'), ask('my_progress')]);
    expect(answers.map((a) => a.failure), everyElement(isA<NetworkFailure>()));
    expect(trips, ['read_many']);
  });
}
