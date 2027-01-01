import 'dart:math';

import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

import 'card_room.dart';

void main() {
  test('a pack has 52 cards, each of them once', () {
    expect(PlayingCard.pack.toSet(), hasLength(52));
    for (final card in PlayingCard.pack) {
      expect(PlayingCard.of(card.code), card);
    }
  });

  test('a hand lies by suit, and by rank where the suits say nothing', () {
    final hand = cardsOf('2D AH TS KC 3S AS 2S');
    expect(
      PlayingCard.codesOf(PlayingCard.sorted(hand)).join(' '),
      'AS TS 3S 2S AH KC 2D',
    );
    expect(
      PlayingCard.codesOf(PlayingCard.sortedByRank(hand)).join(' '),
      'AS AH KC TS 3S 2S 2D',
    );
  });

  test('a deal gives every card to someone, once', () {
    for (var players = 3; players <= 6; players++) {
      final counts = BluffState.dealOf(players, 1);
      expect(counts.reduce((a, b) => a + b), 52);
      final held = HeldCards.seeded(Random(players)).dealt(counts);
      expect([for (final hand in held.hands.values) hand.length], counts);
      expect({for (final hand in held.hands.values) ...hand}, hasLength(52));
      expect(held.rest, isEmpty);
    }
  });

  test('five cards first, and the other eight later', () {
    final first = HeldCards.seeded(Random(1)).dealt([5, 5, 5, 5]);
    expect(first.rest, hasLength(32));
    final all = first.dealtRest(8);
    for (final MapEntry(key: seat, value: hand) in all.hands.entries) {
      expect(hand, hasLength(13));
      expect(hand.take(5), first.hands[seat]);
    }
    expect({for (final hand in all.hands.values) ...hand}, hasLength(52));
  });

  test('a phone that is no referee deals nothing', () {
    final held = HeldCards(hands: {0: cardsOf('AS')});
    expect(held.dealt([13, 13, 13, 13]).hands, isEmpty);
    expect(held.dealtRest(8).hands, {0: cardsOf('AS')});
  });

  group('a trick', () {
    test('goes to the highest of the suit that was led', () {
      expect(Trick(cardsOf('TH AS QH 2H')).bestAt(null), 2);
      expect(Trick(cardsOf('TH AS QH 2H')).bestAt(CardSuit.clubs), 2);
    });

    test('or to the highest of the trumps', () {
      expect(Trick(cardsOf('AH 2S QH 3S')).bestAt(CardSuit.spades), 3);
    });

    test('has to be followed, by who can', () {
      final hand = cardsOf('AS 2H KH 3C');
      final trick = Trick(cardsOf('QH'));
      expect(trick.allowed(hand, CardSuit.spades), cardsOf('2H KH'));
      expect(Trick(cardsOf('9D')).allowed(hand, CardSuit.spades), hand);
      expect(const Trick([]).allowed(hand, CardSuit.spades), hand);
    });

    test('has to be taken in Call Break, by who can', () {
      final hand = cardsOf('AS 4S 2H KH 3C');
      List<PlayingCard> allowed(String trick) =>
          Trick(cardsOf(trick)).allowed(hand, CardSuit.spades, mustWin: true);
      expect(allowed('QH'), cardsOf('KH'));
      // A spade lies there already: no heart can beat it.
      expect(allowed('QH 2S'), cardsOf('2H KH'));
      expect(allowed('AH'), cardsOf('2H KH'));
      expect(allowed('9D'), cardsOf('AS 4S'));
      expect(allowed('9D 5S'), cardsOf('AS'));
    });

    test('no spade is high enough: any card will do', () {
      final hand = cardsOf('4S 2H 3C');
      expect(
        Trick(cardsOf('9D 5S')).allowed(hand, CardSuit.spades, mustWin: true),
        hand,
      );
    });
  });

  test('who showed that they have none of a suit', () {
    final history = TrickHistory(
      cardsOf('AH 2H 3S 4H'),
      lead: 1,
      trumps: CardSuit.clubs,
      now: cardsOf('5D 6S'),
    );
    expect(history.winners, [1]);
    expect(history.without, {
      3: {CardSuit.hearts},
      2: {CardSuit.diamonds},
    });
  });
}
