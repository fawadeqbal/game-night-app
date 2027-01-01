import 'package:gn_game_engines/src/cards/playing_card.dart';

/// A trick: everyone plays one card, and the best of them takes it. The cards
/// are in the order they were played.
extension type const Trick(List<PlayingCard> cards) {
  static const players = 4;

  bool get isFull => cards.length == players;
  CardSuit? get suit => cards.firstOrNull?.suit;

  /// Which card is the best so far. Null before the first.
  int? bestAt(CardSuit? trumps) {
    if (cards.isEmpty) return null;
    var best = 0;
    for (var at = 1; at < cards.length; at++) {
      if (_beats(cards[at], cards[best], trumps)) best = at;
    }
    return best;
  }

  static bool _beats(PlayingCard card, PlayingCard best, CardSuit? trumps) =>
      card.suit == best.suit ? card.rank > best.rank : card.suit == trumps;

  /// Whether [card] would be the best one.
  bool wins(PlayingCard card, CardSuit? trumps) => switch (bestAt(trumps)) {
    null => true,
    final at => _beats(card, cards[at], trumps),
  };

  /// What may be played from [hand]: a card of the suit that was led, and any
  /// card without one. Those who [mustWin] play a card that takes the trick
  /// whenever the rules for it leave them one.
  List<PlayingCard> allowed(
    List<PlayingCard> hand,
    CardSuit? trumps, {
    bool mustWin = false,
  }) {
    final suit = this.suit;
    if (suit == null) return hand;
    final same = [
      for (final card in hand)
        if (card.suit == suit) card,
    ];
    if (!mustWin) return same.isEmpty ? hand : same;
    final winning = [
      for (final card in same.isEmpty ? hand : same)
        if (wins(card, trumps)) card,
    ];
    return winning.isNotEmpty
        ? winning
        : same.isEmpty
        ? hand
        : same;
  }
}

/// The tricks of a hand that are over, as everyone saw them.
final class TrickHistory {
  TrickHistory(
    this.cards, {
    required int lead,
    required CardSuit? trumps,
    List<PlayingCard> now = const [],
  }) {
    var leader = lead;
    final all = [...cards, ...now];
    for (var at = 0; at < all.length; at += Trick.players) {
      final trick = Trick(
        all.sublist(at, at + Trick.players > all.length ? all.length : at + 4),
      );
      for (final (index, card) in trick.cards.indexed) {
        if (card.suit != trick.suit) {
          without.putIfAbsent(seatAt(leader, index), () => {}).add(trick.suit!);
        }
      }
      if (!trick.isFull) break;
      leader = seatAt(leader, trick.bestAt(trumps)!);
      winners.add(leader);
    }
  }

  static int seatAt(int lead, int index) => (lead + index) % Trick.players;

  /// In the order they were played.
  final List<PlayingCard> cards;

  /// The suits a seat showed it doesn't have.
  final without = <int, Set<CardSuit>>{};

  /// Who took each trick.
  final winners = <int>[];
}
