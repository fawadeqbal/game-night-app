import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../helpers.dart';
import '../sample_answers.dart';
import 'fake_app.dart';

/// The server, which outlives every start of the app.
final class _Server {
  String dice = 'gold';
  final friends = <Map<String, Object?>>[
    {
      'friendship_id': 'f1',
      'user_id': 'sara',
      'name': 'Sara',
      'relation': 'received',
      'since': '2026-12-01T00:00:00Z',
      'games_together': 4,
    },
  ];
  final actions = <String>[];

  Object? answer(String name, Map<String, Object?> sent) {
    switch (name) {
      case 'read_many':
        return {
          for (final name in (sent['p_names']! as List).cast<String>())
            name: {'ok': answer(name, const {})},
        };
      case 'my_progress':
        return {
          ...progressAnswer(coins: 40),
          'equipped': {'dice': dice},
        };
      case 'friends_list':
        return friends;
      // What waited is sent as an action with its own id.
      case 'act_once':
        final action = sent['p_action']! as String;
        actions.add(action);
        answer(action, sent['p_params']! as Map<String, Object?>);
        return true;
      case 'shop_equip':
        dice = sent['p_id']! as String;
        return answer('my_progress', const {});
      case 'friend_respond':
        friends.single['relation'] = 'friend';
        return null;
    }
    return null;
  }
}

/// The app from opening to being closed by the phone, on the same storage as
/// the time before.
final class _Run {
  _Run._(this._server, this.database, this._sessions, this.network);

  static Future<_Run> open(
    _Server server,
    File file,
    SessionStore sessions, {
    required bool online,
  }) async {
    final run = _Run._(
      server,
      await LocalDatabase.open(file.path),
      sessions,
      FakeConnectivity()..isOnline = online,
    );
    await run.auth.restore();
    return run..engine.start();
  }

  final _Server _server;
  final LocalDatabase database;
  final SessionStore _sessions;
  final FakeConnectivity network;

  late final copies = LocalCopies(database);
  late final backend = fakeBackend(_answer, copies: copies);
  late final auth = SupabaseAuthRepository(backend, _sessions);
  late final _sync = PlayerSync(backend);
  late final engine = _sync.engine(auth, network);
  late final progress = SupabaseProgressRepository(backend);
  late final store = SupabaseStoreRepository(backend);
  late final friends = SupabaseFriendsRepository(backend);

  Future<http.Response> _answer(http.Request request) async {
    if (!network.isOnline) throw http.ClientException('offline');
    return json(
      request,
      _server.answer(
        request.url.pathSegments.last,
        request.body.isEmpty ? const {} : bodyOf(request),
      ),
    );
  }

  Stream<int> get waiting => _sync.outbox.watchWaiting();

  Future<void> close() async {
    await engine.stop();
    await auth.dispose();
    await backend.dispose();
    await copies.dispose();
    await database.close();
  }
}

void main() {
  late Directory folder;
  late File file;
  late MemorySessionStore sessions;
  late _Server server;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() async {
    folder = Directory.systemTemp.createTempSync('gn_offline');
    file = File('${folder.path}/game_night.db');
    server = _Server();
    sessions = MemorySessionStore();
    await sessions.write(jsonEncode(sessionOf(userWithId('me'))));
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<_Run> open({required bool online}) =>
      _Run.open(server, file, sessions, online: online);

  Future<Progress> progressOf(_Run run) async =>
      (await run.progress
              .mine()
              .watch()
              .firstWhere((copy) => copy != null)
              .timeout(const Duration(seconds: 5)))!
          .value;

  Future<Relation> saraIn(_Run run) async =>
      (await run.friends
              .all()
              .watch()
              .firstWhere((copy) => copy != null)
              .timeout(const Duration(seconds: 5)))!
          .value
          .single
          .relation;

  test('a day without a connection, with the app closed in between', () async {
    // At home, online.
    final home = await open(online: true);
    expect((await progressOf(home)).equipped['dice'], 'gold');
    expect(await saraIn(home), Relation.received);
    await home.close();

    // On the plane: everything is there, and changes show at once.
    final plane = await open(online: false);
    expect(plane.auth.current?.id, 'me');
    expect((await progressOf(plane)).balance.coins, 40);
    await plane.store.wear(const LookId('dice', 'ruby'));
    await plane.friends.respond('f1', accept: true);
    expect((await progressOf(plane)).equipped['dice'], 'ruby');
    // The phone closes the app.
    await plane.close();
    expect(server.actions, isEmpty);

    // Opened again, still in the air.
    final later = await open(online: false);
    expect((await progressOf(later)).equipped['dice'], 'ruby');
    expect(await saraIn(later), Relation.friend);
    expect(await later.waiting.first, 2);

    // Landed.
    later.network.set(online: true);
    await later.waiting
        .firstWhere((count) => count == 0)
        .timeout(const Duration(seconds: 5));
    expect(server.actions, ['shop_equip', 'friend_respond']);
    expect(server.dice, 'ruby');
    expect((await progressOf(later)).equipped['dice'], 'ruby');
    expect(await saraIn(later), Relation.friend);
    await later.close();
  });

  test('signing out offline leaves nothing for the next player', () async {
    final home = await open(online: true);
    await progressOf(home);
    home.network.set(online: false);
    await home.store.wear(const LookId('dice', 'ruby'));
    await home.auth.signOut();
    await home.progress
        .mine()
        .watch()
        .firstWhere((copy) => copy == null)
        .timeout(const Duration(seconds: 5));
    expect(await home.waiting.first, 0);
    await home.close();

    final next = await open(online: false);
    expect(next.auth.current, isNull);
    expect(await next.progress.mine().watch().first, isNull);
    await next.close();
  });
}
