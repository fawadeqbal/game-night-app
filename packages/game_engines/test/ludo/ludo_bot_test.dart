import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

const _engine = LudoEngine();

/// Plays a game where every seat has its own level, and returns how it ended
/// with the number of rolls. [check] sees every move.
(LudoState, int) _game(
  LudoRules rules,
  List<BotLevel> levels,
  Random random, {
  void Function(LudoState before, LudoMove move, LudoState after)? check,
}) {
  var state = _engine.start(
    rules,
    levels.length,
    round: 1 + random.nextInt(levels.length),
  );
  var rolls = 0;
  while (state.turn != null) {
    final move = _engine.choose(state, random, level: levels[state.turn!]);
    if (move is LudoRoll) rolls++;
    final after = _engine.play(state, move).state;
    check?.call(state, move, after);
    state = after;
  }
  return (state, rolls);
}

/// How often the first side wins, from 0 to 1.
double _winsOf(LudoRules rules, List<BotLevel> levels, {int games = 600}) {
  final random = Random(7);
  var wins = 0;
  for (var i = 0; i < games; i++) {
    if (_game(rules, levels, random).$1.winner == 0) wins++;
  }
  return wins / games;
}

void main() {
  test('three thousand games never break a rule, and always end', () {
    final random = Random(1);
    for (var i = 0; i < 3000; i++) {
      final teams = i % 4 == 0;
      final rules = LudoRules(teams: teams, pieces: i % 3 == 0 ? 2 : 4);
      final players = teams ? 4 : 2 + i % 3;
      var inARow = 0;
      final (state, rolls) = _game(
        rules,
        [
          for (var seat = 0; seat < players; seat++)
            BotLevel.values[random.nextInt(3)],
        ],
        random,
        check: (before, move, after) {
          for (final one in after.seats) {
            for (final step in one.pieces) {
              if (step < LudoTrack.yard || step > LudoTrack.home) {
                fail('a piece is on $step');
              }
            }
          }
          _nobodyShares(after);
          if (move is LudoRoll) {
            inARow = move.face == 6 ? inARow + 1 : 0;
            if (inARow == 3) {
              if (after.turn == before.turn) fail('a third six went on');
              inARow = 0;
            }
          }
          if (after.turn != before.turn) inARow = 0;
        },
      );
      expect(rolls, lessThan(3000));
      final winners = state.seats.where(
        (one) => state.sideOf(one) == state.winner,
      );
      expect(winners, hasLength(teams ? 2 : 1));
      expect(winners.every((one) => one.isDone), isTrue);
      for (final one in state.seats) {
        if (!winners.contains(one)) {
          expect(one.score, lessThan(winners.first.score));
        }
      }
    }
  });

  test('a better computer wins more often', () {
    const easy = BotLevel.easy;
    const medium = BotLevel.medium;
    const hard = BotLevel.hard;
    const solo = LudoRules();
    const teams = LudoRules(teams: true);
    final found = [
      _winsOf(solo, [medium, easy]),
      _winsOf(solo, [hard, medium]),
      _winsOf(teams, [hard, easy, hard, easy]),
    ];
    printOnFailure('$found');
    expect(found[0], greaterThan(.6));
    expect(found[1], greaterThan(.53));
    expect(found[2], greaterThan(.7));
  });
}

/// Off the safe squares nobody stands with someone of another side.
void _nobodyShares(LudoState state) {
  final sides = <int, int>{};
  for (final one in state.seats) {
    for (final step in one.pieces) {
      final square = LudoTrack.squareOf(one.corner, step);
      if (square == null || LudoTrack.isSafeSquare(square)) continue;
      final side = sides.putIfAbsent(square, () => state.sideOf(one));
      if (side != state.sideOf(one)) fail('two sides share square $square');
    }
  }
}
