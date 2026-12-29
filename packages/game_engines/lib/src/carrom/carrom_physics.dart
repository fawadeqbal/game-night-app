import 'dart:math' as math;
import 'dart:typed_data';

import 'package:gn_game_engines/src/carrom/carrom_board.dart';

/// Where the striker starts and how fast it goes.
final class CarromShot {
  const CarromShot({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
  });

  /// From [share] of the baseline of [side], toward ([toX], [toY]) as far as
  /// the direction goes, with [power] 0 to 1.
  factory CarromShot.toward({
    required (double, double) from,
    required double dx,
    required double dy,
    required double power,
  }) {
    final length = math.sqrt(dx * dx + dy * dy);
    final speed = fastest * power / (length == 0 ? 1 : length);
    return CarromShot(
      x: from.$1,
      y: from.$2,
      vx: _rounded(dx * speed),
      vy: _rounded(dy * speed),
    );
  }

  factory CarromShot.fromMap(Map<String, Object?> map) {
    double number(String key) => (map[key]! as num).toDouble();
    return CarromShot(
      x: number('x'),
      y: number('y'),
      vx: number('vx'),
      vy: number('vy'),
    );
  }

  static const fastest = 2600.0;

  final double x;
  final double y;
  final double vx;
  final double vy;

  double get speed => math.sqrt(vx * vx + vy * vy);

  /// Whether it goes up the board, away from the player on [side].
  bool isForwardFrom(int side) {
    final (_, y) = CarromBoard.seenFrom(
      CarromBoard.middle + vx,
      CarromBoard.middle + vy,
      side,
    );
    return speed >= 1 && y - CarromBoard.middle < -.02 * speed;
  }

  static double _rounded(double value) =>
      (value * 100 + .5).floorToDouble() / 100;

  Map<String, Object?> toMap() => {'x': x, 'y': y, 'vx': vx, 'vy': vy};

  @override
  bool operator ==(Object other) =>
      other is CarromShot &&
      other.x == x &&
      other.y == y &&
      other.vx == vx &&
      other.vy == vy;

  @override
  int get hashCode => Object.hash(x, y, vx, vy);
}

/// Something to hear and feel while a shot runs, at a [step] of it.
sealed class CarromMoment {
  const CarromMoment(this.step);

  final int step;
}

/// Two pieces hit each other, 0 to 1 hard.
final class CarromKnock extends CarromMoment {
  const CarromKnock(super.step, this.force);

  final double force;
}

/// A piece, or the striker, fell into a pocket.
final class CarromPocketed extends CarromMoment {
  const CarromPocketed(super.step, this.id, this.pocket);

  /// Null for the striker.
  final int? id;
  final int pocket;
}

/// What a shot did, from the striker leaving until everything lies still.
final class CarromRun {
  const CarromRun({
    required this.pieces,
    required this.moments,
    required this.steps,
    required this.isStrikerIn,
    required this.firstHit,
    required this.isBanked,
    required this.frames,
  });

  /// What is left on the board, before anything is put back.
  final List<CarromPiece> pieces;
  final List<CarromMoment> moments;
  final int steps;
  final bool isStrikerIn;

  /// The first piece the striker met.
  final int? firstHit;

  /// It met a cushion before that.
  final bool isBanked;

  /// Every place 60 times a second: x and y of the striker and then of the
  /// pieces in the order they were given. Not a number once one is gone.
  final List<Float64List> frames;

  static const framesPerSecond = 60;

  Duration get time => Duration(
    microseconds: (steps * 1000000 / CarromPhysics.stepsPerSecond).round(),
  );

  /// The pieces that went in, in order.
  List<int> get pocketed => [
    for (final moment in moments)
      if (moment case CarromPocketed(:final id?)) id,
  ];
}

/// How pieces move, in steps of a fixed length. It adds, multiplies and takes
/// square roots and nothing else, so every phone gets the same from the same
/// shot, and the same as the web.
abstract final class CarromPhysics {
  static const stepsPerSecond = 240;
  static const _dt = 1 / stepsPerSecond;
  static const _friction = 520;
  static const _wallBounce = .72;
  static const _pieceBounce = .92;
  static const _strikerMass = 1.6;
  static const _mostSteps = stepsPerSecond * 14;
  static const _stepsPerFrame = stepsPerSecond ~/ CarromRun.framesPerSecond;

  /// Where a hit sends things: the way the piece goes, one long, and the way
  /// the striker goes on, shorter when it goes slower. The striker came along
  /// [way], one long, and the piece lies [toward] there.
  static ({(double, double) piece, (double, double) striker}) after({
    required (double, double) way,
    required (double, double) toward,
  }) {
    final (dx, dy) = way;
    final (nx, ny) = toward;
    final length = math.sqrt(nx * nx + ny * ny);
    final (ux, uy) = length == 0 ? way : (nx / length, ny / length);
    final push =
        (1 + _pieceBounce) * (dx * ux + dy * uy) / (1 / _strikerMass + 1);
    return (
      piece: (ux, uy),
      striker: (dx - push / _strikerMass * ux, dy - push / _strikerMass * uy),
    );
  }

  /// Which way something goes on from a cushion, and how much slower: it came
  /// along [way], one long. A cushion takes speed only from the way into it, so
  /// it leaves flatter than it came. [isSide] for the left and right ones.
  static (double, double) offCushion(
    (double, double) way, {
    required bool isSide,
  }) {
    final (dx, dy) = way;
    return isSide ? (-dx * _wallBounce, dy) : (dx, -dy * _wallBounce);
  }

