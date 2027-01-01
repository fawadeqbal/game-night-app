import 'package:gn_game_engines/src/cards/playing_card.dart';
import 'package:gn_game_engines/src/rung/rung_state.dart';

/// What happened in a game of Rung, in the server's form.
sealed class RungEvent {
  const RungEvent({this.isAuto = false});

  factory RungEvent.fromMap(Map<String, Object?> map) => map['t'] == 'rung'
      ? RungCalled(CardSuit.of(map['r'])!, isAuto: map['auto'] == true)
      : RungPlayed(
          PlayingCard.of(map['c']! as String),
          winner: (map['win'] as num?)?.toInt(),
          took: (map['took'] as num?)?.toInt() ?? 0,
          hand: switch (map['hand']) {
            final Map<Object?, Object?> hand => RungHand.fromMap(hand.cast()),
            _ => null,
          },
          isOver: map['end'] == true,
          isAuto: map['auto'] == true,
        );

  /// The clock played, not the player.
  final bool isAuto;

  Map<String, Object?> toMap();
}

/// The trumps were chosen, and everyone gets the rest of their cards.
final class RungCalled extends RungEvent {
  const RungCalled(this.trumps, {super.isAuto});

  final CardSuit trumps;

  @override
  Map<String, Object?> toMap() => {
    't': 'rung',
    'r': trumps.code,
    'auto': isAuto,
  };
}

/// A card was played.
final class RungPlayed extends RungEvent {
  const RungPlayed(
    this.card, {
    this.winner,
    this.took = 0,
    this.hand,
    this.isOver = false,
    super.isAuto,
  });

  final PlayingCard card;

  /// Who took the trick, when this was its last card.
  final int? winner;

  /// How many tricks that gave their team. In double sir it can be none, or
  /// the whole pile.
  final int took;

  /// How the hand ended, when it did.
  final RungHand? hand;

  /// The game is over too.
  final bool isOver;

  @override
  Map<String, Object?> toMap() => {
    't': 'play',
    'c': card.code,
    'auto': isAuto,
    if (winner != null) ...{'win': winner, 'took': took},
    if (hand case final hand?) 'hand': hand.toMap(),
    if (isOver) 'end': true,
  };
}
