/// What moved a pawn on from where it landed.
enum SnakesVia { ladder, snake }

/// Where one roll took a pawn.
final class SnakesMove {
  const SnakesMove({
    required this.face,
    required this.from,
    required this.land,
    required this.to,
    this.isOver = false,
    this.isAuto = false,
  });

  /// As a player keeps it, with the face in `d`.
  factory SnakesMove.fromMap(Map<String, Object?> map) {
    int number(String key) => (map[key] as num?)?.toInt() ?? 0;
    return SnakesMove(
      face: number('d'),
      from: number('from'),
      land: number('land'),
      to: number('to'),
      isOver: map['over'] == true,
      isAuto: map['auto'] == true,
    );
  }

  final int face;
  final int from;

  /// The square it walked to.
  final int land;

  /// The square it ended on, after a ladder or a snake.
  final int to;

  /// Too much to finish on an exact roll, so it stayed where it was.
  final bool isOver;

  /// The clock rolled, not the player.
  final bool isAuto;

  SnakesVia? get via => to > land
      ? SnakesVia.ladder
      : to < land
      ? SnakesVia.snake
      : null;

  /// All but the face, which players and events keep under another name.
  Map<String, Object?> get _path => {
    'from': from,
    'land': land,
    'to': to,
    'via': via?.name,
    'over': isOver,
    'auto': isAuto,
  };

  Map<String, Object?> toMap() => {'d': face, ..._path};
}

/// A roll as the screens show it. [toMap] and [SnakesRoll.fromMap] are the
/// server's form.
final class SnakesRoll {
  const SnakesRoll({
    required this.move,
    this.rollsAgain = false,
    this.sixes = 0,
    this.place,
    this.isEnd = false,
  });

  factory SnakesRoll.fromMap(Map<String, Object?> map) {
    final hasWon = map['won'] == true;
    return SnakesRoll(
      move: SnakesMove.fromMap({
        ...map,
        'd': switch (map['dice']) {
          [final num face, ...] => face,
          _ => 0,
        },
      }),
      rollsAgain: map['again'] == true,
      sixes: (map['sixes'] as num?)?.toInt() ?? 0,
      // Games from before places ended with the first to finish.
      place: hasWon ? (map['place'] as num?)?.toInt() ?? 1 : null,
      isEnd: hasWon && map['end'] != false,
    );
  }

  final SnakesMove move;
  final bool rollsAgain;

  /// Sixes in a row, with this one.
  final int sixes;

  /// The place it brought. Null when the pawn isn't home yet.
  final int? place;

  /// The game was over with it.
  final bool isEnd;

  Map<String, Object?> toMap() => {
    'dice': [move.face],
    ...move._path,
    'again': rollsAgain,
    'won': place != null,
    'sixes': sixes,
    if (place != null) ...{'place': place, 'end': isEnd},
  };
}
