import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/kat/kat_board.dart';

/// Light always goes first. The stored form of each is its [code].
enum KatSide {
  light,
  dark;

  int get code => index + 1;
  KatSide get other => this == light ? dark : light;

  static KatSide? of(Object? code) => switch (code) {
    1 => light,
    2 => dark,
    _ => null,
  };
}

/// One move: a piece placed, or moved along a line, and what it takes.
final class KatMove {
  const KatMove(this.to, {this.from, this.takes = const []});

  factory KatMove.fromMap(Map<String, Object?> map) {
    final from = (map['f'] as num?)?.toInt() ?? -1;
    return KatMove(
      (map['t']! as num).toInt(),
      from: from < 0 ? null : from,
      takes: [
        for (final point in map['x'] as List? ?? const <Object?>[])
          (point! as num).toInt(),
      ],
    );
  }

  final int to;

  /// Null for a piece that comes onto the board.
  final int? from;

  /// The points of the pieces it takes, in order.
  final List<int> takes;

  Map<String, Object?> toMap() => {'f': from ?? -1, 't': to, 'x': takes};
}

/// Where every piece is and whose move it is.
final class KatPosition {
  const KatPosition({
    required this.pieces,
    required this.hands,
    this.side = KatSide.light,
    this.quiet = 0,
    this.made = 0,
  });

  factory KatPosition.start(KatRules rules) {
    final each = KatBoard.of(rules.pieces).pieces;
    return KatPosition(pieces: const (0, 0), hands: (each, each));
  }

  factory KatPosition.fromMap(Map<String, Object?> map) {
    final points = map['b']! as String;
    int bits(String code) {
      var bits = 0;
      for (var at = 0; at < points.length; at++) {
        if (points[at] == code) bits |= 1 << at;
      }
      return bits;
    }

    final hands = map['h']! as List;
    int number(Object? value) => (value as num?)?.toInt() ?? 0;
    return KatPosition(
      pieces: (bits('1'), bits('2')),
      hands: (number(hands[0]), number(hands[1])),
      side: KatSide.of(number(map['t'])) ?? KatSide.light,
      quiet: number(map['q']),
      made: number(map['n']),
    );
  }

  /// The points with a light and with a dark piece.
  final (int, int) pieces;

  /// The pieces still to be placed, light and dark.
  final (int, int) hands;
  final KatSide side;

  /// Moves in a row since all pieces were placed, without one being taken.
  final int quiet;

  /// Moves made.
  final int made;

  int of(KatSide side) => side == KatSide.light ? pieces.$1 : pieces.$2;
  int handOf(KatSide side) => side == KatSide.light ? hands.$1 : hands.$2;

  /// Pieces a side has left, on the board and to be placed.
  int leftOf(KatSide side) => countBits(of(side)) + handOf(side);

  bool get isPlaced => hands == (0, 0);
  int get taken => pieces.$1 | pieces.$2;

  KatSide? at(int point) => pieces.$1 >> point & 1 == 1
      ? KatSide.light
      : pieces.$2 >> point & 1 == 1
      ? KatSide.dark
      : null;

  /// The points, one character each: 0 empty, 1 light, 2 dark.
  String board(int size) =>
      [for (var point = 0; point < size; point++) at(point)?.code ?? 0].join();

  Map<String, Object?> toMap(int size) => {
    'b': board(size),
    'h': [hands.$1, hands.$2],
    't': side.code,
    'q': quiet,
    'n': made,
  };

  KatPosition movedTo({
    required int mine,
    required int theirs,
    required int hand,
    required int quiet,
  }) {
    final isLight = side == KatSide.light;
    return KatPosition(
      pieces: isLight ? (mine, theirs) : (theirs, mine),
      hands: isLight ? (hand, hands.$2) : (hands.$1, hand),
      side: side.other,
      quiet: quiet,
      made: made + 1,
    );
  }
}
