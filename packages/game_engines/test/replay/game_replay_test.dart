import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

const _engines = <GameKind, GameEngine<GameState, Object?>>{
  GameKind.doubleSix: DoubleSixEngine(),
  GameKind.snakes: SnakesEngine(),
  GameKind.kat: KatEngine(),
  GameKind.carrom: CarromEngine(),
  GameKind.ludo: LudoEngine(),
  GameKind.ticTacToe: TicTacToeEngine(),
  GameKind.archery: ArcheryEngine(),
};

typedef _Json = Map<String, Object?>;

/// Games as the web app's stand-in for the server saved them
/// (`tools/ref_shots/scenarios/replay.py`). The web has no Ludo, Tic tac toe or
/// Archery, so those are from the server itself.
final _games =
    (jsonDecode(File('test/replay/web_games.json').readAsStringSync()) as _Json)
        .map(
          (id, game) => MapEntry(
            GameKind.values.firstWhere((game) => game.id == id),
            game! as _Json,
          ),
        );

GameRecord _record(
  GameKind game,
  GameRules rules,
  List<({String name, int score, List<Object?> results})> players, {
  List<Object?>? moves,
  List<int>? seats,
}) => GameRecord(
  id: 'g',
  game: game,
  roomName: 'Friday night',
  round: 1,
  rules: rules,
  moves: moves,
  finishedAt: DateTime(2026, 12, 22),
  players: [
    for (final (at, player) in players.indexed)
      GameRecordPlayer(
        userId: player.name.toLowerCase(),
        name: player.name,
        seat: seats?[at] ?? at,
        score: player.score,
        rank: at + 1,
        results: player.results,
      ),
  ],
);

GameRecord _webGame(GameKind game, {bool hasMoves = true}) {
  final json = _games[game]!;
  final players = [
    for (final one in json['players']! as List)
      (one as Map).cast<String, Object?>(),
  ];
  return _record(
    game,
    GameRules.fromMap(game, (json['rules']! as Map).cast()),
    [
      for (final one in players)
        (
          name: one['name']! as String,
          score: (one['score']! as num).toInt(),
          results: one['results']! as List,
        ),
    ],
    seats: [for (final one in players) (one['seat']! as num).toInt()],
    moves: hasMoves ? json['moves']! as List : null,
  );
}

GameReplay? _replay(GameRecord record) =>
    GameReplay.of(record, _engines[record.game]!);

Map<int, int> _scores(RoomSnapshot snapshot) => {
  for (final player in snapshot.players) player.seat: player.score,
};

