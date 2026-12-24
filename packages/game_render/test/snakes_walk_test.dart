import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_game_render/src/snakes/board_geometry.dart';

SnakesWalk _walk(
  int from,
  int face, {
  int? place,
  SnakesLevel level = SnakesLevel.hard,
}) {
  final land = from + face > 100 ? from : from + face;
  return SnakesWalk(
    SnakesRoll(
      move: SnakesMove(
        face: face,
        from: from,
        land: land,
        to: SnakesBoard.after(land, level),
        isOver: from + face > 100,
      ),
      place: place,
    ),
    level,
  );
}

void main() {
  test('the squares run to and fro from the bottom left', () {
    expect(centreOf(1), const Offset(50, 950));
    expect(centreOf(10), const Offset(950, 950));
    expect(centreOf(11), const Offset(950, 850));
    expect(centreOf(100), const Offset(50, 50));
  });

  test('pawns on one square stand next to each other, inside it', () {
    // How wide the base is, and the head and where it is over the foot, for
    // the pawn of a board of 1000.
    const base = 61.5;
    const head = 46.3;
    for (var count = 2; count <= 8; count++) {
      final places = spread(count);
      expect(places, hasLength(count));
      for (final (at, one) in places.indexed) {
        expect(one.at.dx.abs() + base * one.size / 2, lessThan(tileUnits / 2));
        for (final other in places.skip(at + 1)) {
          final apart = other.at - one.at;
          // No head is behind another's.
          expect(
            apart.distance,
            greaterThan(head * one.size),
            reason: '$count',
          );
          if (apart.dy == 0) {
            expect(apart.dx, greaterThan(base * one.size), reason: '$count');
          }
        }
      }
    }
  });

  test('every snake lies from its head to its tail', () {
    for (final snake in SnakesLevel.values.expand(snakesOf)) {
      expect(snake.at(0), centreOf(snake.head));
      expect((snake.at(1) - centreOf(snake.tail)).distance, lessThan(1));
      final board = const Rect.fromLTWH(0, 0, boardUnits, boardUnits);
      expect(
        snake.spine.every(board.contains),
        isTrue,
        reason: '${snake.head}',
      );
    }
  });

  test('a walk goes through its stages in order and ends where it should', () {
    for (final (walk, end) in [
      (_walk(0, 2), 23),
      (_walk(12, 5), 7),
      (_walk(20, 4), 24),
      (_walk(98, 5), 98),
      (_walk(98, 2, place: 1), 100),
    ]) {
      var last = SnakesStage.rolling;
      Offset? before;
      for (var at = 0; at <= walk.total.inMilliseconds; at += 16) {
        final time = Duration(milliseconds: at);
        final stage = walk.stageAt(time);
        expect(stage.index, greaterThanOrEqualTo(last.index));
        final spot = walk.spotAt(time).at;
        // It never jumps.
        if (before != null) expect((spot - before).distance, lessThan(40));
        (last, before) = (stage, spot);
      }
      expect(last, SnakesStage.done);
      expect(before, centreOf(end));
    }
  });

  test('every snake of every level is followed down its back', () {
    for (final level in SnakesLevel.values) {
      for (final snake in snakesOf(level)) {
        final walk = _walk(snake.head - 1, 1, level: level);
        expect(walk.move.to, snake.tail);
        final onIt = [
          for (var at = 0; at <= walk.total.inMilliseconds; at += 16)
            if (Duration(milliseconds: at) case final time
                when walk.stageAt(time) == SnakesStage.carried)
              walk.spotAt(time),
        ];
        expect(onIt.length, greaterThan(90));
        for (final (:at, :lift) in onIt) {
          final nearest = snake.spine
              .map((point) => (point - at).distance)
              .reduce((a, b) => a < b ? a : b);
          expect(nearest, lessThan(5), reason: '${level.name} ${snake.head}');
          expect(lift, 0);
        }
      }
    }
  });

  test('a snake is slid down as fast in its bends as between them', () {
    for (final snake in snakesOf(SnakesLevel.hard)) {
      final steps = [
        for (var at = 0; at < 50; at++)
          (snake.at((at + 1) / 50) - snake.at(at / 50)).distance,
      ]..sort();
      expect(steps.last / steps.first, lessThan(1.15), reason: '${snake.head}');
    }
  });

  test('the board is as long busy on every level', () {
    for (final level in SnakesLevel.values) {
      final walk = _walk(12, 5, level: level);
      expect(walk.total, SnakesWalk.timeOf(SnakesRoll(move: walk.move)));
    }
  });
}
