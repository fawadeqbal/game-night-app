import 'package:gn_domain/gn_domain.dart';

/// Where the ladders and the snakes are. The same as the server's
/// `snakes_jump`.
abstract final class SnakesBoard {
  static const goal = 100;

  /// From the foot of each ladder to its top. The same on every board.
  static const ladders = {2: 23, 8: 34, 20: 77, 32: 68, 41: 79, 74: 88, 82: 98};

  static const _easy = {17: 7, 56: 33, 95: 72};
  static const _medium = {17: 7, 49: 11, 56: 33, 64: 42, 87: 24};
  static const _hard = {
    17: 7,
    49: 11,
    56: 33,
    62: 19,
    64: 42,
    87: 24,
    95: 72,
    99: 54,
  };

  /// From each snake's head to its tail.
  static Map<int, int> snakes(SnakesLevel level) => switch (level) {
    SnakesLevel.easy => _easy,
    SnakesLevel.medium => _medium,
    SnakesLevel.hard => _hard,
  };

  /// Where a pawn that lands on [square] ends up.
  static int after(int square, SnakesLevel level) =>
      ladders[square] ?? snakes(level)[square] ?? square;
}
