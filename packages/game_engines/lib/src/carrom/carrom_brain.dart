import 'dart:math';

import 'package:gn_game_engines/src/carrom/carrom_board.dart';
import 'package:gn_game_engines/src/carrom/carrom_game.dart';
import 'package:gn_game_engines/src/carrom/carrom_physics.dart';
import 'package:gn_game_engines/src/carrom/carrom_rulebook.dart';
import 'package:gn_game_engines/src/carrom/carrom_state.dart';
import 'package:gn_game_engines/src/carrom/carrom_stroke.dart';
import 'package:gn_game_engines/src/carrom/carrom_verdict.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// The computer's shot. It tries the striker at a few places, aims its own
/// pieces at the pockets near them, plays every such shot out and takes the
/// one the rules like best. When none of those pockets anything it looks all
/// round, cushions included. Then its hand shakes a little, less at a higher
/// level.
final class CarromBrain {
  const CarromBrain(this.state, this.random, this.level);

  static const _spots = [.1, .3, .5, .7, .9];
  static const _powers = [.42, .62];
  static const _breakPower = .95;
  static const _pockets = 2;

  /// A shot worth less than this pockets nothing of use.
  static const _useful = 8.0;

  /// Looking all round: how many directions up the board, and how hard.
  static const _directions = 29;
  static const _roundPowers = [.35, .6, .9];

  final CarromState state;
  final Random random;
  final BotLevel level;

  /// How far a shot can go wrong, in radians to either side.
  double get _shake => switch (level) {
    BotLevel.easy => .05,
    BotLevel.medium => .02,
    BotLevel.hard => .007,
  };

  CarromGame get _game => state.game;
  int get _seat => state.turn!;
  int get _side => _game.sideOf(_seat);
  CarromColor get _mine => _game.colorOf(_game.teamOf(_seat));

  CarromShot choose() {
    final aimed = _best(_aims());
    final wanted = aimed != null && aimed.worth >= _useful
        ? aimed.shot
        : _best([?aimed?.shot, ..._allRound()])?.shot ?? _anywhere();
    final turn = (random.nextDouble() * 2 - 1) * _shake;
    final (across, down) = (cos(turn), sin(turn));
    final CarromShot(:x, :y, :vx, :vy) = wanted;
    final shaken = CarromShot.toward(
      from: (x, y),
      dx: vx * across - vy * down,
      dy: vx * down + vy * across,
      power: wanted.speed / CarromShot.fastest,
    );
    return shaken.isForwardFrom(_side) ? shaken : wanted;
  }

  /// The shot that sends a piece straight to a pocket and pays best right now.
  /// Null when nothing is in reach.
  CarromShot? get plain => _best(_aims(), isPlain: true)?.shot;

  ({CarromShot shot, double worth})? _best(
    Iterable<CarromShot> shots, {
    bool isPlain = false,
  }) {
    ({CarromShot shot, double worth})? best;
    for (final shot in shots) {
      final value = _worth(shot, isPlain: isPlain);
      if (best == null || value > best.worth) best = (shot: shot, worth: value);
    }
    return best;
  }

  Iterable<(double, double)> get _freeSpots => _spots
      .map((share) => CarromBoard.spotOn(share, _side))
      .where((at) => !CarromBoard.isTaken(state.pieces, at.$1, at.$2));

  /// Up the board, for when there is no room on any of the usual places.
  CarromShot _anywhere() {
    const steps = 60;
    final spots = [
      for (var step = 0; step <= steps; step++)
        CarromBoard.spotOn(step / steps, _side),
    ];
    final from = spots.firstWhere(
      (at) => !CarromBoard.isTaken(state.pieces, at.$1, at.$2),
      orElse: () => spots.first,
    );
    final (toX, toY) = CarromBoard.turned(CarromBoard.middle, 300, _side);
    return CarromShot.toward(
      from: from,
      dx: toX - from.$1,
      dy: toY - from.$2,
      power: _powers.last,
    );
  }

