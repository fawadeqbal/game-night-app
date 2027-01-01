import 'dart:math';

import 'package:gn_game_engines/src/cards/playing_card.dart';
import 'package:gn_game_engines/src/cards/tricks.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// What one player at a game of tricks sees: their own cards, and what was
/// played. The computer thinks with this, so it never looks at other hands.
final class TrickView {
  const TrickView({
    required this.seat,
    required this.hand,
    required this.trick,
    required this.lead,
    required this.trumps,
    required this.counts,
    required this.history,
    this.hasTeams = false,
    this.mustWin = false,
  });

  final int seat;
  final List<PlayingCard> hand;
  final List<PlayingCard> trick;

  /// Who led [trick].
  final int lead;
  final CardSuit? trumps;

  /// How many cards everyone holds.
  final List<int> counts;
  final TrickHistory history;

  /// Partners sit across from each other.
  final bool hasTeams;

  /// A card that can take the trick has to.
  final bool mustWin;

  List<PlayingCard> get allowed =>
      Trick(trick).allowed(hand, trumps, mustWin: mustWin);
}

/// What the players do with the rest of a hand, [winners] being who takes each
/// trick from the one on the table to the last. Higher is better.
typedef TrickWorth = double Function(List<int> winners);

/// How the computer plays a card in a game of tricks. Easy often plays just
/// any card. Medium goes by what a sensible player does. Hard imagines how the
/// cards it can't see may lie, plays each of those hands to the end, and takes
/// the card that does best.
final class TrickBrain {
  const TrickBrain(this._random, this._level);

  final Random _random;
  final BotLevel _level;

  static const _careless = .5;
  static const _dreams = 48;

  PlayingCard best(TrickView view, TrickWorth worth) {
    final allowed = view.allowed;
    if (allowed.length == 1) return allowed.single;
    return switch (_level) {
      BotLevel.easy when _random.nextDouble() < _careless =>
        allowed[_random.nextInt(allowed.length)],
      BotLevel.easy || BotLevel.medium => _sensible(
        view.hand,
        view.trick,
        lead: view.lead,
        view: view,
      ),
      BotLevel.hard => _dreamt(view, allowed, worth),
    };
  }

  /// How many tricks [view]'s player takes on average, when everyone plays
  /// sensibly.
  double expected(TrickView view) {
    var taken = 0;
    for (var dream = 0; dream < _dreams; dream++) {
      taken += _playOut(
        _deal(view),
        view.trick,
        view,
      ).where((winner) => winner == view.seat).length;
    }
    return taken / _dreams;
  }

  PlayingCard _dreamt(
    TrickView view,
    List<PlayingCard> allowed,
    TrickWorth worth,
  ) {
    final sums = {for (final card in allowed) card: 0.0};
    for (var dream = 0; dream < _dreams; dream++) {
      final hands = _deal(view);
      for (final card in allowed) {
        final after = [
          for (final (seat, hand) in hands.indexed)
            seat == view.seat ? ([...hand]..remove(card)) : [...hand],
        ];
        sums[card] =
            sums[card]! + worth(_playOut(after, [...view.trick, card], view));
      }
    }
    final most = sums.values.reduce(max);
    // Of cards that do as well the cheapest, so nothing good is thrown away.
    return allowed
        .where((card) => most - sums[card]! < 1e-9)
        .reduce(
          (a, b) => _price(a, view.trumps) <= _price(b, view.trumps) ? a : b,
        );
  }

  /// A way the hidden cards may lie: everyone has as many as they hold, and
  /// none of a suit they showed they don't have.
  List<List<PlayingCard>> _deal(TrickView view) {
    final known = {...view.hand, ...view.trick, ...view.history.cards};
    final hidden = [
      for (final card in PlayingCard.pack)
        if (!known.contains(card)) card,
    ];
    for (var go = 0; go < 12; go++) {
      final hands = _tryDeal(view, hidden..shuffle(_random));
      if (hands != null) return hands;
    }
    return _tryDeal(view, hidden, isStrict: false)!;
  }