  static CarromRun run(
    List<CarromPiece> pieces,
    CarromShot shot, {
    bool hasFrames = false,
  }) {
    final n = pieces.length + 1;
    final x = Float64List(n)..[0] = shot.x;
    final y = Float64List(n)..[0] = shot.y;
    final vx = Float64List(n)..[0] = shot.vx;
    final vy = Float64List(n)..[0] = shot.vy;
    final on = List.filled(n, true);
    for (final (at, piece) in pieces.indexed) {
      x[at + 1] = piece.x;
      y[at + 1] = piece.y;
    }
    double radius(int at) =>
        at == 0 ? CarromBoard.strikerRadius : CarromBoard.pieceRadius;
    double lightness(int at) => at == 0 ? 1 / _strikerMass : 1;

    // Two pieces that haven't moved since they were last compared don't have
    // to be compared again. That is most of them, most of the time.
    var stirred = List.filled(n, true);
    var stirring = List.filled(n, false);

    final moments = <CarromMoment>[];
    final frames = <Float64List>[];
    void film() => frames.add(
      Float64List.fromList([
        for (var at = 0; at < n; at++) ...[
          if (on[at]) x[at] else double.nan,
          if (on[at]) y[at] else double.nan,
        ],
      ]),
    );

    var lastKnock = -99;
    int? first;
    var isBanked = false;
    var step = 0;
    for (; step < _mostSteps; step++) {
      for (var at = 0; at < n; at++) {
        if (!on[at] || (vx[at] == 0 && vy[at] == 0)) continue;
        x[at] += vx[at] * _dt;
        y[at] += vy[at] * _dt;
        stirring[at] = true;
      }
      for (var at = 0; at < n; at++) {
        if (!on[at] || !stirring[at] && !stirred[at]) continue;
        final low = radius(at);
        final high = CarromBoard.size - low;
        var hasMet = false;
        if (x[at] < low) {
          x[at] = low;
          if (vx[at] < 0) {
            vx[at] = -vx[at] * _wallBounce;
            hasMet = true;
          }
        } else if (x[at] > high) {
          x[at] = high;
          if (vx[at] > 0) {
            vx[at] = -vx[at] * _wallBounce;
            hasMet = true;
          }
        }
        if (y[at] < low) {
          y[at] = low;
          if (vy[at] < 0) {
            vy[at] = -vy[at] * _wallBounce;
            hasMet = true;
          }
        } else if (y[at] > high) {
          y[at] = high;
          if (vy[at] > 0) {
            vy[at] = -vy[at] * _wallBounce;
            hasMet = true;
          }
        }
        if (hasMet && at == 0 && first == null) isBanked = true;
      }
      for (var a = 0; a < n; a++) {
        if (!on[a]) continue;
        for (var b = a + 1; b < n; b++) {
          if (!on[b]) continue;
          if (!stirring[a] && !stirring[b] && !stirred[a] && !stirred[b]) {
            continue;
          }
          final dx = x[b] - x[a];
          final dy = y[b] - y[a];
          final reach = radius(a) + radius(b);
          final square = dx * dx + dy * dy;
          if (square >= reach * reach || square == 0) continue;
          if (a == 0) first ??= pieces[b - 1].id;
          final away = math.sqrt(square);
          final nx = dx / away;
          final ny = dy / away;
          final over = reach - away;
          final lightA = lightness(a);
          final lightB = lightness(b);
          final both = lightA + lightB;
          x[a] -= nx * over * lightA / both;
          y[a] -= ny * over * lightA / both;
          x[b] += nx * over * lightB / both;
          y[b] += ny * over * lightB / both;
          stirring[a] = stirring[b] = true;
          final closing = (vx[b] - vx[a]) * nx + (vy[b] - vy[a]) * ny;
          if (closing >= 0) continue;
          final push = -(1 + _pieceBounce) * closing / both;
          vx[a] -= push * lightA * nx;
          vy[a] -= push * lightA * ny;
          vx[b] += push * lightB * nx;
          vy[b] += push * lightB * ny;
          if (push > 120 && step - lastKnock > 5) {
            lastKnock = step;
            moments.add(CarromKnock(step, math.min(1, push / 1400)));
          }
        }
      }
      var isMoving = false;
      for (var at = 0; at < n; at++) {
        if (!on[at]) continue;
        for (final (pocket, (px, py)) in CarromBoard.pockets.indexed) {
          final dx = x[at] - px;
          final dy = y[at] - py;
          if (dx * dx + dy * dy <
              CarromBoard.pocketRadius * CarromBoard.pocketRadius) {
            on[at] = false;
            vx[at] = vy[at] = 0;
            moments.add(
              CarromPocketed(step, at == 0 ? null : pieces[at - 1].id, pocket),
            );
            break;
          }
        }
        if (!on[at]) continue;
        final square = vx[at] * vx[at] + vy[at] * vy[at];
        if (square <= 0) continue;
        final speed = math.sqrt(square);
        final slower = speed - _friction * _dt;
        if (slower <= 3) {
          vx[at] = 0;
          vy[at] = 0;
        } else {
          final share = slower / speed;
          vx[at] *= share;
          vy[at] *= share;
          isMoving = true;
        }
      }
      if (hasFrames && step % _stepsPerFrame == 0) film();
      if (!isMoving) break;
      final spare = stirred;
      stirred = stirring;
      stirring = spare..fillRange(0, n, false);
    }
    if (hasFrames) film();
    return CarromRun(
      pieces: [
        for (var at = 1; at < n; at++)
          if (on[at])
            (
              id: pieces[at - 1].id,
              x: CarromBoard.rounded(x[at]),
              y: CarromBoard.rounded(y[at]),
            ),
      ],
      moments: moments,
      steps: step,
      isStrikerIn: !on[0],
      firstHit: first,
      isBanked: isBanked,
      frames: frames,
    );
  }
}