  Iterable<CarromShot> _allRound() sync* {
    for (final from in _freeSpots) {
      for (var at = 1; at < _directions; at++) {
        final turn = pi * at / _directions;
        final (dx, dy) = CarromBoard.turned(
          CarromBoard.middle - cos(turn),
          CarromBoard.middle - sin(turn),
          _side,
        );
        for (final power in _roundPowers) {
          final shot = CarromShot.toward(
            from: from,
            dx: dx - CarromBoard.middle,
            dy: dy - CarromBoard.middle,
            power: power,
          );
          if (shot.isForwardFrom(_side)) yield shot;
        }
      }
    }
  }

  /// The shots that send a piece straight to a pocket, and the break.
  Iterable<CarromShot> _aims() sync* {
    final hasOwn = _game.leftOf(_mine) < _mine.pieces.length;
    final wanted = [
      for (final piece in state.pieces)
        if (CarromColor.of(piece.id) == _mine ||
            (piece.id == CarromBoard.queen && hasOwn))
          if (CarromBoard.seenFrom(piece.x, piece.y, _side).$2 <
              CarromBoard.behind)
            piece,
    ];
    final targets = wanted.isEmpty ? state.pieces : wanted;
    for (final from in _freeSpots) {
      final (x, y) = from;
      final aims = [
        if (!_game.hasBroken)
          (CarromBoard.middle - x, CarromBoard.middle - y, _breakPower),
        for (final piece in targets)
          for (final (toX, toY) in _behind(piece))
            for (final power in _powers) (toX - x, toY - y, power),
      ];
      for (final (dx, dy, power) in aims) {
        final shot = CarromShot.toward(
          from: from,
          dx: dx,
          dy: dy,
          power: power,
        );
        if (shot.isForwardFrom(_side)) yield shot;
      }
    }
  }

  /// Where the striker has to meet [piece] to send it to the pockets near it.
  static Iterable<(double, double)> _behind(CarromPiece piece) {
    double far((double, double) pocket) {
      final (x, y) = (pocket.$1 - piece.x, pocket.$2 - piece.y);
      return x * x + y * y;
    }

    final near = [...CarromBoard.pockets.indexed]
      ..sort((a, b) {
        final order = far(a.$2).compareTo(far(b.$2));
        return order == 0 ? a.$1.compareTo(b.$1) : order;
      });
    return near.take(_pockets).map((one) {
      final (x, y) = (one.$2.$1 - piece.x, one.$2.$2 - piece.y);
      final length = sqrt(x * x + y * y);
      const reach = CarromBoard.pieceRadius + CarromBoard.strikerRadius;
      return (piece.x - x / length * reach, piece.y - y / length * reach);
    });
  }

  /// Their last piece can't go in before the queen is covered, so with two
  /// left she comes first. With one left it is worth the penalty: the piece
  /// that comes back is there to cover her with.
  int _foresight(CarromVerdict verdict, int own) {
    if (_game.queenOf != CarromGame.none) return 0;
    final left = _game.leftOf(_mine);
    if (left == 2 && own == 1 && verdict.queen == null) return -14;
    return left == 1 && verdict.illegal == CarromIllegal.last ? 26 : 0;
  }

  /// How good the rules make [shot], and unless [isPlain] what it leads to.
  double _worth(CarromShot shot, {required bool isPlain}) {
    final facts = CarromStroke.of(
      shot,
      game: _game,
      pieces: state.pieces,
      seat: _seat,
      seats: state.order,
    ).facts;
    final verdict = CarromRulebook.stroke(
      _game,
      _seat,
      facts,
      state.order,
    ).verdict;
    int down(CarromColor color) => facts.pocketed
        .where((id) => CarromColor.of(id) == color)
        .where((id) => !verdict.returned.contains(id))
        .length;
    final own = down(_mine);
    return own * 10.0 -
        down(_mine.other) * 6 +
        (verdict.shootsAgain ? 6 : 0) +
        (facts.hasTouched ? 1 : 0) +
        switch (verdict.queen) {
          CarromQueen.cover => 25,
          CarromQueen.pend => 8,
          CarromQueen.early || CarromQueen.back => -4,
          null => 0,
        } -
        (verdict.foul != null || verdict.illegal != null ? 30 : 0) -
        (verdict.isNoBreak ? 15 : 0) +
        (verdict.winner != null ? 60 : 0) +
        (isPlain ? 0 : _foresight(verdict, own));
  }
}
