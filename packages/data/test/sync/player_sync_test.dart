import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

import '../sample_answers.dart';
import 'fake_app.dart';

final _start = DateTime.utc(2026, 12);

Map<String, Object?> _game(int n) => {
  'id': 'g$n',
  'game': 'snakes',
  'room_name': 'Game $n',
  'round': 1,
  'rules': const GameRules.snakes().toMap(),
  'players': <Object?>[],
  'finished_at': _start.add(Duration(minutes: n)).toIso8601String(),
};

Map<String, Object?> _note(int id) => {
  'id': id,
  'cat': 'games',
  'kind': 'turn',
  'title': 'Your turn',
  'at': '2026-12-22T10:00:00Z',
  'read': false,
};

void main() {
  late FakeApp app;
  late SyncEngine engine;

  /// The games on the server, by number.
  late int games;

  setUp(() async {
    app = FakeApp();
    games = 0;
    app.answers
      ..['my_progress'] = ((_) => progressAnswer(coins: 40))
      ..['notif_list'] = ((_) => {
        'items': [_note(2), _note(1)],
        'unread': null,
      })
      ..['wallet_history'] = ((sent) {
        final before = sent['p_before'] as int? ?? 71;
        return [
          for (var id = before - 1; id > 0 && id >= before - 50; id--)
            {
              'id': id,
              'at': '2026-12-22T10:00:00Z',
              'coins': 1,
              'gems': 0,
              'coins_after': id,
              'gems_after': 0,
              'why': 'game',
            },
        ];
      })
      ..['game_results'] = ((sent) {
        final before = switch (sent['finished_at']) {
          final String filter => DateTime.parse(filter.substring(3)),
          _ => _start.add(const Duration(days: 300)),
        };
        return [
          for (var n = games; n > 0; n--)
            if (_start.add(Duration(minutes: n)).isBefore(before)) _game(n),
        ].take(50).toList();
      });
    engine = PlayerSync(
      app.backend,
      clock: app.clock,
    ).engine(app.auth, app.network);
    await app.signIn('me');
  });
  tearDown(() async {
    await engine.stop();
    await app.dispose();
  });

  Future<void> until(bool Function() done) async {
    for (var n = 0; n < 200 && !done(); n++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    await Future<void>.delayed(const Duration(milliseconds: 30));
  }

  test('fills the phone so the screens need no connection', () async {
    games = 120;
    engine.start();
    await until(() => app.timesAsked('wallet_history') == 2);
    app.network.set(online: false);

    final progress = SupabaseProgressRepository(app.backend);
    final inbox = SupabaseNotificationsRepository(app.backend);
    final history = SupabaseHistoryRepository(app.backend);
    expect((await progress.mine().watch().first)!.value.balance.coins, 40);
    expect(await progress.watchWallet().first, hasLength(70));
    expect((await inbox.watch().first).map((n) => n.id), [2, 1]);
    expect((await inbox.watchUnread().first)[NotificationCategory.games], 2);
    expect(await history.watchMine().first, hasLength(120));
    expect(app.timesAsked('game_results'), 3);
  });

  test('later only the new games are fetched, with no hole', () async {
    games = 120;
    engine.start();
    await until(() => app.timesAsked('wallet_history') == 2);

    // One newer game is here already, because it was played on this phone.
    games = 190;
    await app.copies.games.saveAll([_game(190)]);
    app.asked.clear();
    engine.request('games');
    await until(() => app.timesAsked('game_results') == 2);
    expect(app.timesAsked('game_results'), 2);
    expect(await app.copies.games.watch().first, hasLength(190));

    app.asked.clear();
    engine.request('games');
    await until(() => app.timesAsked('game_results') == 1);
    expect(app.timesAsked('game_results'), 1);
  });
}