  List<List<PlayingCard>>? _tryDeal(
    TrickView view,
    List<PlayingCard> hidden, {
    bool isStrict = true,
  }) {
    final hands = [for (var i = 0; i < Trick.players; i++) <PlayingCard>[]];
    hands[view.seat].addAll(view.hand);
    final order = [...hidden];
    if (isStrict) {
      int choices(PlayingCard card) => [
        for (var seat = 0; seat < Trick.players; seat++)
          if (seat != view.seat &&
              !(view.history.without[seat]?.contains(card.suit) ?? false))
            seat,
      ].length;
      order.sort((a, b) => choices(a) - choices(b));
    }
    for (final card in order) {
      final free = [
        for (var seat = 0; seat < Trick.players; seat++)
          if (seat != view.seat &&
              hands[seat].length < view.counts[seat] &&
              !(isStrict &&
                  (view.history.without[seat]?.contains(card.suit) ?? false)))
            seat,
      ];
      if (free.isEmpty) {
        // The cards that aren't dealt at all, before the trumps are known.
        if (!isStrict) continue;
        return null;
      }
      // More room, more likely: as a real deal falls.
      final room = free.fold(
        0,
        (sum, seat) => sum + view.counts[seat] - hands[seat].length,
      );
      var at = _random.nextInt(room);
      for (final seat in free) {
        at -= view.counts[seat] - hands[seat].length;
        if (at < 0) {
          hands[seat].add(card);
          break;
        }
      }
    }
    return hands;
  }

  /// Everyone plays sensibly from here to the last card. Empties [hands].
  List<int> _playOut(
    List<List<PlayingCard>> hands,
    List<PlayingCard> trick,
    TrickView view,
  ) {
    final winners = <int>[];
    var lead = view.lead;
    var now = trick;
    while (true) {
      while (now.length < Trick.players) {
        final seat = TrickHistory.seatAt(lead, now.length);
        final hand = hands[seat];
        if (hand.isEmpty) return winners;
        final card = _sensible(hand, now, lead: lead, view: view);
        hand.remove(card);
        now = [...now, card];
      }
      lead = TrickHistory.seatAt(lead, Trick(now).bestAt(view.trumps)!);
      winners.add(lead);
      now = const [];
    }
  }

  static int _price(PlayingCard card, CardSuit? trumps) =>
      card.rank + (card.suit == trumps ? PlayingCard.ace : 0);

  static PlayingCard _cheapest(Iterable<PlayingCard> cards, CardSuit? trumps) =>
      cards.reduce((a, b) => _price(a, trumps) <= _price(b, trumps) ? a : b);

  /// Leads what is likely to win or costs nothing. Later in a trick it lets a
  /// partner have it, takes it as cheaply as it can, and otherwise throws away
  /// its worst card.
  PlayingCard _sensible(
    List<PlayingCard> hand,
    List<PlayingCard> trick, {
    required int lead,
    required TrickView view,
  }) {
    final trumps = view.trumps;
    final allowed = Trick(trick).allowed(hand, trumps, mustWin: view.mustWin);
    if (allowed.length == 1) return allowed.single;
    if (trick.isEmpty) {
      final plain = [
        for (final card in allowed)
          if (card.suit != trumps) card,
      ];
      if (plain.isEmpty) {
        return allowed.reduce((a, b) => a.rank >= b.rank ? a : b);
      }
      final aces = plain.where((card) => card.rank == PlayingCard.ace);
      return aces.isNotEmpty ? aces.first : _cheapest(plain, trumps);
    }
    final now = Trick(trick);
    final isLast = trick.length == Trick.players - 1;
    final best = now.bestAt(trumps)!;
    final isPartners = view.hasTeams && best == trick.length - 2;
    final isSafe =
        isLast || trick[best].rank >= 12 || trick[best].suit == trumps;
    if (isPartners && isSafe) return _cheapest(allowed, trumps);
    final winning = [
      for (final card in allowed)
        if (now.wins(card, trumps)) card,
    ];
    if (winning.isEmpty) return _cheapest(allowed, trumps);
    if (isLast || winning.first.suit != now.suit) {
      return _cheapest(winning, trumps);
    }
    // Others still play after this one: only a high card is likely to hold.
    final high = winning.reduce((a, b) => a.rank >= b.rank ? a : b);
    return high.rank >= 12 ? high : _cheapest(allowed, trumps);
  }
}
