import 'package:gn_game_engines/src/call_break/call_break_state.dart';
import 'package:gn_game_engines/src/cards/playing_card.dart';

/// What happened in a game of Call Break, in the server's form.
sealed class CallBreakEvent {
  const CallBreakEvent({this.isAuto = false});

  factory CallBreakEvent.fromMap(Map<String, Object?> map) => map['t'] == 'bid'
      ? CallBreakSaid((map['n']! as num).toInt(), isAuto: map['auto'] == true)
      : CallBreakPlayed(
          PlayingCard.of(map['c']! as String),
          winner: (map['win'] as num?)?.toInt(),
          hands: map['hand'] == null ? null : callBreakHandsOf(map['hand']),
          isOver: map['end'] == true,
          isAuto: map['auto'] == true,
        );

  /// The clock played, not the player.
  final bool isAuto;

  Map<String, Object?> toMap();
}

/// Someone said how many tricks they will take.
final class CallBreakSaid extends CallBreakEvent {
  const CallBreakSaid(this.tricks, {super.isAuto});

  final int tricks;

  @override
  Map<String, Object?> toMap() => {'t': 'bid', 'n': tricks, 'auto': isAuto};
}

/// A card was played.
final class CallBreakPlayed extends CallBreakEvent {
  const CallBreakPlayed(
    this.card, {
    this.winner,
    this.hands,
    this.isOver = false,
    super.isAuto,
  });

  final PlayingCard card;

  /// Who took the trick, when this was its last card.
  final int? winner;

  /// How the hand ended for everyone, by seat, when it did.
  final List<CallBreakHand>? hands;
  final bool isOver;

  @override
  Map<String, Object?> toMap() => {
    't': 'play',
    'c': card.code,
    'auto': isAuto,
    if (winner != null) 'win': winner,
    if (hands case final hands?)
      'hand': [for (final hand in hands) hand.toMap()],
    if (isOver) 'end': true,
  };
}
