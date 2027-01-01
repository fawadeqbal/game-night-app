import 'dart:math';

import 'package:gn_game_engines/src/cards/playing_card.dart';
import 'package:gn_game_engines/src/cards/trick_brain.dart';
import 'package:gn_game_engines/src/cards/tricks.dart';
import 'package:gn_game_engines/src/game_engine.dart';
import 'package:gn_game_engines/src/rung/rung_state.dart';

/// How the computer plays Rung, from what its seat can see.
final class RungBrain {
  const RungBrain(this._random, this._level);

  final Random _random;
  final BotLevel _level;

  /// The suit it has most of, with a little more for each picture.
  CardSuit trumps(List<PlayingCard> hand) {
    double strength(CardSuit suit) => hand
        .where((card) => card.suit == suit)
        .fold(
          _level == BotLevel.easy ? _random.nextDouble() * 4 : 0,
          (sum, card) => sum + 3 + max(0, card.rank - 10),
        );
    return CardSuit.values.reduce((a, b) => strength(a) >= strength(b) ? a : b);
  }

  PlayingCard card(RungState state) {
    final seat = state.turn!;
    final history = TrickHistory(
      state.seen,
      lead: state.caller,
      trumps: state.trumps,
      now: state.trick,
    );
    return TrickBrain(_random, _level).best(
      TrickView(
        seat: seat,
        hand: state.handOf(seat)!,
        trick: state.trick,
        lead: state.lead,
        trumps: state.trumps,
        counts: state.counts,
        history: history,
        hasTeams: true,
      ),
      (winners) => _worth(state, winners, RungState.teamOf(seat)),
    );
  }

  /// Winning the hand counts most, then by how much.
  static double _worth(RungState state, List<int> winners, int team) {
    final won = [...state.won];
    var RungState(:pile, :last) = state;
    for (final (at, winner) in winners.indexed) {
      pile++;
      final isLast = at == winners.length - 1;
      if (!state.rules.isDouble || last == winner || isLast) {
        won[RungState.teamOf(winner)] += pile;
        pile = 0;
        last = null;
      } else {
        last = winner;
      }
      if (!state.rules.isDouble && won.reduce(max) >= RungState.toWin) break;
    }
    final lead = won[team] - won[1 - team];
    return (lead > 0 ? 1 : 0) + lead * .02;
  }
}
