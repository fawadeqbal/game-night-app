import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

import 'harness.dart';

void roomContracts() {
  late Player ali;
  late Player sara;

  setUpAll(() async {
    [ali, sara] = await Future.wait([Player.join('Ali'), Player.join('Sara')]);
  });
  tearDownAll(() => Future.wait([ali.dispose(), sara.dispose()]));

  Future<Room> roomOf(String code) async =>
      (await ali.rooms.load(code)).value!.room;

  /// A room with both players in, playing [rules].
  Future<Room> playing(GameRules rules) async {
    final code = (await ali.rooms.create(rules)).value;
    (await sara.rooms.join(code)).value;
    final id = (await roomOf(code)).id;
    (await ali.rooms.start(id)).value;
    (await ali.rooms.boardReady(id)).value;
    expect((await sara.rooms.boardReady(id)).value, BoardReady.go);
    return roomOf(code);
  }

  /// Whoever's turn it is in [room].
  Player atTurn(Room room, RoomSnapshot snapshot) =>
      snapshot.turnPlayer!.userId == ali.id ? ali : sara;

  test('every game keeps the rules it was made with', () async {
    for (final game in GameKind.values) {
      final rules = GameRules.of(game);
      final code = (await ali.rooms.create(rules, name: game.id)).value;
      final room = await roomOf(code);
      expect(room.rules, rules);
      expect(room.name, game.id);
      (await ali.rooms.close(room.id)).value;
      expect((await ali.rooms.load(code)).value, isNull);
    }
  });

  test('a lobby from invite to the host closing it', () async {
    final code = (await ali.rooms.create(const GameRules.doubleSix())).value;
    final preview = (await sara.rooms.preview(code)).value!;
    expect(preview.joined, isFalse);
    expect(preview.hostName, ali.name);
    expect((await sara.rooms.preview('ZZZZZZ')).value, isNull);

    expect((await sara.rooms.join(code.toLowerCase())).value, code);
    final snapshot = (await sara.rooms.load(code)).value!;
    expect(snapshot.players.map((p) => p.userId), [ali.id, sara.id]);
    final id = snapshot.room.id;

    const rules = GameRules.doubleSix(results: 3, rerolls: 1);
    (await ali.rooms.setRules(id, rules)).value;
    (await ali.rooms.rename(id, 'Friday')).value;
    (await ali.rooms.setPublic(id, public: true)).value;
    final room = await roomOf(code);
    expect(room.rules, rules);
    expect(room.name, 'Friday');
    final open = (await sara.rooms.open(game: GameKind.doubleSix)).value;
    expect(open.singleWhere((r) => r.id == id).joined, isTrue);
    expect((await sara.rooms.mine()).value.map((r) => r.id), contains(id));

    expect(
      (await sara.rooms.rename(id, 'Mine')).failure,
      isA<RuleFailure>(),
      reason: 'only the host may',
    );

    (await sara.rooms.say(id, RoomMessageKind.text, 'Salam')).value;
    expect((await ali.rooms.messages(id)).value.single.body, 'Salam');
    (await sara.rooms.say(id, RoomMessageKind.sticker, Sticker.wow.name)).value;
    expect(
      (await sara.rooms.say(
        id,
        RoomMessageKind.sticker,
        Sticker.boss.name,
      )).failure,
      isA<RuleFailure>(),
      reason: 'a pack nobody gave them',
    );
    for (final emoji in ChatRules.emoji.take(4)) {
      (await ali.rooms.say(id, RoomMessageKind.emote, emoji)).value;
    }

    (await ali.rooms.kick(id, sara.id)).value;
    expect((await sara.rooms.load(code)).value, isNull);
    (await ali.rooms.close(id)).value;
  });

  test('a stake is taken from the ones who can pay', () async {
    await ali.give(coins: 500);
    final code = (await ali.rooms.create(const GameRules.snakes())).value;
    final id = (await roomOf(code)).id;
    (await ali.rooms.setStake(id, 100)).value;
    expect((await roomOf(code)).stake, 100);
    (await ali.rooms.close(id)).value;
  });

  test('players choose their teams in 4-player Carrom', () async {
    final code = (await ali.rooms.create(const GameRules.carrom(players: 4)))
        .value;
    (await sara.rooms.join(code)).value;
    final id = (await roomOf(code)).id;
    (await sara.rooms.takeSeat(id, 2)).value;
    Future<int> seatOf(Player player) async =>
        (await ali.rooms.load(code)).value!.player(player.id)!.seat;
    expect(await seatOf(sara), 2);
    (await ali.rooms.takeSeat(id, 1, userId: sara.id)).value;
    expect(await seatOf(sara), 1);
    (await ali.rooms.shuffleTeams(id)).value;
    expect(await seatOf(ali), lessThan(4));
    (await ali.rooms.close(id)).value;
  });

  test('an app without Ludo is not let into a room with it', () async {
    const rules = GameRules.ludo(teams: true, pieces: 2);
    final code = (await ali.rooms.create(rules)).value;
    final id = (await roomOf(code)).id;
    final old = await sara.backend.run('room_join', {'p_code': code});
    expect(
      (old.failureOrNull! as RuleFailure).message,
      contains('Update the app to join'),
    );
    expect(
      (await ali.rooms.mine()).value.map((room) => room.code),
      contains(code),
    );
    final seen = await ali.backend.rpc(
      'my_rooms',
      decode: (json) => '$json'.contains(code),
    );
    expect(seen.value, isFalse);

    (await sara.rooms.join(code)).value;
    (await sara.rooms.takeSeat(id, 2)).value;
    expect(
      (await ali.rooms.load(code)).value!.players.map((player) => player.seat),
      [0, 2],
    );
    expect((await ali.rooms.start(id)).failureOrNull, isA<RuleFailure>());
    (await ali.rooms.close(id)).value;
  });

  test('Ludo: a late phone is refused, give up, rematch', () async {
    final room = await playing(const GameRules.ludo(timer: 0));
    final snapshot = (await ali.rooms.load(room.code)).value!;
    final first = atTurn(room, snapshot);
    final roll = (await first.moves.rollLudo(room.id)).value;
    expect(roll['dice'], [inInclusiveRange(1, 6)]);
    final late = await first.moves.rollLudo(room.id, seen: 1);
    expect(late.failureOrNull, isA<RuleFailure>());
    (await sara.rooms.forfeit(room.id)).value;

    final record = (await ali.history.ofRoom(room.id, round: 1)).value!;
    expect(record.player(ali.id)?.rank, 1);
    expect((await ali.rooms.rematch(room.id)).value, isFalse);
    expect((await sara.rooms.rematch(room.id)).value, isTrue);
    // The next game is opened by the other player.
    expect(
      (await ali.rooms.load(room.code)).value!.turnPlayer!.userId,
      isNot(first.id),
    );
    (await sara.rooms.forfeit(room.id)).value;
    (await ali.rooms.close(room.id)).value;
  });

  test('Archery: the server alone says where an arrow goes', () async {
    final room = await playing(const GameRules.archery(timer: 0));
    final snapshot = (await ali.rooms.load(room.code)).value!;
    final first = atTurn(room, snapshot);
    final second = identical(first, ali) ? sara : ali;
    const shot = {'x': 0, 'y': 0, 't': 1500, 'pull': 1000};
    expect(
      (await second.moves.shootArrow(room.id, shot)).failure.message,
      'It is not your turn',
    );
    expect(
      (await first.moves.shootArrow(room.id, {
        ...shot,
        't': 99999,
      })).failure.message,
      "That shot isn't possible",
    );
    // What a changed app adds to it counts for nothing.
    final told = (await first.moves.shootArrow(room.id, {
      ...shot,
      'x': 59000,
      'p': 10,
      'i': true,
    })).value;
    expect([told['p'], told['i']], [0, false]);
    (await sara.rooms.forfeit(room.id)).value;
    (await ali.rooms.close(room.id)).value;
  });

  test('Tic tac toe: a taken square, a draw, rematch with X swapped', () async {
    final room = await playing(const GameRules.ticTacToe(timer: 0));
    final snapshot = (await ali.rooms.load(room.code)).value!;
    final first = atTurn(room, snapshot);
    final second = identical(first, ali) ? sara : ali;
    (await first.moves.markTicTacToe(room.id, 0)).value;
    expect(
      (await second.moves.markTicTacToe(room.id, 0)).failure.message,
      'That square is taken',
    );
    for (final (at, cell) in [4, 8, 1, 7, 6, 2, 5, 3].indexed) {
      final player = at.isEven ? second : first;
      (await player.moves.markTicTacToe(room.id, cell)).value;
    }
    final record = (await ali.history.ofRoom(room.id, round: 1)).value!;
    expect(record.isLevel, isTrue);
    expect((await ali.rooms.rematch(room.id)).value, isFalse);
    expect((await sara.rooms.rematch(room.id)).value, isTrue);
    expect(
      (await ali.rooms.load(room.code)).value!.turnPlayer!.userId,
      second.id,
    );
    (await sara.rooms.forfeit(room.id)).value;
    (await ali.rooms.close(room.id)).value;
  });

  test(
    'Tic tac toe for coins: a win takes the pot, a draw gives it back',
    () async {
      await Future.wait([ali.give(coins: 500), sara.give(coins: 500)]);
      Future<int> coinsOf(Player player) async =>
          (await player.progress.mine().load()).value.balance.coins;
      final code = (await ali.rooms.create(const GameRules.ticTacToe(timer: 0)))
          .value;
      final id = (await roomOf(code)).id;
      (await ali.rooms.setStake(id, 100)).value;
      (await sara.rooms.join(code)).value;
      final before = (await coinsOf(ali), await coinsOf(sara));
      final prices = (await ali.store.prices().load()).value;

      Future<void> play(List<int> cells) async {
        for (final player in [ali, sara]) {
          (await player.rooms.boardReady(id)).value;
        }
        final first = (await ali.rooms.load(code)).value!.turnPlayer!.userId;
        final order = first == ali.id ? [ali, sara] : [sara, ali];
        for (final (at, cell) in cells.indexed) {
          (await order[at % 2].moves.markTicTacToe(id, cell)).value;
        }
      }

      (await ali.rooms.start(id)).value;
      await play([0, 3, 1, 4, 2]);
      final won = (await coinsOf(ali), await coinsOf(sara));
      expect(
        won.$1,
        before.$1 + 100 + prices.coinsPerGame + prices.coinsPerWin,
      );
      expect(won.$2, before.$2 - 100 + prices.coinsPerGame);

      (await ali.rooms.rematch(id)).value;
      (await sara.rooms.rematch(id)).value;
      await play([0, 4, 8, 1, 7, 6, 2, 5, 3]);
      expect(await coinsOf(ali), won.$1 + prices.coinsPerGame);
      expect(await coinsOf(sara), won.$2 + prices.coinsPerGame);
      (await ali.rooms.close(id)).value;
    },
  );

  test('Double Six: roll, then a stale phone is refused', () async {
    final room = await playing(const GameRules.doubleSix(results: 1));
    final before = (await ali.rooms.load(room.code)).value!;
    final player = atTurn(room, before);
    final roll = (await player.moves.rollDoubleSix(room.id)).value;
    expect(roll, isNotEmpty);

    final after = (await ali.rooms.load(room.code)).value!;
    expect(after.lastMove, isNotNull);
    expect(after.newestEvents.first, greaterThan(before.newestEvents.first));
    final missed = (await sara.rooms.events(
      room.id,
      after: before.newestEvents.first,
    )).value;
    expect(missed.map((e) => e.kind), contains('roll'));

    expect(
      (await atTurn(room, after).moves.rollDoubleSix(room.id, seen: 0)).failure,
      isA<RuleFailure>(),
    );
    (await ali.moves.rerollDoubleSix(room.id)).failure;
    (await ali.moves.playForLate(room.id)).value;
    (await ali.rooms.here(room.id, looking: true)).value;
    (await ali.rooms.imBack(room.id)).value;
    (await sara.rooms.leave(room.id)).value;
  });

  test('Snakes: roll, give up, rematch, back to the lobby', () async {
    final room = await playing(const GameRules.snakes(timer: 0));
    final snapshot = (await ali.rooms.load(room.code)).value!;
    (await atTurn(room, snapshot).moves.rollSnakes(room.id)).value;
    (await ali.moves.skipTurn(room.id)).value;
    (await sara.rooms.forfeit(room.id)).value;
    expect((await roomOf(room.code)).status, RoomStatus.finished);

    final record = (await ali.history.ofRoom(room.id, round: 1)).value!;
    expect(record.player(ali.id)?.rank, 1);
    expect((await ali.history.mine()).value.first.id, record.id);
    expect((await ali.history.game(record.id)).value?.players, hasLength(2));

    expect((await ali.rooms.rematch(room.id)).value, isFalse);
    expect((await roomOf(room.code)).ready, {ali.id});
    expect((await sara.rooms.rematch(room.id)).value, isTrue);
    (await sara.rooms.forfeit(room.id)).value;
    (await ali.rooms.reopen(room.id)).value;
    expect((await roomOf(room.code)).status, RoomStatus.lobby);
    Future<List<int>> earlier(int round) async => [
      for (final game in (await ali.history.earlierIn(
        room.id,
        round: round,
      )).value)
        game.round,
    ];
    // Nobody played in the second one, so it doesn't count.
    expect(await earlier(2), [1]);
    expect(await earlier(0), isEmpty);
    (await ali.rooms.close(room.id)).value;
  });

  test('Kat: move, draws have their time, resign', () async {
    final room = await playing(const GameRules.kat());
    final snapshot = (await ali.rooms.load(room.code)).value!;
    final player = atTurn(room, snapshot);
    final other = identical(player, ali) ? sara : ali;
    (await player.moves.moveKat(room.id, {'t': 0})).value;
    expect(
      (await player.moves.offerKatDraw(room.id)).failure.message,
      'You can offer a draw after 10 moves',
    );
    expect(
      (await other.moves.answerKatDraw(room.id, accept: false)).failure,
      isA<RuleFailure>(),
    );
    (await other.moves.resignKat(room.id)).value;
    expect((await roomOf(room.code)).status, RoomStatus.finished);
    (await ali.rooms.close(room.id)).value;
  });

  test('Carrom: the server checks a shot before playing it', () async {
    final room = await playing(const GameRules.carrom());
    final snapshot = (await ali.rooms.load(room.code)).value!;
    // On nobody's baseline: a toss decides who breaks, and from which side.
    final shot = await atTurn(room, snapshot).moves.shootCarrom(room.id, {
      'x': 500,
      'y': 500,
      'vx': 0,
      'vy': 1500,
      'from': 0,
    });
    expect(shot.failure.message, 'Put the striker on your baseline');
    (await sara.rooms.leave(room.id)).value;
  });

  test('bots join a free room and leave it', () async {
    final code = (await ali.rooms.create(const GameRules.doubleSix())).value;
    final id = (await roomOf(code)).id;
    final added = await ali.rooms.addBot(id);
    // A fresh database has no bots set up. The answer must still be one the
    // app understands.
    if (added case Err(:final failure)) {
      expect(failure, isA<RuleFailure>());
      (await ali.rooms.removeBot(id, sara.id)).fold((_) {}, (failure) {
        expect(failure, isA<RuleFailure>());
      });
    } else {
      final bot = (await ali.rooms.load(code)).value!.players.last;
      (await ali.rooms.removeBot(id, bot.userId)).value;
    }
    (await ali.rooms.close(id)).value;
  });

  for (final game in [
    GameKind.kat,
    GameKind.ludo,
    GameKind.ticTacToe,
    GameKind.archery,
  ]) {
    test('quick match of ${game.id} brings two players together', () async {
      await Future.wait([ali.give(coins: 500), sara.give(coins: 500)]);
      final stake = (await ali.config.current().load()).value
          .stakesOf(game)
          .first;
      final code = (await ali.matchmaking.find(game, stake: stake)).value;
      final id = (await roomOf(code)).id;
      expect((await ali.matchmaking.keepWaiting(id)).value, isTrue);
      expect(
        (await ali.matchmaking.traffic()).value
            .singleWhere((t) => t.game == game)
            .searching,
        greaterThan(0),
      );
      (await ali.matchmaking.tables(game)).value;
      expect((await sara.matchmaking.find(game, stake: stake)).value, code);
      expect((await roomOf(code)).status, RoomStatus.playing);
      (await sara.rooms.leave(id)).value;
    });
  }

  test('there are servers for voice', () async {
    final servers = await SupabaseVoiceServersRepository(ali.backend).all();
    expect(servers.value, isNotEmpty);
    expect(servers.value.first.urls.first, startsWith('stun:'));
  });
}
