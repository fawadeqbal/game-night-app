import 'package:gn_game_engines/src/cards/playing_card.dart';

/// What happened in a game of Bluff, in the server's form. It never has a card
/// in it that not everyone saw.
sealed class BluffEvent {
  const BluffEvent({this.winner, this.isAuto = false});

  factory BluffEvent.fromMap(Map<String, Object?> map) {
    int number(String key) => (map[key]! as num).toInt();
    final winner = (map['win'] as num?)?.toInt();
    final isAuto = map['auto'] == true;
    return switch (map['t']) {
      'pass' => BluffPassed(
        isCleared: map['clear'] == true,
        winner: winner,
        isAuto: isAuto,
      ),
      'call' => BluffCalled(
        of: number('of'),
        shown: PlayingCard.listOf(map['show']),
        isLie: map['lie'] == true,
        to: number('to'),
        pile: number('pile'),
        winner: winner,
        isAuto: isAuto,
      ),
      _ => BluffPlayed(
        count: number('n'),
        rank: rankOf(map['r'])!,
        isAuto: isAuto,
      ),
    };
  }

  static int? rankOf(Object? code) => code is String
      ? PlayingCard.ranks.indexOf(code) + PlayingCard.lowest
      : null;

  static String codeOf(int rank) =>
      PlayingCard.ranks[rank - PlayingCard.lowest];

  /// Who won with this. The game is over then.
  final int? winner;

  /// The clock played, not the player.
  final bool isAuto;

  Map<String, Object?> toMap();

  Map<String, Object?> get _end => {
    'auto': isAuto,
    if (winner != null) ...{'win': winner, 'end': true},
  };
}

/// Cards went face down on the pile.
final class BluffPlayed extends BluffEvent {
  const BluffPlayed({required this.count, required this.rank, super.isAuto});

  final int count;

  /// What they are said to be.
  final int rank;

  @override
  Map<String, Object?> toMap() => {
    't': 'play',
    'n': count,
    'r': BluffEvent.codeOf(rank),
    ..._end,
  };
}

final class BluffPassed extends BluffEvent {
  const BluffPassed({this.isCleared = false, super.winner, super.isAuto});

  /// It was the last one who could have gone on, so the pile is put away and
  /// nobody looks at it.
  final bool isCleared;

  @override
  Map<String, Object?> toMap() => {'t': 'pass', 'clear': isCleared, ..._end};
}

/// Someone didn't believe the last player, and their cards were turned over.
final class BluffCalled extends BluffEvent {
  const BluffCalled({
    required this.of,
    required this.shown,
    required this.isLie,
    required this.to,
    required this.pile,
    super.winner,
    super.isAuto,
  });

  /// Whose cards they are.
  final int of;
  final List<PlayingCard> shown;
  final bool isLie;

  /// Who takes the pile, and how many cards that is.
  final int to;
  final int pile;

  @override
  Map<String, Object?> toMap() => {
    't': 'call',
    'of': of,
    'show': PlayingCard.codesOf(shown),
    'lie': isLie,
    'to': to,
    'pile': pile,
    ..._end,
  };
}
