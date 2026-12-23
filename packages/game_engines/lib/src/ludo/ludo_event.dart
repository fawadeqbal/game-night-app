/// What a player does in Ludo: first roll, then choose who goes.
sealed class LudoMove {
  const LudoMove();
}

final class LudoRoll extends LudoMove {
  const LudoRoll(this.face);

  final int face;
}

final class LudoPick extends LudoMove {
  const LudoPick(this.piece);

  final int piece;
}

/// A piece that somebody landed on, and the step it was sent back from.
typedef LudoCapture = ({int seat, int piece, int step});

/// A move as the screens show it. [toMap] and [LudoEvent.fromMap] are the
/// server's form.
sealed class LudoEvent {
  const LudoEvent({required this.face, required this.rollsAgain});

  factory LudoEvent.fromMap(Map<String, Object?> map) {
    int number(String key) => (map[key] as num?)?.toInt() ?? 0;
    final face = switch (map['dice']) {
      [final num face, ...] => face.toInt(),
      _ => 0,
    };
    final rollsAgain = map['again'] == true;
    if (map['mv'] is! num) {
      return LudoRolled(
        face: face,
        rollsAgain: rollsAgain,
        isVoid: map['void'] == true,
        choices: [
          for (final piece in map['can'] as List? ?? const <Object?>[])
            (piece! as num).toInt(),
        ],
      );
    }
    return LudoMoved(
      face: face,
      rollsAgain: rollsAgain,
      seat: number('of'),
      piece: number('mv'),
      from: number('from'),
      to: number('to'),
      isEnd: map['won'] == true,
      captures: [
        for (final one in map['cut'] as List? ?? const <Object?>[])
          if (one case [final num seat, final num piece, final num step])
            (seat: seat.toInt(), piece: piece.toInt(), step: step.toInt()),
      ],
    );
  }

  final int face;

  /// The same player rolls next.
  final bool rollsAgain;

  Map<String, Object?> toMap();
}

/// The die has landed.
final class LudoRolled extends LudoEvent {
  const LudoRolled({
    required super.face,
    super.rollsAgain = false,
    this.choices = const [],
    this.isVoid = false,
  });

  /// The pieces that can go. With none the turn is over, or a six rolls again.
  final List<int> choices;

  /// The third six in a row, which doesn't count.
  final bool isVoid;

  @override
  Map<String, Object?> toMap() => {
    'dice': [face],
    'can': choices,
    'void': isVoid,
    'again': rollsAgain,
  };
}

/// A piece has gone.
final class LudoMoved extends LudoEvent {
  const LudoMoved({
    required super.face,
    required super.rollsAgain,
    required this.seat,
    required this.piece,
    required this.from,
    required this.to,
    this.captures = const [],
    this.isEnd = false,
  });

  /// Whose piece it is: the player's own, or their partner's.
  final int seat;
  final int piece;
  final int from;
  final int to;
  final List<LudoCapture> captures;

  /// It won the game.
  final bool isEnd;

  @override
  Map<String, Object?> toMap() => {
    'dice': [face],
    'of': seat,
    'mv': piece,
    'from': from,
    'to': to,
    'cut': [
      for (final (:seat, :piece, :step) in captures) [seat, piece, step],
    ],
    'again': rollsAgain,
    'won': isEnd,
  };
}
