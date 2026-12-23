import 'dart:async';
import 'dart:convert';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:http/http.dart' as http;

import '../helpers.dart';

/// The data layer of the app with everything around it made up: a server whose
/// answers are set by function name, a connection that can be cut, and players
/// who sign in and out.
final class FakeApp {
  FakeApp() {
    copies = LocalCopies(database, clock: clock);
    backend = fakeBackend(_answer, copies: copies);
  }

  final database = LocalDatabase.inMemory();
  final clock = FixedClock(DateTime.utc(2026, 12, 22, 12));
  final network = FakeConnectivity();
  final auth = FakePlayers();
  late final LocalCopies copies;
  late final Backend backend;

  /// What the server answers to a function or a table, by name. A function is
  /// called with what was sent.
  final answers = <String, Object? Function(Map<String, Object?> sent)>{};

  /// Every question the server got.
  final asked = <String>[];

  int timesAsked(String name) => asked.where((n) => n == name).length;

  Future<void> signIn(String id) async {
    await backend.client.auth.setInitialSession(
      jsonEncode(sessionOf(userWithId(id))),
    );
    auth.set(Account(id: id, isGuest: false));
  }

  Future<void> signOut() async {
    await backend.client.auth.signOut();
    auth.set(null);
  }

  Future<http.Response> _answer(http.Request request) async {
    if (!network.isOnline) throw http.ClientException('offline');
    if (request.url.path.contains('/auth/')) {
      return http.Response('', 204, request: request);
    }
    final name = request.url.pathSegments.last;
    if (name == 'read_many') return _answerMany(request);
    asked.add(name);
    final sent = {
      ...request.url.queryParameters,
      if (request.body.isNotEmpty) ...bodyOf(request),
    };
    final answer = answers[name];
    if (answer == null) return json(request, {'message': 'not here'}, 404);
    // On its way.
    await Future<void>.delayed(Duration.zero);
    final said = answer(sent);
    return said is Refusal
        ? json(request, {'message': said.message, 'code': said.code}, 400)
        : json(request, said);
  }

  /// Many questions in one trip. [asked] has each of them.
  Future<http.Response> _answerMany(http.Request request) async {
    final names = (bodyOf(request)['p_names']! as List).cast<String>();
    asked.addAll(names);
    await Future<void>.delayed(Duration.zero);
    return json(request, {
      for (final name in names)
        name: switch (answers[name]?.call(const {})) {
          Refusal(:final message, :final code) => {
            'error': {'message': message, 'code': code},
          },
          null => {
            'error': {'message': 'not here', 'code': '404'},
          },
          final said => {'ok': said},
        },
    });
  }

  Future<void> dispose() async {
    await backend.dispose();
    await copies.dispose();
    await database.close();
  }
}

/// The server saying no.
final class Refusal {
  const Refusal(this.message, {this.code = 'P0001'});

  final String message;
  final String code;
}

final class FakeConnectivity implements Connectivity {
  final _changes = StreamController<bool>.broadcast();

  @override
  bool isOnline = true;

  void set({required bool online}) {
    isOnline = online;
    _changes.add(online);
  }

  @override
  Stream<bool> watch() async* {
    yield isOnline;
    yield* _changes.stream;
  }
}

final class FakePlayers implements AuthRepository {
  final _changes = StreamController<Account?>.broadcast();

  @override
  Account? current;

  void set(Account? account) {
    current = account;
    _changes.add(account);
  }

  @override
  Stream<Account?> watch() async* {
    yield current;
    yield* _changes.stream;
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
