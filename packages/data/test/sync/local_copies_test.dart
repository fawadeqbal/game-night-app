import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

import '../helpers.dart';
import '../sample_answers.dart';
import 'fake_app.dart';

Map<String, Object?> _game(String id, {List<String> players = const ['me']}) =>
    {
      'id': id,
      'game': 'snakes',
      'room_name': 'Friday',
      'round': 1,
      'rules': const GameRules.snakes().toMap(),
      'players': [
        for (final player in players)
          {'user_id': player, 'name': player, 'seat': 0, 'score': 1, 'rank': 1},
      ],
      'finished_at': '2026-12-22T10:00:00Z',
      'moves': [
        [0, 4],
      ],
    };

void main() {
  late FakeApp app;
  late SupabaseProgressRepository progress;
  late SupabaseStoreRepository store;

  setUp(() async {
    app = FakeApp();
    progress = SupabaseProgressRepository(app.backend);
    store = SupabaseStoreRepository(app.backend);
    await app.signIn('me');
  });
  tearDown(() => app.dispose());

  Future<int?> coins() async =>
      (await progress.mine().watch().first)?.value.balance.coins;

  test(
    'a copy says when it was made, and stays without a connection',
    () async {
      app.answers['my_progress'] = (_) => progressAnswer(coins: 40);
      expect(await progress.mine().watch().first, isNull);
      (await progress.mine().load()).value;
      app.network.set(online: false);
      expect((await progress.mine().load()).failure, isA<NetworkFailure>());
      final copy = (await progress.mine().watch().first)!;
      expect(copy.value.balance.coins, 40);
      expect(copy.at, app.clock.now());
    },
  );

  test('buying something shows the new balance everywhere', () async {
    app.answers
      ..['my_progress'] = ((_) => progressAnswer(coins: 40))
      ..['item_buy'] = ((_) => progressAnswer(coins: 15));
    await progress.mine().load();
    final seen = expectLater(
      progress.mine().watch().map((copy) => copy?.value.balance.coins),
      emitsInOrder([40, 15]),
    );
    await pumpEventQueue();
    (await store.buyItem('freeze')).value;
    await seen;
  });

  test('answers that crossed on the way are asked for once more', () async {
    var balance = 40;
    app.answers
      ..['my_progress'] = ((_) => progressAnswer(coins: balance))
      ..['item_buy'] = ((_) => progressAnswer(coins: balance = 15));
    final outdated = <String>[];
    app.copies.outdated.listen(outdated.add);

    // The first question is overtaken by the second.
    final early = app.copies.asking('my_progress', const {}, 'me');
    (await store.buyItem('freeze')).value;
    await pumpEventQueue();
    await app.copies.keep(early, progressAnswer(coins: 40), 'me');
    expect(await coins(), 15);
    await pumpEventQueue();
    expect(outdated, contains('my_progress'));
  });

  test('nothing is told when the same answer comes back', () async {
    app.answers['my_progress'] = (_) => progressAnswer(coins: 40);
    final told = <int?>[];
    final watching = progress.mine().watch().listen(
      (copy) => told.add(copy?.value.balance.coins),
    );
    await pumpEventQueue();
    await progress.mine().load();
    await pumpEventQueue();
    await progress.mine().load();
    await app.copies.documents.save('something else', 1);
    await pumpEventQueue();
    expect(told, [null, 40]);
    await watching.cancel();
  });

  test('what the last player asked for is not kept for the next', () async {
    final asked = app.copies.asking('my_progress', const {}, 'me');
    await app.signIn('someone else');
    await app.copies.keep(
      asked,
      progressAnswer(coins: 40),
      app.backend.playerId,
    );
    expect(await coins(), isNull);
  });

  test('a copy from another version of the app counts as none', () async {
    await app.copies.documents.save('my_progress', {'other': true});
    expect(await progress.mine().watch().first, isNull);
  });

  test('a list asked for in two ways is two copies', () async {
    app.answers['club_board'] = (sent) => <Object?>[];
    final clubs = SupabaseClubsRepository(app.backend);
    (await clubs.standings(month: '2026-11').load()).value;
    expect(await clubs.standings(month: '2026-11').watch().first, isNotNull);
    expect(await clubs.standings().watch().first, isNull);
  });

  group('replays', () {
    late SupabaseHistoryRepository history;
    setUp(() => history = SupabaseHistoryRepository(app.backend));

    test("a player's own replay opens without a connection", () async {
      app.answers['game_card'] = (_) => _game('g1');
      (await history.game('g1')).value;
      await pumpEventQueue();
      app.network.set(online: false);
      expect((await history.game('g1')).value!.moves, [
        [0, 4],
      ]);
      expect((await history.game('g2')).failure, isA<NetworkFailure>());
      expect((await history.watchMine().first).single.id, 'g1');
    });

    test("another player's game stays out of the history", () async {
      app.answers['game_card'] = (_) => _game('g1', players: ['a', 'b']);
      (await history.game('g1')).value;
      await pumpEventQueue();
      expect(await history.watchMine().first, isEmpty);
    });
  });
}
