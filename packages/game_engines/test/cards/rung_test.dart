import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

import 'card_room.dart';

const _engine = RungEngine();

/// Each seat has the whole of one suit: 0 spades, 1 hearts, 2 clubs and
/// 3 diamonds. Whoever holds the trumps takes every trick.
RungState _suits({RungRules rules = const RungRules(), int round = 1}) {
  final start = _engine.start(rules, 4, round: round);
  return RungState(
    rules: rules,
    seats: start.seats,
    caller: start.caller,
    turn: start.turn,
    counts: start.counts,
    held: HeldCards(
      seed: 1,
      hands: {
        for (final suit in CardSuit.values)
          suit.index: [
            for (var rank = 2; rank <= 6; rank++) PlayingCard(rank, suit),
          ],
      },
      rest: [
        for (final suit in CardSuit.values)
          for (var rank = 7; rank <= 14; rank++) PlayingCard(rank, suit),
      ],
    ),
  );
}

/// Plays to the end of this hand with the first card that fits.
(RungState, RungPlayed) _handOver(RungState state) {
  var now = state;
  while (true) {
    final played = _engine.play(now, RungPlay(now.allowed!.first));
    now = played.state;
    final event = RungEvent.fromMap(played.event) as RungPlayed;
    if (event.hand != null) return (now, event);
  }
}

void main() {
  test('the first to choose goes round with every game', () {
    for (var round = 1; round <= 5; round++) {
      expect(
        _engine.start(const RungRules(), 4, round: round).turn,
        (round - 1) % 4,
      );
    }
  });

  test('trumps first, from five cards, and then everyone gets thirteen', () {
    final state = _suits();
    expect(_engine.allows(state, RungPlay(PlayingCard.of('2S'))), isFalse);
    final after = _engine.play(state, const RungCall(CardSuit.hearts)).state;
    expect(after.trumps, CardSuit.hearts);
    expect(after.turn, 0);
    expect(after.counts, [13, 13, 13, 13]);
    expect(after.handOf(3), hasLength(13));
    expect(_engine.allows(after, const RungCall(CardSuit.clubs)), isFalse);
  });

  test('a card that has to follow suit, and one nobody holds', () {
    var state = _engine.play(_suits(), const RungCall(CardSuit.hearts)).state;
    expect(_engine.allows(state, RungPlay(PlayingCard.of('2H'))), isFalse);
    state = _engine.play(state, RungPlay(PlayingCard.of('2S'))).state;
    expect(state.turn, 1);
    // No spade: any card will do.
    expect(state.allowed, hasLength(13));
    expect(
      () => _engine.play(state, RungPlay(PlayingCard.of('2S'))),
      throwsA(isA<IllegalMove>()),
    );
  });

  test('single sir ends with the seventh trick, a kot when none is lost', () {
    final (state, event) = _handOver(
      _engine.play(_suits(), const RungCall(CardSuit.hearts)).state,
    );
    expect(event.isOver, isTrue);
    expect(event.hand!.won, [0, 7]);
    expect(event.hand!.isKot, isTrue);
    expect(state.turn, isNull);
    expect([for (final seat in state.seats) seat.score], [0, 7, 0, 7]);
    expect(state.places, {0: 2, 1: 1, 2: 2, 3: 1});
    expect(state.seats[1].hands.single.own, 7);
    expect(state.seats[3].hands.single.own, 0);
  });

  group('double sir', () {
    const rules = RungRules(isDouble: true);

    test('the pile goes to who takes two in a row', () {
      var state = _engine
          .play(_suits(rules: rules), const RungCall(CardSuit.spades))
          .state;
      for (var at = 0; at < 4; at++) {
        state = _engine.play(state, RungPlay(state.allowed!.first)).state;
      }
      expect(
        [state.won, state.pile, state.last],
        [
          [0, 0],
          1,
          0,
        ],
      );
      late RungPlayed event;
      for (var at = 0; at < 4; at++) {
        final played = _engine.play(state, RungPlay(state.allowed!.first));
        state = played.state;
        event = RungEvent.fromMap(played.event) as RungPlayed;
      }
      expect(event.took, 2);
      expect(
        [state.won, state.pile, state.last],
        [
          [2, 0],
          0,
          null,
        ],
      );
    });

    test('goes on for all thirteen when the others have none', () {
      final (_, event) = _handOver(
        _engine
            .play(_suits(rules: rules), const RungCall(CardSuit.spades))
            .state,
      );
      expect(event.hand!.won, [13, 0]);
    });
  });

  test('what a hand is worth', () {
    int worth({required bool isCallers, required bool isKot}) =>
        RungEngine.worthOf(isCallers: isCallers, isKot: isKot);
    expect(
      [
        worth(isCallers: true, isKot: false),
        worth(isCallers: false, isKot: false),
        worth(isCallers: true, isKot: true),
        worth(isCallers: false, isKot: true),
      ],
      [1, 2, 3, 4],
    );
  });

  group('to 5 points', () {
    const rules = RungRules(target: 5);

    test('after a kot the partner chooses, and the points stay', () {
      final (state, event) = _handOver(
        _engine
            .play(_suits(rules: rules), const RungCall(CardSuit.spades))
            .state,
      );
      expect(event.isOver, isFalse);
      expect(event.hand!.points, [3, 0]);
      expect([state.hand, state.caller, state.turn], [2, 2, 2]);
      expect(state.points, [3, 0]);
      expect(state.trumps, isNull);
      expect(state.counts, [5, 5, 5, 5]);
      expect([for (final seat in state.seats) seat.score], [3, 0, 3, 0]);
    });

    test('a lost hand passes the choice on', () {
      final (state, event) = _handOver(
        _engine
            .play(_suits(rules: rules), const RungCall(CardSuit.diamonds))
            .state,
      );
      expect(event.hand!.points, [0, 4]);
      expect(state.caller, 1);
    });
  });

  test('a phone never learns what the others hold', () {
    final room = _engine.write(
      _engine.deal(_engine.start(const RungRules(), 4), Random(3)),
      cardRoom(const RungRules(), 4),
    );
    for (final seat in [null, 0, 1, 2, 3]) {
      final state = _engine.read(shownTo(seat, room));
      for (var other = 0; other < 4; other++) {
        expect(state.handOf(other), other == seat ? hasLength(5) : isNull);
      }
      expect(state.held.rest, isEmpty);
    }
  });

  test('computer partners beat players who pay no attention', () {
    var won = 0;
    for (var seed = 0; seed < 60; seed++) {
      final random = Random(seed);
      var state = _engine.deal(
        _engine.start(const RungRules(), 4, round: seed + 1),
        random,
      );
      while (state.turn != null) {
        final isGood = RungState.teamOf(state.turn!) == 0;
        state = _engine
            .play(
              state,
              _engine.choose(
                state,
                random,
                level: isGood ? BotLevel.hard : BotLevel.easy,
              ),
            )
            .state;
      }
      if (state.places![0] == 1) won++;
    }
    expect(won, greaterThan(33));
  });
}
