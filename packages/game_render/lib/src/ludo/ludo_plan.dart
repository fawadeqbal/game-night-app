import 'package:flutter/widgets.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// A place on the board, in squares from its middle: [x] to the right, [y]
/// away from the player and [z] up. A piece there is [scale] times its size.
typedef LudoSpot = ({double x, double y, double z, double scale});

/// A piece: whose it is, and which.
typedef LudoPieceId = ({int seat, int piece});

/// Where everything is on a Ludo board. The pictures of the board are made by
/// the same measures, in `tools/art/ludo`.
abstract final class LudoPlan {
  /// What the picture of the board shows, in squares, and the part of it that
  /// is the board without its shadow.
  static const picture = Size(18, 17);
  static const board = Rect.fromLTRB(.55, .62, 17.45, 15.74);

  /// The camera looks down at 30 degrees, with parallel lines.
  static const _away = .8660254;
  static const _up = .5;

  /// How flat a circle on the board looks.
  static const double flat = _away;

  /// How high the squares lie, and the hollows of the yards.
  static const _onSquare = .16;
  static const _inYard = .072;
  static const double yardTop = .275;

  /// Where a spot is in the picture.
  static Offset at(double x, double y, double z) =>
      Offset(x + 9, 8.2 - y * _away - z * _up);

  static Offset of(LudoSpot spot) => at(spot.x, spot.y, spot.z);

  /// The first corner's quarter of the way round, on a grid of 15 by 15 from
  /// the top left.
  static const _quarter = [
    (6, 13), (6, 12), (6, 11), (6, 10), (6, 9), //
    (5, 8), (4, 8), (3, 8), (2, 8), (1, 8), (0, 8), (0, 7), (0, 6),
  ];

  static const _yard = 4.5;

  /// From the middle of a yard to its hollows.
  static const _hollow = 1.02;

  /// The same place seen from another [corner], clockwise.
  static (double, double) _turned(double x, double y, int corner) =>
      switch (corner % LudoTrack.corners) {
        0 => (x, y),
        1 => (y, -x),
        2 => (-x, -y),
        _ => (-y, x),
      };

  static (double, double) yardOf(int corner) => _turned(-_yard, -_yard, corner);

  /// The middle of the square under a piece of [corner] on [step].
  static LudoSpot squareAt(int corner, int step) {
    final square = LudoTrack.squareOf(corner, step);
    final ((column, row), from) = square == null
        ? ((7, 13 - (step - LudoTrack.lastOnTrack - 1)), corner)
        : (_quarter[square % 13], square ~/ 13);
    final (x, y) = _turned(column - 7, 7.0 - row, from);
    return (x: x, y: y, z: _onSquare, scale: 1);
  }

  static LudoSpot _inYardOf(int corner, int piece, int pieces) {
    // Two of them stand across from each other.
    final at = pieces == 2 ? piece * 3 : piece;
    final (x, y) = yardOf(corner);
    return (
      x: x + (at.isOdd ? _hollow : -_hollow),
      y: y + (at > 1 ? -_hollow : _hollow),
      z: _inYard,
      scale: 1,
    );
  }

  static LudoSpot _homeOf(int corner, int at, int count) {
    final (x, y) = _turned((at - (count - 1) / 2) * .62, -1.08, corner);
    return (x: x, y: y, z: _onSquare, scale: .72);
  }

  /// How pieces on the same square stand, and how small.
  static ({List<Offset> places, double scale}) _shared(int count) =>
      switch (count) {
        1 => (places: const [Offset.zero], scale: 1),
        2 => (places: const [Offset(-.21, .06), Offset(.21, -.06)], scale: .84),
        3 => (
          places: const [Offset(-.24, .16), Offset(.24, .16), Offset(0, -.18)],
          scale: .74,
        ),
        _ => (
          places: [
            for (var at = 0; at < count; at++)
              Offset(at.isOdd ? .23 : -.23, .22 - .4 * (at ~/ 2)),
          ],
          scale: .66,
        ),
      };

  /// Where every piece stands.
  static Map<LudoPieceId, LudoSpot> spotsOf(Iterable<LudoSeat> seats) {
    final spots = <LudoPieceId, LudoSpot>{};
    final onSquare = <LudoSpot, List<LudoPieceId>>{};
    for (final LudoSeat(:seat, :corner, :pieces, :home) in seats) {
      var atHome = 0;
      for (final (piece, step) in pieces.indexed) {
        final id = (seat: seat, piece: piece);
        switch (step) {
          case LudoTrack.yard:
            spots[id] = _inYardOf(corner, piece, pieces.length);
          case LudoTrack.home:
            spots[id] = _homeOf(corner, atHome++, home);
          default:
            (onSquare[squareAt(corner, step)] ??= []).add(id);
        }
      }
    }
    for (final MapEntry(key: square, value: ids) in onSquare.entries) {
      final (:places, :scale) = _shared(ids.length);
      for (final (at, id) in ids.indexed) {
        spots[id] = (
          x: square.x + places[at].dx,
          y: square.y + places[at].dy,
          z: square.z,
          scale: scale,
        );
      }
    }
    return spots;
  }
}
