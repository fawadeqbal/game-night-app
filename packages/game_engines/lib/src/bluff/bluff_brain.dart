import 'dart:math';

import 'package:gn_game_engines/src/bluff/bluff_state.dart';
import 'package:gn_game_engines/src/cards/playing_card.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// What the computer decides to do: call, pass, or play these cards.
typedef BluffPlan = ({bool isCall, List<PlayingCard> cards, int? rank});

/// How the computer plays Bluff, from its own cards and what everyone said.
final class BluffBrain {
  const BluffBrain(this._random, this._level);

  final Random _random;
  final BotLevel _level;

  static const BluffPlan _call = (isCall: true, cards: [], rank: null);
  static const BluffPlan _pass = (isCall: false, cards: [], rank: null);

  BluffPlan decide(BluffState state) {
    final hand = state.handOf(state.turn)!;
    if (state.by == null) return _lead(hand);
    if (_random.nextDouble() < _doubt(state, hand)) return _call;
    if (state.isLastChance) return _pass;
    final rank = state.rank!;
    final real = _of(hand, rank);
    if (real.isNotEmpty) {
      return (isCall: false, cards: _padded(hand, real), rank: rank);
    }
    return _random.nextDouble() < _dares(state)
        ? (isCall: false, cards: _worst(hand, rank, 1), rank: rank)
        : _pass;
  }

  static List<PlayingCard> _of(List<PlayingCard> hand, int rank) => [
    for (final card in hand)
      if (card.rank == rank) card,
  ];

  /// How sure it is that the last play was a lie, 0 to 1.
  double _doubt(BluffState state, List<PlayingCard> hand) {
    final mine = _of(hand, state.rank!).length;
    // More than there are: the last cards or some before them are false.
    final over = state.pile + mine - BluffState.mostAtOnce;
    if (mine + state.last > BluffState.mostAtOnce) return 1;
    if (state.isLastChance) {
      // If nobody calls they win anyway.
      return _level == BotLevel.easy ? .5 : 1;
    }
    final base = switch (_level) {
      BotLevel.easy => .1,
      BotLevel.medium => over > 0 ? .35 + .1 * over : .04 + .05 * mine,
      BotLevel.hard => over > 0 ? .5 + .12 * over : .02 + .07 * mine,
    };
    // A big pile is a lot to take for a guess.
    final fear = state.pile > 8 && over <= 0 ? .5 : 1;
    return min(1, (base + .05 * (state.last - 1)) * fear);
  }

  /// How often it puts a false card down instead of passing.
  double _dares(BluffState state) {
    final isBelievable = state.pile < BluffState.mostAtOnce;
    return switch (_level) {
      BotLevel.easy => .3,
      BotLevel.medium => isBelievable ? .45 : .1,
      BotLevel.hard => isBelievable ? .6 : .06,
    };
  }

  /// Starts with what it has most of.
  BluffPlan _lead(List<PlayingCard> hand) {
    final ranks = {for (final card in hand) card.rank}.toList()
      ..shuffle(_random)
      ..sort((a, b) => _of(hand, b).length - _of(hand, a).length);
    final rank = ranks.first;
    return (isCall: false, cards: _padded(hand, _of(hand, rank)), rank: rank);
  }

  /// Now and then a false card goes along with the [real] ones.
  List<PlayingCard> _padded(List<PlayingCard> hand, List<PlayingCard> real) {
    final often = switch (_level) {
      BotLevel.easy => .1,
      BotLevel.medium => .18,
      BotLevel.hard => .25,
    };
    if (real.length > 2 || _random.nextDouble() >= often) return real;
    return [...real, ..._worst(hand, real.first.rank, 1)];
  }

  /// Cards to get rid of: of the ranks it has least of.
  List<PlayingCard> _worst(List<PlayingCard> hand, int rank, int count) {
    final others = [
      for (final card in hand)
        if (card.rank != rank) card,
    ]..shuffle(_random);
    others.sort((a, b) => _of(hand, a.rank).length - _of(hand, b.rank).length);
    return others.take(count).toList();
  }
}
