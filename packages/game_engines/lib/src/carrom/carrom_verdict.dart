import 'package:gn_game_engines/src/carrom/carrom_game.dart';

/// What happened on the board, as far as the rules care.
typedef CarromFacts = ({
  /// The pieces that went in, in order.
  List<int> pocketed,
  bool isStrikerIn,

  /// The striker touched a piece.
  bool hasTouched,
});

enum CarromFoul {
  /// The striker went into a pocket.
  striker,

  /// A direct hit on a piece at the player's own baseline. No foul any more:
  /// only games from before the official laws have it.
  back,
}

/// A last piece that loses the player the board. In games from before the
/// official laws it came back instead.
enum CarromIllegal {
  /// The player's own, with the queen still on the board.
  last,

  /// The other side's.
  opp,
}

/// What became of the queen.
enum CarromQueen {
  /// Pocketed, and covered on the same stroke or the one before.
  cover,

  /// Pocketed: the next stroke has to cover her.
  pend,

  /// Pocketed before any piece of their own, or while they owed one.
  early,

  /// Not covered, so back in the middle.
  back,
}

/// What the rules say about a stroke. [toMap] is what the server tells about
/// it.
final class CarromVerdict {
  const CarromVerdict({
    required this.next,
    this.returned = const [],
    this.foul,
    this.illegal,
    this.queen,
    this.penalty,
    this.hasDue = false,
    this.paid = const [],
    this.shootsAgain = false,
    this.isNoBreak = false,
    this.winner,
    this.points = 0,
    this.queenPoints = 0,
    this.isOver = false,
    this.isNewBoard = false,
  });

  factory CarromVerdict.fromMap(Map<String, Object?> map) {
    int? orNull(Object? value) => switch (value) {
      final num number when number >= 0 => number.toInt(),
      _ => null,
    };
    List<int> ids(Object? list) => [
      for (final id in list as List? ?? const <Object?>[]) (id! as num).toInt(),
    ];
    return CarromVerdict(
      next: orNull(map['next']),
      returned: ids(map['ret']),
      foul: CarromFoul.values.asNameMap()[map['foul']],
      illegal: CarromIllegal.values.asNameMap()[map['ill']],
      queen: CarromQueen.values.asNameMap()[map['q']],
      penalty: orNull(map['pen']),
      hasDue: map['due'] == 1,
      paid: ids(map['paid']),
      shootsAgain: map['again'] == true,
      isNoBreak: map['nobreak'] == true,
      winner: orNull(map['win']),
      points: orNull(map['pts']) ?? 0,
      queenPoints: orNull(map['qpts']) ?? 0,
      isOver: map['over'] == true,
      isNewBoard: map['newb'] == true,
    );
  }

  /// Who shoots next. Null once the game is over.
  final int? next;

  /// The pieces that come back, for whatever reason.
  final List<int> returned;
  final CarromFoul? foul;
  final CarromIllegal? illegal;
  final CarromQueen? queen;

  /// The player's own piece that comes back as a penalty.
  final int? penalty;

  /// There was none to give back: the next one they pocket comes back.
  final bool hasDue;

  /// Pieces that came back for an earlier penalty.
  final List<int> paid;
  final bool shootsAgain;

  /// A break that touched nothing.
  final bool isNoBreak;

  /// The side that won the board, its points and the queen's part in them. A
  /// last piece too soon wins it for the other side.
  final int? winner;
  final int points;
  final int queenPoints;
  final bool isOver;

  /// A new board has been racked.
  final bool isNewBoard;

  Map<String, Object?> toMap() => {
    'ret': returned,
    'foul': foul?.name ?? '',
    'ill': illegal?.name ?? '',
    'q': queen?.name ?? '',
    'pen': penalty ?? CarromGame.none,
    'due': hasDue ? 1 : 0,
    'paid': paid,
    'again': shootsAgain,
    'nobreak': isNoBreak,
    'win': winner ?? CarromGame.none,
    'pts': points,
    'qpts': queenPoints,
    'over': isOver,
    'newb': isNewBoard,
    'next': next ?? CarromGame.none,
  };
}
