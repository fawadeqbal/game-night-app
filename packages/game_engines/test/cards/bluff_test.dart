import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

import 'card_room.dart';

const _engine = BluffEngine();

BluffState _with(List<String> hands) => BluffState(
  rules: const BluffRules(),
  turn: 0,
  seats: [
    for (final (seat, hand) in hands.indexed)
      BluffSeat(seat: seat, cards: cardsOf(hand).length),
  ],
  held: HeldCards(
    seed: 1,
    hands: {for (final (seat, hand) in hands.indexed) seat: cardsOf(hand)},
  ),
);

Played<BluffState> _lay(BluffState state, String cards, int rank) =>
    _engine.play(state, BluffPlay(cardsOf(cards), rank));

/// Who plays out of turn is on turn for that one move.
BluffState _as(BluffState state, int seat) => _engine.read(
  _engine
      .write(state, cardRoom(const BluffRules(), state.seats.length))
      .copyWithTurn(seat),
);

extension on RoomSnapshot {
  RoomSnapshot copyWithTurn(int seat) =>
      copyWith(room: room.copyWith(turnSeat: seat));
}

void main() {
  test('the whole pack is dealt, and the leader gets the extra ones first', () {
    expect(BluffState.dealOf(3, 0), [18, 17, 17]);
    expect(BluffState.dealOf(6, 4), [9, 9, 8, 8, 9, 9]);
  });

  test('one to four cards, of one rank for the whole round', () {
    final state = _with(['AS KS 2D 3D 4D', '4S 5S', '6S 7S']);
    bool allows(String cards, int rank, [BluffState? on]) =>
        _engine.allows(on ?? state, BluffPlay(cardsOf(cards), rank));
    expect(allows('AS', 13), isTrue);
    expect(allows('AS KS 2D 3D', 9), isTrue);
    expect(allows('AS KS 2D 3D 4D', 9), isFalse);
    expect(allows('AS AS', 9), isFalse);
    expect(allows('6S', 9), isFalse);
    expect(_engine.allows(state, const BluffPass()), isFalse);
    expect(_engine.allows(state, const BluffCall()), isFalse);
    final next = _lay(state, 'AS KS', 13);
    expect(next.event.values, isNot(contains('AS')));
    expect('${next.event}', isNot(contains('AS')));
    expect(next.state.pile, 2);
    expect(allows('4S', 12, next.state), isFalse);
    expect(allows('4S', 13, next.state), isTrue);
  });

  test('a liar who is called takes the pile, and the caller leads', () {
    final lie = _lay(_with(['AS KS 2D', '4S 5S', '6S 7S']), 'AS KS', 13).state;
    final played = _engine.play(lie, const BluffCall());
    final event = BluffEvent.fromMap(played.event) as BluffCalled;
    expect([event.isLie, event.to, event.of], [true, 0, 0]);
    expect(event.shown, cardsOf('AS KS'));
    expect([for (final seat in played.state.seats) seat.cards], [3, 2, 2]);
    expect(played.state.turn, 1);
    expect(played.state.pile, 0);
    expect(played.state.seats[1].tally.right, 1);
    expect(played.state.seats[0].tally.caught, 1);
  });

  test('a wrong call takes it instead, and who told the truth leads', () {
    final fair = _lay(_with(['KH KS 2D', '4S 5S', '6S 7S']), 'KH KS', 13).state;
    final played = _engine.play(fair, const BluffCall());
    expect([for (final seat in played.state.seats) seat.cards], [1, 4, 2]);
    expect(played.state.turn, 0);
  });

  test('only the last cards count, not the older ones', () {
    var state = _lay(_with(['AS KS 2D', 'KH 5S', '6S 7S']), 'AS', 13).state;
    state = _lay(state, 'KH', 13).state;
    final event = BluffEvent.fromMap(
      _engine.play(state, const BluffCall()).event,
    ) as BluffCalled;
    expect([event.isLie, event.to, event.pile], [false, 2, 2]);
  });

  test('anyone may call before it is their turn, but not the player', () {
    final state = _lay(_with(['AS KS 2D', '4S 5S', '6S 7S']), 'AS', 13).state;
    expect(
      [for (var seat = 0; seat < 3; seat++) state.mayCall(seat)],
      [false, true, true],
    );
    final played = _engine.play(_as(state, 2), const BluffCall());
    expect(played.state.turn, 2);
  });

  test('everyone passes: the pile is put away and the last player leads', () {
    var state = _lay(_with(['AS KS 2D', '4S 5S', '6S 7S']), 'AS', 13).state;
    state = _engine.play(state, const BluffPass()).state;
    expect(state.turn, 2);
    final played = _engine.play(state, const BluffPass());
    expect((BluffEvent.fromMap(played.event) as BluffPassed).isCleared, isTrue);
    expect(played.state.turn, 0);
    expect(played.state.pile, 0);
    expect(played.state.rank, isNull);
    expect([for (final seat in played.state.seats) seat.cards], [2, 2, 2]);
  });

  group('the last card', () {
    final state = _with(['KS', '4S 5S', '6S 7S 8S']);

    test('wins once nobody called', () {
      var last = _lay(state, 'KS', 5).state;
      expect(last.isLastChance, isTrue);
      // Only a call or a pass now.
      expect(_engine.allows(last, BluffPlay(cardsOf('5S'), 5)), isFalse);
      last = _engine.play(last, const BluffPass()).state;
      last = _engine.play(last, const BluffPass()).state;
      expect(last.turn, isNull);
      expect(last.places, {0: 1, 1: 2, 2: 3});
    });

    test('wins when it was called and was true', () {
      final over = _engine
          .play(_lay(state, 'KS', 13).state, const BluffCall())
          .state;
      expect(over.turn, isNull);
      expect(over.places![0], 1);
    });

    test('comes back when it was a lie', () {
      final on = _engine
          .play(_lay(state, 'KS', 5).state, const BluffCall())
          .state;
      expect(on.turn, 1);
      expect(on.seats[0].cards, 1);
    });
  });

  test('whoever is away tells no lies', () {
    final random = Random(1);
    final lead = _engine.standIn(_with(['AS KS', '4S', '6S']), random);
    expect(lead, isA<BluffPlay>());
    final BluffPlay(:cards, :rank) = lead as BluffPlay;
    expect(cards!.single.rank, rank);
    final later = _lay(_with(['AS KS', '4S', '6S']), 'AS', 14).state;
    expect(_engine.standIn(later, random), isA<BluffPass>());
  });

  test('the phones only learn how many cards were put down', () {
    final state = _lay(
      _with(['AS KS 2D', '4S 5S', '6S 7S']),
      'AS KS',
      13,
    ).state;
    final room = _engine.write(state, cardRoom(const BluffRules(), 3));
    for (final seat in [null, 1, 2]) {
      final text = '${shownTo(seat, room).room.state}';
      expect(text, isNot(contains('AS')));
      expect(text, isNot(contains('KS')));
      expect(text, isNot(contains('2D')));
    }
  });
}
