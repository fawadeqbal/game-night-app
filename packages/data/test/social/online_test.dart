import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_data/src/social/supabase_online_repository.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:http/testing.dart';
import 'package:supabase/supabase.dart';
import 'package:test/test.dart';

import '../helpers.dart';
import 'fake_line.dart';

void main() {
  test('counts who is online, playing and searching, for each game', () {
    final online = onlineFrom({
      'a': [
        {'at': 1, 's': 'menu'},
        {'at': 2, 's': 'play', 'g': 'carrom'},
      ],
      'b': [
        {'at': 1, 's': 'cpu', 'g': 'snakes'},
      ],
      'c': [
        {'at': 1, 's': 'search', 'g': 'carrom'},
      ],
      'd': [
        {'at': 1, 's': 'lobby', 'g': 'kat', 'pub': true},
      ],
    });
    expect(online.count(), 4);
    expect(online.playing(), 2);
    expect(online.playing(game: GameKind.carrom), 1);
    expect(online.searching(game: GameKind.carrom), 1);
    expect(online.players['d']!.isPublic, isTrue);
  });

  test('takes anything a phone might send', () {
    final online = onlineFrom({
      'a': [
        {'at': 'soon', 's': 7, 'g': 'chess', 'pub': 'yes'},
      ],
      'b': [],
    });
    expect(online.players, {'a': const Doing(DoingWhat.menu)});
  });

  test('finds who has just changed their looks', () {
    final news = LooksNews();
    List<String> of(Map<String, List<Map<String, Object?>>> phones) =>
        news.of(phones, me: 'me', mine: 5);
    expect(
      of({
        'a': [
          {'at': 1},
        ],
        'b': [
          {'looks': 'now'},
        ],
      }),
      isEmpty,
    );
    final changed = {
      'a': [
        {'looks': 10},
      ],
    };
    expect(of(changed), ['a']);
    expect(of(changed), isEmpty);
    // Their other phone, with a clock that is behind.
    expect(
      of({
        'a': [
          {'looks': 10},
          {'looks': 7},
        ],
      }),
      ['a'],
    );
    expect(of(changed), isEmpty);
    // What this phone says itself is no news, but another of the player's is.
    expect(
      of({
        'me': [
          {'looks': 5},
        ],
      }),
      isEmpty,
    );
    expect(
      of({
        'me': [
          {'looks': 5},
          {'looks': 6},
        ],
      }),
      ['me'],
    );
  });

  test('being online counts as having been here, on every return', () async {
    final asked = <String>[];
    final backend = fakeBackend((request) async {
      asked.add(request.url.pathSegments.last);
      return json(request, true);
    });
    await backend.client.auth.recoverSession(
      jsonEncode(sessionOf(userWithId('ali'))),
    );
    final online = SupabaseOnlineRepository(backend, const SystemClock());
    for (final times in [1, 2]) {
      final watching = online.watch().listen((_) {});
      await pumpEventQueue();
      expect(asked, List.filled(times, 'seen'));
      await watching.cancel();
    }
    await backend.client.dispose();
  });

  group('the live line', () {
    late FakeLine line;
    late SupabaseOnlineRepository online;
    late List<Online?> heard;
    late StreamSubscription<Online?> watching;

    void watch() => watching = online.watch().listen(heard.add);

    /// A signed-in player's phone.
    SupabaseClient signIn() {
      final client = SupabaseClient(
        'http://test.local',
        'key',
        httpClient: MockClient((request) async => json(request, true)),
        realtimeClientOptions: RealtimeClientOptions(transport: line.connect),
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
          autoRefreshToken: false,
        ),
      );
      unawaited(
        client.auth.recoverSession(jsonEncode(sessionOf(userWithId('ali')))),
      );
      online = SupabaseOnlineRepository(Backend(client), const SystemClock());
      heard = [];
      return client;
    }

    /// Runs [body] while the player watches who is online.
    void live(void Function(FakeAsync time) body) => fakeAsync((time) {
      signIn();
      time.flushMicrotasks();
      watch();
      time.elapse(const Duration(milliseconds: 100));
      body(time);
      unawaited(watching.cancel());
      time.elapse(const Duration(minutes: 2));
    });

    void expectSara() => expect(heard.last?.players.keys, ['sara']);

    setUp(() => line = FakeLine());

    test('stays on one channel while all is well', () {
      live((time) {
        time.elapse(const Duration(minutes: 5));
        expectSara();
        expect(line.joins, 1);
        expect(line.said, ['menu']);
      });
    });

    test('comes back after the server refused to let it in', () {
      line.refuses = true;
      live((time) {
        time.elapse(const Duration(seconds: 5));
        expect(heard.last, isNull);
        line.refuses = false;
        time.elapse(const Duration(seconds: 10));
        expectSara();
      });
    });

    test('comes back after the server closed the channel', () {
      live((time) {
        line.closeChannel();
        time.elapse(const Duration(milliseconds: 500));
        expect(heard.last, isNull);
        time.elapse(const Duration(seconds: 2));
        expectSara();
        expect(line.said, ['menu', 'menu']);
      });
    });

    // In real time: the library waits for something that a fake clock never
    // gives it.
    test('comes back after the connection dropped', () async {
      final client = signIn();
      await pumpEventQueue();
      watch();
      await pumpEventQueue();
      expectSara();
      line.drop();
      await pumpEventQueue();
      expect(heard.last, isNull);
      await online
          .watch()
          .firstWhere((online) => online != null)
          .timeout(const Duration(seconds: 10));
      expectSara();
      await watching.cancel();
      await client.dispose();
    });

    test('asks again when nobody says who is there', () {
      line.isSilent = true;
      live((time) {
        expect(heard, isEmpty);
        line.isSilent = false;
        time.elapse(const Duration(seconds: 13));
        expectSara();
      });
    });

    test('comes back while the old connection is still closing', () {
      line.closing = const Duration(seconds: 3);
      live((time) {
        unawaited(watching.cancel());
        // The library hangs up 50 seconds after the last channel.
        time.elapse(const Duration(seconds: 51));
        heard.clear();
        watch();
        time.elapse(const Duration(seconds: 30));
        expectSara();
      });
    });

    test('stops trying when nobody watches', () {
      line.refuses = true;
      live((time) {
        unawaited(watching.cancel());
        time.elapse(const Duration(seconds: 1));
        final joins = line.joins;
        time.elapse(const Duration(minutes: 5));
        expect(line.joins, joins);
      });
    });

    test('never says more than the server allows, and ends on the last', () {
      live((time) {
        for (var i = 0; i < 5; i++) {
          online
            ..tell(const Doing(DoingWhat.lobby))
            ..tell(const Doing(DoingWhat.play));
        }
        time.flushMicrotasks();
        expect(line.said, hasLength(4));
        online.tell(const Doing(DoingWhat.search));
        time.elapse(const Duration(seconds: 8));
        expect(line.said, hasLength(5));
        expect(line.said.last, 'search');
        time.elapse(const Duration(minutes: 1));
        expect(line.said, hasLength(5));
      });
    });
  });
}
