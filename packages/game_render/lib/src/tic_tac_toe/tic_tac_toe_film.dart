import 'package:flutter/animation.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Where a mark is on its way: how much of it is drawn, and how much of the
/// line through three in a row. Both go from 0 to 1.
typedef TicTacToeFrame = ({double mark, double row});

/// A mark as the board shows it: it is drawn, and three in a row are struck
/// through.
final class TicTacToeFilm {
  const TicTacToeFilm({required this.position, required this.cell});

  factory TicTacToeFilm.of(TicTacToeEvent event) =>
      TicTacToeFilm(position: event.position, cell: event.cell);

  static const _draw = Duration(milliseconds: 340);
  static const _strike = Duration(milliseconds: 420);
  static const _rest = Duration(milliseconds: 120);

  /// Time to read how it ended.
  static const _last = Duration(milliseconds: 1700);

  /// The board with the mark on it.
  final TicTacToePosition position;
  final int cell;

  bool get _hasRow => position.won != null;
  bool get _isEnd => _hasRow || position.isFull;

  /// From when everything it did can be seen.
  Duration get landing => _hasRow ? _draw + _strike : _draw;

  Duration get total => landing + (_isEnd ? _last : _rest);

  TicTacToeFrame at(Duration time) => (
    mark: Curves.easeOut.transform(_share(time, _draw)),
    row: _hasRow
        ? Curves.easeInOut.transform(_share(time - _draw, _strike))
        : 0,
  );

  static double _share(Duration part, Duration whole) =>
      (part.inMicroseconds / whole.inMicroseconds).clamp(0, 1);
}
