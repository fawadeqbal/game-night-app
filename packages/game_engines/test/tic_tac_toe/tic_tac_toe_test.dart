import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

const _engine = TicTacToeEngine();
const _rules = TicTacToeRules(timer: 0);

/// A game after [cells] were marked in turn.
TicTacToeState _after(List<int> cells, {int round = 1}) => cells.fold(
  _engine.start(_rules, 2, round: round),
  (state, cell) => _engine.play(state, TicTacToeMove(cell)).state,
);

/// A whole game where every seat has its own level.
TicTacToeState _game(List<BotLevel> levels, Random random, {int round = 1}) {
  var state = _engine.start(_rules, 2, round: round);
  while (state.turn != null) {
    final move = _engine.choose(state, random, level: levels[state.turn!]);
    expect(_engine.allows(state, move), isTrue);
    state = _engine.play(state, move).state;
  }
  return state;
}

RoomSnapshot _room({int? turn = 0, Map<String, Object?> state = const {}}) =>
    RoomSnapshot(
      room: Room(
        id: 'r',
        code: 'ABC234',
        game: GameKind.ticTacToe,
        name: 'Tic',
        hostId: 'a',
        rules: _rules,
        status: turn == null ? RoomStatus.finished : RoomStatus.playing,
        kind: RoomKind.casual,
        round: 1,
        maxPlayers: 2,
        turnSeat: turn,
        state: state,
        updatedAt: DateTime.utc(2027),
      ),
      players: const [
        RoomPlayer(userId: 'a', name: 'a', seat: 0),
        RoomPlayer(userId: 'b', name: 'b', seat: 1),
      ],
    );

void main() {
  test('players take turns, and X changes hands with every game', () {
    final first = _engine.start(_rules, 2);
    expect([first.turn, first.markOf(0)], [0, TicTacToeMark.x]);
    expect(
      [
        _after([4]).turn,
        _after([4, 0]).turn,
      ],
      [1, 0],
    );
    final second = _engine.start(_rules, 2, round: 2);
    expect([second.turn, second.markOf(0)], [1, TicTacToeMark.o]);
  });

  test('a cell that is taken, off the board or after the end is refused', () {
    final state = _after([4]);
    for (final cell in [4, -1, 9]) {
      expect(_engine.allows(state, TicTacToeMove(cell)), isFalse);
      expect(
        () => _engine.play(state, TicTacToeMove(cell)),
        throwsA(isA<IllegalMove>()),
      );
    }
    final over = _after([0, 3, 1, 4, 2]);
    expect(_engine.allows(over, const TicTacToeMove(8)), isFalse);
  });

  for (final row in TicTacToePosition.rows) {
    test('three in a row on $row win', () {
      final others = [
        for (var cell = 0; cell < 9; cell++)
          if (!row.contains(cell)) cell,
      ];
      final before = _after([row[0], others[0], row[1], others[1]]);
      final Played(:state, :event) = _engine.play(
        before,
        TicTacToeMove(row[2]),
      );
      expect(state.places, {0: 1, 1: 2});
      expect([for (final seat in state.seats) seat.score], [2, 0]);
      expect(state.position.won, row);
      expect(event, containsPair('end', 'row'));
      expect(event, containsPair('win', 1));
    });
  }

  test('O can win as well, and then the other seat is first', () {
    final state = _after([0, 2, 1, 4, 8, 6]);
    expect(state.position.winner, TicTacToeMark.o);
    expect(state.places, {0: 2, 1: 1});
  });

  test('a full board without a row is a draw', () {
    final state = _after([0, 4, 8, 1, 7, 6, 2, 5, 3]);
    expect(state.turn, isNull);
    expect(state.position.won, isNull);
    expect([for (final seat in state.seats) seat.score], [1, 1]);
    expect(state.places, {0: 1, 1: 1});
  });

  test('the last cell can still win', () {
    final state = _after([0, 1, 2, 3, 4, 5, 7, 6, 8]);
    expect(state.position.isFull, isTrue);
    expect(state.position.winner, TicTacToeMark.x);
  });

  test('a room is read back as it was written', () {
    final state = _after([4, 0, 2], round: 2);
    final room = _engine.write(state, _room());
    expect(room.room.state, {'x': 1, 'b': '201010000'});
    expect(room.room.turnSeat, 0);
    final again = _engine.read(room);
    expect(again.position.text, state.position.text);
    expect(again.turn, state.turn);
    expect([for (final turn in again.at(1)!.turns) turn.cell], [4, 2]);
  });

  test('when someone left, the board is the one of the last mark', () {
    final event = TicTacToeEvent(
      position: TicTacToePosition.fromText('120000000'),
      xSeat: 1,
      cell: 1,
    );
    final state = _engine.read(
      _room(turn: null).copyWith(
        lastMove: RoomEvent(
          id: 3,
          kind: 'roll',
          round: 1,
          at: DateTime.utc(2027),
          data: event.toMap(),
        ),
      ),
    );
    expect(state.position.text, '120000000');
    expect(state.markOf(0), TicTacToeMark.o);
    expect(state.turn, isNull);
  });

  group('the computer', () {
    test('hard never loses, whoever starts', () {
      final random = Random(1);
      for (var i = 0; i < 400; i++) {
        final state = _game(
          [BotLevel.hard, BotLevel.values[i % 3]],
          random,
          round: 1 + i % 2,
        );
        expect(state.places![0], 1, reason: state.position.text);
      }
    });

    test('two that are hard always draw', () {
      final random = Random(2);
      for (var i = 0; i < 40; i++) {
        final state = _game([BotLevel.hard, BotLevel.hard], random);
        expect(state.position.won, isNull);
      }
    });

    test('medium beats easy most of the time, and can be beaten', () {
      final random = Random(3);
      var wins = 0;
      var losses = 0;
      for (var i = 0; i < 400; i++) {
        final state = _game(
          [BotLevel.medium, BotLevel.easy],
          random,
          round: 1 + i % 2,
        );
        if (state.at(0)!.score == 2) wins++;
        if (state.at(1)!.score == 2) losses++;
      }
      expect(wins, greaterThan(200));
      expect(losses, inExclusiveRange(0, 80));
    });

    test('medium takes a row before it stops one', () {
      final random = Random(4);
      for (var i = 0; i < 20; i++) {
        expect(_engine.choose(_after([0, 3, 1, 4]), random).cell, 2);
        expect(_engine.standIn(_after([0, 4, 1]), random).cell, 2);
      }
    });
  });
}