void main() {
  // What the players held isn't saved, so a game with cards has no replay.
  for (final game in GameKind.values.where((game) => !game.hasHands)) {
    test('${game.id}: ends as it was saved', () {
      final record = _webGame(game);
      final replay = _replay(record)!;
      expect(replay.steps.length, record.moves!.length);
      expect(_scores(replay.end), {
        for (final player in record.players) player.seat: player.score,
      });
      expect(replay.steps.last.after.room.status, RoomStatus.finished);
      for (final player in replay.end.players) {
        expect(
          player.state['results'],
          hasLength(record.player(player.userId)!.results.length),
        );
      }
      var last = replay.start;
      for (final step in replay.steps) {
        expect(step.before.room.turnSeat, step.event.seat);
        expect(_scores(step.before), _scores(last));
        last = step.after;
      }
    });

    test('${game.id}: from before moves were saved', () {
      final record = _webGame(game, hasMoves: false);
      final replay = _replay(record);
      if (game
          case GameKind.carrom ||
              GameKind.ludo ||
              GameKind.ticTacToe ||
              GameKind.archery) {
        return expect(replay, isNull);
      }
      final saved = _replay(_webGame(game))!;
      expect(
        [for (final step in replay!.steps) step.event.seat],
        [for (final step in saved.steps) step.event.seat],
      );
      expect(_scores(replay.end), _scores(saved.end));
    });
  }

  test('the start of a game that makes no sense further on', () {
    final record = _webGame(GameKind.kat);
    final replay = _replay(
      record.copyWith(moves: [...record.moves!.take(4), record.moves![0]]),
    )!;
    expect(replay.steps.length, 4);
    expect(replay.end.room.status, RoomStatus.finished);
  });

  test('a game without a single move', () {
    expect(
      _replay(_webGame(GameKind.snakes).copyWith(moves: [], players: [])),
      isNull,
    );
  });

  _Json roll(int seat, List<int> dice, int done, {bool isAgain = false}) => {
    'k': 'roll',
    's': seat,
    'd': {
      'dice': dice,
      'done': done,
      'outcome': isAgain ? 'again' : 'result',
      if (!isAgain) 'value': dice.reduce((a, b) => a + b),
    },
  };

  test('double six: a roll that was bought off counts no more', () {
    final replay = _replay(
      _record(
        GameKind.doubleSix,
        const DoubleSixRules(results: 2),
        [
          (name: 'Ali', score: 0, results: []),
          (name: 'Sara', score: 0, results: []),
        ],
        moves: [
          roll(0, [1, 1], 1),
          roll(0, [5, 5], 1),
          roll(0, [6, 6], 1, isAgain: true),
          roll(0, [2, 2], 2),
          roll(1, [1, 2], 1),
          roll(1, [6, 6], 0, isAgain: true),
          roll(1, [3, 3], 1),
          roll(1, [1, 3], 2),
        ],
      ),
    )!;
    expect(_scores(replay.end), {0: 26, 1: 22});
    expect(replay.steps.last.after.room.status, RoomStatus.finished);
  });

  test('someone who left sits there until they do', () {
    final replay = _replay(
      _record(
        GameKind.snakes,
        const SnakesRules(),
        [
          (name: 'Ali', score: 0, results: []),
          (name: 'Omar', score: 0, results: []),
        ],
        seats: [0, 2],
        moves: [
          {
            'k': 'roll',
            's': 0,
            'd': {
              'dice': [1],
            },
          },
          {
            'k': 'roll',
            's': 1,
            'u': 'sara',
            'd': {
              'dice': [3],
              'name': 'Sara',
            },
          },
          {'k': 'skip', 's': 2},
          {
            'k': 'roll',
            's': 0,
            'd': {
              'dice': [1],
            },
          },
          {
            'k': 'forfeit',
            's': 1,
            'd': {'name': 'Sara', 'why': 'away'},
          },
          {
            'k': 'roll',
            's': 2,
            'd': {
              'dice': [5],
            },
          },
          {
            'k': 'roll',
            's': 0,
            'd': {
              'dice': [1],
            },
          },
        ],
      ),
    )!;
    expect(replay.start.players.map((one) => one.name), [
      'Ali',
      'Sara',
      'Omar',
    ]);
    expect(replay.steps[2].notes, [
      (kind: ReplayNoteKind.skipped, name: 'Omar'),
    ]);
    expect(replay.steps[3].notes, [
      (kind: ReplayNoteKind.wasAway, name: 'Sara'),
    ]);
    expect(replay.end.players[1].forfeited, isTrue);
    expect(_scores(replay.end), {0: 24, 1: 3, 2: 5});
  });

  test('kat: given up, and a draw', () {
    final record = _webGame(GameKind.kat);
    for (final (end, winner, scores) in [
      ('resign', 2, {0: 0, 1: 2}),
      ('agree', 0, {0: 1, 1: 1}),
    ]) {
      final replay = _replay(
        record.copyWith(
          moves: [
            ...record.moves!.take(5),
            {
              'k': 'draw',
              's': 1,
              'd': {'act': 'accept'},
            },
            {
              'k': 'roll',
              's': 0,
              'd': {'end': end, 'win': winner, 'w': 0},
            },
          ],
        ),
      )!;
      expect(replay.steps.length, 6);
      expect(replay.steps.last.event.data['end'], end);
      expect(_scores(replay.end), scores);
    }
  });

  test('carrom: a turn that was skipped leaves the board', () {
    final record = _webGame(GameKind.carrom);
    final replay = _replay(
      record.copyWith(
        moves: [
          record.moves!.first,
          {'k': 'skip', 's': 0},
        ],
      ),
    )!;
    expect(replay.steps.length, 2);
    expect(
      replay.steps.last.event.data['board'],
      replay.steps.first.event.data['board'],
    );
  });

  test('carrom: a board that was played by the older laws', () {
    // The last piece went in before the queen, which used to be a foul.
    _Json shot(int seat, List<int> pocketed, _Json more) => {
      'k': 'roll',
      's': seat,
      'd': {
        'shot': {'x': 500, 'y': 860, 'vx': 0, 'vy': -900},
        'potted': pocketed,
        for (final key in const ['before', 'board'])
          key: [
            for (final id in const [0, 1, 2, 3]) [id, 100 + 90 * id, 300],
          ],
        ...more,
      },
    };
    final replay = _replay(
      _record(
        GameKind.carrom,
        const CarromRules(),
        [
          (name: 'Ali', score: 0, results: []),
          (name: 'Sara', score: 0, results: []),
        ],
        moves: [
          shot(
            0,
            [1],
            {
              'ill': 'last',
              'ret': [1, 3],
              'pen': 3,
              'next': 1,
            },
          ),
          shot(1, [], {'foul': 'back', 'next': 0}),
        ],
      ),
    )!;
    expect(replay.steps, hasLength(2));
    final event = replay.steps.first.event;
    expect(event.data['board'], hasLength(4));
    expect(replay.steps.first.after.room.turnSeat, 1);
    expect(replay.steps.last.after.room.turnSeat, 0);
  });

  test('what the phone played itself plays back the same', () {
    final random = Random(3);
    for (final (rules, players) in <(GameRules, int)>[
      (const DoubleSixRules(), 4),
      (const SnakesRules(), 3),
      (const CarromRules(target: 0), 2),
    ]) {
      final engine = _engines[rules.game]!;
      // The second round, so in carrom the second seat breaks.
      var state = engine.start(rules, players, round: 2);
      final moves = <Object?>[];
      while (state.turn != null) {
        final seat = state.turn;
        final played = engine.play(state, engine.choose(state, random));
        moves.add({'k': 'roll', 's': seat, 'd': played.event});
        state = played.state;
      }
      final replay = _replay(
        _record(rules.game, rules, [
          for (final seat in state.seats)
            (name: 'P${seat.seat}', score: seat.score, results: []),
        ], moves: moves),
      )!;
      expect(_scores(replay.end), {
        for (final seat in state.seats) seat.seat: seat.score,
      });
    }
  });
}
