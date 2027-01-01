import 'dart:math';

import 'package:gn_game_engines/src/call_break/call_break_state.dart';
import 'package:gn_game_engines/src/cards/playing_card.dart';
import 'package:gn_game_engines/src/cards/trick_brain.dart';
import 'package:gn_game_engines/src/cards/tricks.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// How the computer plays Call Break, from what its seat can see.
final class CallBreakBrain {
  const CallBreakBrain(this._random, this._level);

  final Random _random;
  final BotLevel _level;

  int bid(CallBreakState state) {
    final hand = state.handOf(state.turn)!;
    final count = switch (_level) {
      BotLevel.hard => TrickBrain(_random, _level).expected(_view(state)) - .2,
      BotLevel.medium => tricksIn(hand),
      BotLevel.easy => tricksIn(hand) + _random.nextDouble() * 2 - 1,
    };
    return count.round().clamp(CallBreakState.leastBid, CallBreakState.mostBid);
  }

  /// The tricks a hand is good for, counted as players do: aces and guarded
  /// kings, high spades, and every spade past the third.
  static double tricksIn(List<PlayingCard> hand) {
    var tricks = 0.0;
    for (final suit in CardSuit.values) {
      final ranks = [
        for (final card in hand)
          if (card.suit == suit) card.rank,
      ];
      final has = ranks.contains;
      if (suit == CallBreakState.trumps) {
        if (has(14)) tricks += 1;
        if (has(13)) tricks += ranks.length > 1 ? .9 : .5;
        if (has(12)) tricks += ranks.length > 2 ? .7 : .2;
        tricks += max(0, ranks.length - 3) * .8;
      } else {
        // Of a long suit the others soon have none left, and trump it.
        final isLong = ranks.length > 5;
        if (has(14)) tricks += isLong ? .6 : .9;
        if (has(13)) tricks += ranks.length > 1 && !isLong ? .6 : .25;
      }
    }
    return tricks;
  }

  PlayingCard card(CallBreakState state) => TrickBrain(
    _random,
    _level,
  ).best(_view(state), (winners) => _worth(state, winners));

  static TrickView _view(CallBreakState state) => TrickView(
    seat: state.turn!,
    hand: state.handOf(state.turn)!,
    trick: state.trick,
    lead: state.lead,
    trumps: CallBreakState.trumps,
    counts: state.counts,
    history: TrickHistory(
      state.seen,
      lead: state.first,
      trumps: CallBreakState.trumps,
      now: state.trick,
    ),
    mustWin: true,
  );

  /// The points of this hand.
  static double _worth(CallBreakState state, List<int> winners) {
    final seat = state.turn!;
    final won =
        state.won[seat] + winners.where((winner) => winner == seat).length;
    return CallBreakHand.worthOf(state.bids[seat]!, won) / 10;
  }
}
