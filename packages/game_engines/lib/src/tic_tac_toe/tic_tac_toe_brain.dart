import 'dart:math';

import 'package:gn_game_engines/src/game_engine.dart';
import 'package:gn_game_engines/src/tic_tac_toe/tic_tac_toe_position.dart';

/// How the computer plays. Easy often just plays somewhere. Medium takes a
/// row and stops one, and can be beaten with two rows at once. Hard looks at
/// every game there is, so it never loses.
final class TicTacToeBrain {
  const TicTacToeBrain(this._random, this._level);

  final Random _random;
  final BotLevel _level;

  /// How often an easy player doesn't look at the board at all.
  static const _careless = .6;
  static const _middle = 4;

  int best(TicTacToePosition position) => switch (_level) {
    BotLevel.easy when _random.nextDouble() < _careless => _any(position.open),
    BotLevel.easy || BotLevel.medium => _sensible(position),
    BotLevel.hard => _perfect(position),
  };

  int _any(List<int> cells) => cells[_random.nextInt(cells.length)];

  int _sensible(TicTacToePosition position) {
    final me = position.next;
    for (final cells in [position.winsFor(me), position.winsFor(me.other)]) {
      if (cells.isNotEmpty) return _any(cells);
    }
    final open = position.open;
    return open.contains(_middle) && _random.nextBool() ? _middle : _any(open);
  }

  int _perfect(TicTacToePosition position) {
    final worth = {
      for (final cell in position.open) cell: -_worth(position.marked(cell)),
    };
    final most = worth.values.reduce(max);
    return _any([
      for (final MapEntry(:key, :value) in worth.entries)
        if (value == most) key,
    ]);
  }

  /// What [position] is worth to who goes next: above zero when they can win,
  /// and more the sooner they do.
  static int _worth(TicTacToePosition position) {
    final left = TicTacToePosition.cells - position.made;
    if (position.won != null) return -1 - left;
    if (position.isFull) return 0;
    return position.open
        .map((cell) => -_worth(position.marked(cell)))
        .reduce(max);
  }
}
