import 'dart:convert';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/social/supabase_online_repository.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

import '../helpers.dart';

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
}
