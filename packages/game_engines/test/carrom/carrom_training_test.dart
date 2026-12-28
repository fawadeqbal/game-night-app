import 'dart:math';

import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

/// [shot] aimed [degrees] beside and pulled [power] more.
CarromShot _off(CarromShot shot, double degrees, double power) {
  final turn = degrees * pi / 180;
  return CarromShot.toward(
    from: (shot.x, shot.y),
    dx: shot.vx * cos(turn) - shot.vy * sin(turn),
    dy: shot.vx * sin(turn) + shot.vy * cos(turn),
    power: (shot.speed / CarromShot.fastest + power).clamp(0, 1),
  );
}

/// The striker leaves the baseline like this and touches nothing.
const _miss = CarromShot(x: 500, y: 860, vx: 0, vy: -300);

void main() {
  final lessons = CarromLessons.all;

  test('ten for a stage, each with a place of its own', () {
    expect(lessons.map((lesson) => lesson.id).toSet(), hasLength(10));
    expect(CarromLessons.of(1).map((lesson) => lesson.place), [
      for (var place = 1; place <= 10; place++) place,
    ]);
    expect(CarromLessons.byId('carrom-1-03')?.place, 3);
    expect(CarromLessons.byId('carrom-9-03'), isNull);
  });

  for (final lesson in lessons) {
    group(lesson.id, () {
      test('is laid out as pieces can lie', () {
        for (final (at, piece) in lesson.pieces.indexed) {
          expect(
            [piece.x, piece.y],
            everyElement(
              inInclusiveRange(
                CarromBoard.pieceRadius,
                CarromBoard.size - CarromBoard.pieceRadius,
              ),
            ),
          );
          for (final other in lesson.pieces.skip(at + 1)) {
            final (x, y) = (piece.x - other.x, piece.y - other.y);
            expect(sqrt(x * x + y * y), greaterThan(52));
          }
          for (final (x, y) in CarromBoard.pockets) {
            final (across, down) = (piece.x - x, piece.y - y);
            expect(sqrt(across * across + down * down), greaterThan(44));
          }
        }
        expect(CarromLesson.isSolved(lesson.pieces), isFalse);
      });

      test('its answer solves it with three stars', () {
        expect(lesson.answer, hasLength(lesson.par));
        expect(lesson.starsOf(lesson.answer), CarromLesson.mostStars);
        const engine = CarromEngine();
        var board = lesson.pieces;
        for (final shot in lesson.answer) {
          final state = CarromLesson.stateOf(board);
          expect(engine.allows(state, engine.strokeOf(state, shot)), isTrue);
          board = CarromLesson.play(board, shot).stroke.board;
        }
      });

      test('a hand that shakes a little solves it too', () {
        // Half a degree beside and a twelfth of the bar too much or little,
        // for each shot of it by itself.
        var board = lesson.pieces;
        for (final shot in lesson.answer) {
          final whites = board.length;
          for (final degrees in const [-.5, -.25, .0, .25, .5]) {
            for (final power in const [-.08, .0, .08]) {
              final event = CarromLesson.play(
                board,
                _off(shot, degrees, power),
              );
              expect(
                event.stroke.board.length,
                lessThan(whites),
                reason: '$degrees degrees, $power power',
              );
            }
          }
          board = CarromLesson.play(board, shot).stroke.board;
        }
      });
    });
  }

  test('each shot too many takes a star, and then the try is over', () {
    final lesson = lessons.first;
    final right = lesson.answer.single;
    expect(lesson.mostShots, 3);
    expect(lesson.starsOf([_miss, right]), 2);
    expect(lesson.starsOf([_miss, _miss, right]), 1);
    expect(lesson.starsOf([_miss, _miss, _miss, right]), isNull);
    expect(lesson.starsOf([_miss]), isNull);
    expect(lesson.starsOf(const []), isNull);
  });

  test('straight and hard, the striker follows: the board goes back', () {
    final lesson = CarromLessons.byId('carrom-1-04')!;
    final piece = lesson.pieces.single;
    final event = CarromLesson.play(
      lesson.pieces,
      CarromShot.toward(
        from: (500, 860),
        dx: 960 - 500,
        dy: 40 - 860,
        power: .8,
      ),
    );
    expect(event.verdict.foul, CarromFoul.striker);
    expect(event.verdict.returned, [piece.id]);
    expect(event.stroke.board, lesson.pieces);
  });

  test('a black piece in a pocket comes back too', () {
    const pieces = [(id: 2, x: 57.0, y: 128.0), (id: 1, x: 800.0, y: 300.0)];
    final event = CarromLesson.play(pieces, lessons.first.answer.single);
    expect(event.verdict.foul, isNull);
    expect(event.verdict.returned, [2]);
    expect(event.verdict.shootsAgain, isFalse);
    expect(event.stroke.board, pieces);
  });

  test('from the middle the black piece is in the way', () {
    final lesson = CarromLessons.byId('carrom-1-02')!;
    final ways = [
      for (var degrees = 24.0; degrees < 36; degrees += .25)
        CarromLesson.play(
          lesson.pieces,
          _off(const CarromShot(x: 500, y: 860, vx: 0, vy: -1300), degrees, 0),
        ).verdict.shootsAgain,
    ];
    expect(ways.where((isIn) => isIn).length, lessThan(4));
  });
}
