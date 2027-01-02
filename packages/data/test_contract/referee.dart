import 'dart:math';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

import 'harness.dart';

/// The engines referee every game without a server, so they have to decide
/// what the server decides. Here the server plays whole games, and the engine
/// plays the same throws after it.
void refereeContracts() {
  late List<Player> players;

  /// The newest event the engine has followed.
  var seen = 0;

  setUpAll(() async {
    players = await Future.wait([
      for (final name in ['Ali', 'Sara', 'Omar', 'Zoya']) Player.join(name),
    ]);
  });
  tearDownAll(() => Future.wait([for (final one in players) one.dispose()]));

  Future<void> check(
    GameEngine<GameState, Object?> engine,
    GameRules rules,
    int count,
    Future<Result<Object?>> Function(
      GameMoves moves,
      String roomId,
      GameState state,
    )
    roll,
  ) async {
    final host = players.first;
    final code = (await host.rooms.create(rules)).value;
    for (final one in players.take(count).skip(1)) {
      (await one.rooms.join(code)).value;
    }
    var room = (await host.rooms.load(code)).value!;
    final id = room.room.id;
    (await host.rooms.start(id)).value;
    for (final one in players.take(count)) {
      (await one.rooms.boardReady(id)).value;
    }
    room = (await host.rooms.load(code)).value!;
    // The server tosses for the first break in carrom, and makes the wind.
    var state =
        engine.kind == GameKind.carrom || engine.kind == GameKind.archery
        ? engine.read(room)
        : engine.start(room.room.rules, count);
    seen = room.newestEvents.first;
    for (var rolls = 0; state.turn != null; rolls++) {
      expect(rolls, lessThan(3000));
      final onTurn = room.players.firstWhere((p) => p.seat == state.turn);
      final player = players.firstWhere((p) => p.id == onTurn.userId);
      (await roll(player.moves, id, state)).value;
      final event = (await host.rooms.events(
        id,
        after: seen,
      )).value.firstWhere((event) => event.kind == 'roll');
      seen = event.id;
      final played = engine.play(state, engine.readMove(event.data));
      for (final MapEntry(:key, :value) in played.event.entries) {
        expect(
          event.data[key] ?? _nothing(value),
          value,
          reason: '$key of $event',
        );
      }
      state = played.state;
    }
    room = (await host.rooms.load(code)).value!;
    expect(room.room.status, RoomStatus.finished);
    final mine = engine.write(state, room);
    for (final (at, player) in room.players.indexed) {
      expect(mine.players[at].score, player.score);
      for (final MapEntry(:key, :value) in mine.players[at].state.entries) {
        if (key != 'results') expect(player.state[key], value, reason: key);
      }
    }
    expect({
      for (final side in GameOutcome.ofRoom(room).sides)
        for (final player in side.players) player.seat: side.place,
    }, state.places);
    (await host.rooms.close(id)).value;
  }

  for (final level in SnakesLevel.values) {
    final count = level == SnakesLevel.easy ? 3 : 2;
    test('Snakes on the ${level.name} board, $count players', () {
      return check(
        const SnakesEngine(),
        GameRules.snakes(level: level, timer: 0, exact: count == 2),
        count,
        (moves, id, _) => moves.rollSnakes(id),
      );
    });
  }

  for (final pieces in [3, 6, 9]) {
    test('Kat with $pieces pieces', () {
      const engine = KatEngine();
      final random = Random(pieces);
      return check(
        engine,
        GameRules.kat(pieces: pieces, fly: pieces == 9, timer: 0),
        2,
        (moves, id, state) => moves.moveKat(
          id,
          engine
              .choose(state as KatState, random, level: BotLevel.easy)
              .toMap(),
        ),
      );
    });
  }

  for (final level in BotLevel.values) {
    test('Tic tac toe, ${level.name}', () {
      const engine = TicTacToeEngine();
      final random = Random(level.index);
      return check(
        engine,
        const GameRules.ticTacToe(timer: 0),
        2,
        (moves, id, state) => moves.markTicTacToe(
          id,
          engine.choose(state as TicTacToeState, random, level: level).cell,
          seen: seen,
        ),
      );
    });
  }

  for (final (count, isFar, rounds) in const [
    (2, false, 3),
    (3, true, 6),
    (4, true, 3),
  ]) {
    test('Archery with $count players, $rounds rounds at the '
        '${isFar ? 'long' : 'short'} distances', () {
      const engine = ArcheryEngine();
      final random = Random(count);
      return check(
        engine,
        GameRules.archery(isFar: isFar, rounds: rounds, timer: 0),
        count,
        (moves, id, state) => moves.shootArrow(
          id,
          ArcheryEvent.writeShot(
            engine.choose(state as ArcheryState, random).shot!,
          ),
          seen: seen,
        ),
      );
    });
  }

  for (final count in [2, 4]) {
    test('Carrom with $count players', () {
      const engine = CarromEngine();
      final random = Random(count);
      return check(
        engine,
        GameRules.carrom(players: count, timer: 0),
        count,
        (moves, id, state) => moves.shootCarrom(id, {
          ...engine
              .choose(state as CarromState, random, level: BotLevel.hard)
              .toShotMap(),
          'from': state.from == 0 ? 0 : seen,
        }),
      );
    });
  }

  for (final (count, pieces, teams) in const [
    (2, 4, false),
    (3, 2, false),
    (4, 2, false),
    (4, 4, true),
  ]) {
    test('Ludo with $count players${teams ? ' in teams' : ''}, '
        '$pieces pieces', () {
      const engine = LudoEngine();
      final random = Random(count + pieces);
      return check(
        engine,
        GameRules.ludo(teams: teams, pieces: pieces, timer: 0),
        count,
        (moves, id, state) => switch (engine.choose(
          state as LudoState,
          random,
          level: BotLevel.easy,
        )) {
          LudoPick(:final piece) => moves.moveLudo(id, piece, seen: seen),
          LudoRoll() => moves.rollLudo(id, seen: seen),
        },
      );
    });
  }

  for (final dice in [1, 2]) {
    test('Double Six with $dice dice', () {
      return check(
        const DoubleSixEngine(),
        GameRules.doubleSix(dice: dice, timer: 0),
        3,
        (moves, id, _) => moves.rollDoubleSix(id),
      );
    });
  }
}

/// The server leaves out some of what is nothing.
Object? _nothing(Object? value) => value == 0 ? 0 : null;
