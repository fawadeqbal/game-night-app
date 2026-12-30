import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

const _engine = CarromEngine();

void main() {
  group('a shot', () {
    final state = _engine.start(const GameRules.carrom(), 2);
    bool allows(double x, double y, double vx, double vy) => _engine.allows(
      state,
      _engine.strokeOf(state, CarromShot(x: x, y: y, vx: vx, vy: vy)),
    );

    test('starts on their baseline and goes up the board', () {
      expect(allows(500, 860, 0, -900), isTrue);
      expect(allows(500, 800, 0, -900), isFalse);
      expect(allows(150, 860, 0, -900), isFalse);
      expect(allows(500, 860, 900, 0), isFalse);
      expect(allows(500, 860, 0, 900), isFalse);
      expect(allows(500, 860, 900, -60), isTrue);
      expect(allows(500, 860, 0, 0), isFalse);
      expect(allows(500, 860, 0, -2700), isFalse);
      expect(allows(500, 140, 0, 900), isFalse);
    });

    test('starts on a red circle or clear of it, never on a part', () {
      for (final x in <double>[200, 263, 500, 737, 800]) {
        expect(allows(x, 860, 0, -900), isTrue, reason: '$x');
      }
      for (final x in <double>[215, 255, 745, 790]) {
        expect(allows(x, 860, 0, -900), isFalse, reason: '$x');
      }
      for (var side = 0; side < 4; side++) {
        for (var share = 0.0; share <= 1; share += .01) {
          final (x, y) = CarromBoard.spotOn(share, side);
          expect(CarromBoard.isSpot(x, y, side), isTrue, reason: '$x $y');
        }
      }
    });

    test('goes up the board from every side, the computer\'s too', () {
      final random = Random(4);
      const rules = GameRules.carrom(players: 4);
      final start = _engine.start(rules, 4);
      for (var turn = 0; turn < 4; turn++) {
        final side = start.game.sideOf(turn);
        // Everything lies behind them, where a shot straight at it goes back.
        final pieces = <CarromPiece>[
          for (final (at, id) in const [0, 1, 2, 3, 4].indexed)
            if (CarromBoard.turned(150 + 170.0 * at, 965, side) case (
              final x,
              final y,
            ))
              (id: id, x: x, y: y),
        ];
        final state = CarromState(
          rules: rules,
          game: start.game.copyWith(
            hasBroken: true,
            pieces: [for (final piece in pieces) piece.id],
          ),
          pieces: pieces,
          seats: start.seats,
          turn: turn,
        );
        for (final level in BotLevel.values) {
          for (var time = 0; time < 4; time++) {
            final stroke = _engine.choose(state, random, level: level);
            expect(stroke.shot!.isForwardFrom(side), isTrue);
            expect(_engine.allows(state, stroke), isTrue);
          }
        }
        for (final (vx, vy) in const [(0.0, 900.0), (900.0, 0.0)]) {
          final (toX, toY) = CarromBoard.turned(500 + vx, 500 + vy, side);
          final (x, y) = CarromBoard.spotOn(.5, side);
          final back = CarromShot(x: x, y: y, vx: toX - 500, vy: toY - 500);
          expect(_engine.allows(state, _engine.strokeOf(state, back)), isFalse);
        }
      }
    });

    test('never starts on a piece', () {
      final crowded = CarromState(
        rules: state.rules,
        game: state.game,
        pieces: const [(id: 1, x: 510, y: 850)],
        seats: state.seats,
        turn: 0,
      );
      final stroke = CarromStroke(
        shot: const CarromShot(x: 500, y: 860, vx: 0, vy: -900),
        facts: CarromStroke.nothing,
        board: crowded.pieces,
      );
      expect(_engine.allows(crowded, stroke), isFalse);
    });

    test('is refused when the board does not fit the rules', () {
      final stroke = CarromStroke(
        shot: const CarromShot(x: 500, y: 860, vx: 0, vy: -900),
        facts: (
          pocketed: [CarromColor.white.pieces.first],
          isStrikerIn: false,
          hasTouched: true,
        ),
        board: CarromBoard.rack,
      );
      expect(() => _engine.play(state, stroke), throwsA(isA<IllegalMove>()));
    });

    test('films every place it was in', () {
      final run = CarromPhysics.run(
        CarromBoard.rack,
        const CarromShot(x: 500, y: 860, vx: 0, vy: -2400),
        hasFrames: true,
      );
      expect(run.frames.length, greaterThan(60));
      expect(run.frames.first.length, 2 * 20);
      expect(
        run.time.inMilliseconds,
        closeTo(run.frames.length * 1000 / CarromRun.framesPerSecond, 40),
      );
      expect(run.moments.whereType<CarromKnock>(), isNotEmpty);
    });
  });

  test('the striker covers a red circle or stays clear of it', () {
    expect(CarromBoard.spotOn(0, 0), (200, 860));
    expect(CarromBoard.spotOn(.04, 0), (200, 860));
    expect(CarromBoard.spotOn(.06, 0), (263, 860));
    expect(CarromBoard.spotOn(1, 2), (200, 140));
    for (var side = 0; side < 4; side++) {
      final (x, y) = CarromBoard.spotOn(.3, side);
      expect(CarromBoard.seenFrom(x, y, side), (380, 860));
    }
  });
}
