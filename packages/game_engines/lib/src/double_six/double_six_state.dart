import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// The faces of one throw.
typedef Dice = List<int>;

extension AllSixes on Dice {
  bool get isAllSixes => every((face) => face == 6);
}

/// One finished roll: a single throw, or a chain of double sixes and what came
/// after them.
final class DiceResult {
  const DiceResult({
    required this.throws,
    required this.value,
    this.isCancelled = false,
    this.superOver = 0,
  });

  factory DiceResult.fromMap(Map<String, Object?> map) => DiceResult(
    throws: chainFrom(map['rolls']),
    value: (map['value'] as num?)?.toInt() ?? 0,
    isCancelled: map['cancelled'] == true,
    superOver: (map['so'] as num?)?.toInt() ?? 0,
  );

  final List<Dice> throws;

  /// The points it brought. 0 when it was cancelled.
  final int value;

  /// Three double sixes in a row.
  final bool isCancelled;

  /// Which super over it was for. 0 for the game itself.
  final int superOver;

  Map<String, Object?> toMap() => {
    'rolls': throws,
    'value': value,
    'cancelled': isCancelled,
    if (superOver > 0) 'so': superOver,
  };
}

/// Reads throws as they are stored, `[[6, 6], [3, 4]]`.
List<Dice> chainFrom(Object? stored) => [
  for (final dice in stored as List? ?? const <Object?>[])
    [for (final face in dice as List) (face as num).toInt()],
];

final class DoubleSixSeat implements SeatState {
  const DoubleSixSeat({
    required this.seat,
    this.score = 0,
    this.results = const [],
  });

  @override
  final int seat;
  @override
  final int score;
  final List<DiceResult> results;

  /// Rolls used of the ones everyone has. A super over isn't one of them.
  int get used => results.where((result) => result.superOver == 0).length;

  DoubleSixSeat plus(DiceResult result) => DoubleSixSeat(
    seat: seat,
    score: score + result.value,
    results: [...results, result],
  );

  DoubleSixSeat _withoutLast() => DoubleSixSeat(
    seat: seat,
    score: score - results.last.value,
    results: results.sublist(0, results.length - 1),
  );
}

/// What the player whose turn it is has to do.
typedef Chase = ({
  /// The score to pass. Null for whoever sets the target.
  int? target,

  /// Points to go until the target is passed. 0 or less when it already is.
  int? need,

  /// Rolls left, this one too.
  int left,

  /// Nobody rolls after them, so passing the target wins.
  bool isLast,
});

final class DoubleSixState implements GameState {
  const DoubleSixState({
    required this.rules,
    required this.seats,
    required this.turn,
    this.chain = const [],
    this.superOver = 0,
    this.tied = const [],
  });

  final DoubleSixRules rules;
  @override
  final List<DoubleSixSeat> seats;
  @override
  final int? turn;

  /// The double sixes of the roll that is going on.
  final List<Dice> chain;

  /// 0 until the top is level at the end, then 1 and up.
  final int superOver;

  /// The seats in the super over.
  final List<int> tied;

  @override
  Map<int, int>? get places => turn == null ? placesByScore(seats) : null;

  int get topScore => seats.fold(0, (top, s) => s.score > top ? s.score : top);

  DoubleSixSeat? at(int? seat) =>
      seats.where((one) => one.seat == seat).firstOrNull;

  /// The game before the last roll of the player in [seat], who bought it off
  /// and rolls again.
  DoubleSixState withoutLastOf(int seat) => DoubleSixState(
    rules: rules,
    seats: [
      for (final one in seats) one.seat == seat ? one._withoutLast() : one,
    ],
    turn: turn,
    superOver: superOver,
    tied: tied,
  );

  /// Null once the game is over.
  Chase? get chase {
    final player = at(turn);
    if (player == null) return null;
    final before = [
      for (final one in seats)
        if (one.seat < player.seat &&
            (superOver == 0 || tied.contains(one.seat)))
          one.score,
    ];
    final target = before.isEmpty
        ? null
        : before.reduce((a, b) => a > b ? a : b);
    return (
      target: target,
      need: target == null ? null : target - player.score + 1,
      left: superOver > 0
          ? 1
          : (rules.results - player.used).clamp(0, rules.results),
      isLast: !seats.any((one) => one.seat > player.seat),
    );
  }
}
