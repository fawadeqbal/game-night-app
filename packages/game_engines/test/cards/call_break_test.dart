import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

import 'card_room.dart';

const _engine = CallBreakEngine();

/// Each seat has the whole of one suit, and seat 0 the spades.
CallBreakState _suits({int hands = 1, int round = 1}) {
  final start = _engine.start(CallBreakRules(hands: hands), 4, round: round);
  return CallBreakState(
    rules: start.rules,
    seats: start.seats,
    first: start.first,
    turn: start.turn,
    counts: start.counts,
    held: HeldCards(
      seed: 1,
      hands: {
        for (final suit in CardSuit.values)
          suit.index: [
            for (var rank = 2; rank <= 14; rank++) PlayingCard(rank, suit),
          ],
      },
    ),
  );
}

CallBreakState _bid(CallBreakState state, List<int> bids) =>
    bids.fold(state, (now, bid) => _engine.play(now, CallBreakBid(bid)).state);

void main() {
  test('everyone says how many, from 1 to 13, and the first one leads', () {
    final start = _suits(round: 2);
    expect(start.turn, 1);
    for (final bid in [0, 14, -1]) {
      expect(_engine.allows(start, CallBreakBid(bid)), isFalse);
    }
    expect(_engine.allows(start, CallBreakPlay(PlayingCard.of('2H'))), isFalse);
    final state = _bid(start, [1, 2, 3, 13]);
    expect(state.bids, [13, 1, 2, 3]);
    expect(state.turn, 1);
    expect(state.isBidding, isFalse);
  });

  test('what a bid is worth', () {
    expect(CallBreakHand.worthOf(3, 3), 30);
    expect(CallBreakHand.worthOf(3, 5), 32);
    expect(CallBreakHand.worthOf(3, 2), -30);
    expect(CallBreakHand.worthOf(1, 13), 22);
  });

  test('a hand to its end, and the next one begins with the next player', () {
    var state = _bid(_suits(hands: 3), [10, 1, 2, 4]);
    late Map<String, Object?> event;
    for (var at = 0; at < 52; at++) {
      final played = _engine.play(state, CallBreakPlay(state.allowed!.first));
      state = played.state;
      event = played.event;
    }
    final told = CallBreakEvent.fromMap(event) as CallBreakPlayed;
    expect([for (final hand in told.hands!) hand.points], [103, -10, -20, -40]);
    expect(told.isOver, isFalse);
    expect([for (final seat in state.seats) seat.score], [103, -10, -20, -40]);
    expect([state.hand, state.turn, state.first], [2, 1, 1]);
    expect(state.isBidding, isTrue);
    expect(state.counts, [13, 13, 13, 13]);
  });

  test('the last hand ends the game, and the most points win', () {
    var state = _bid(_suits(), [13, 1, 1, 1]);
    while (state.turn != null) {
      state = _engine.play(state, CallBreakPlay(state.allowed!.first)).state;
    }
    expect(state.places, {0: 1, 1: 2, 2: 2, 3: 2});
    // A finished room may have lost its table: the players still say it all.
    final room = _engine.write(state, cardRoom(const CallBreakRules(), 4));
    final read = _engine.read(
      room.copyWith(room: room.room.copyWith(state: const {})),
    );
    expect(read.places, state.places);
    expect(read.seats.first.hands.single.won, 13);
  });

  test('computers bid about what they take', () {
    final random = Random(5);
    var bids = 0;
    var made = 0;
    for (var game = 0; game < 20; game++) {
      var state = _engine.deal(
        _engine.start(const CallBreakRules(hands: 3), 4, round: game + 1),
        random,
      );
      while (state.turn != null) {
        state = _engine
            .play(state, _engine.choose(state, random, level: BotLevel.hard))
            .state;
      }
      for (final seat in state.seats) {
        bids += seat.hands.length;
        made += seat.hands.where((hand) => hand.isMade).length;
      }
    }
    expect(bids, 240);
    expect(made / bids, greaterThan(.6));
  });
}
