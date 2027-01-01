import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/call_break/call_break_brain.dart';
import 'package:gn_game_engines/src/call_break/call_break_event.dart';
import 'package:gn_game_engines/src/call_break/call_break_state.dart';
import 'package:gn_game_engines/src/cards/card_engine.dart';
import 'package:gn_game_engines/src/cards/held_cards.dart';
import 'package:gn_game_engines/src/cards/playing_card.dart';
import 'package:gn_game_engines/src/cards/tricks.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// What a player does on their turn.
sealed class CallBreakMove {
  const CallBreakMove();

  /// As the server takes it.
  Map<String, Object?> toMap();
}

/// Says how many tricks they will take.
final class CallBreakBid extends CallBreakMove {
  const CallBreakBid(this.tricks);

  final int tricks;

  @override
  Map<String, Object?> toMap() => {'t': 'bid', 'n': tricks};
}

final class CallBreakPlay extends CallBreakMove {
  const CallBreakPlay(this.card);

  final PlayingCard card;

  @override
  Map<String, Object?> toMap() => {'t': 'play', 'c': card.code};
}

/// Call Break. By the rules of the server's `call_bid_for` and
/// `card_play_for`.
///
/// Four players, each for themselves, and spades are always the trumps. Before
/// a hand everyone says how many of its thirteen tricks they will take. They
/// follow the suit that was led with a higher card if they can, and without
/// that suit they play a spade if it takes the trick. Whoever takes as many as
/// they said gets that many points and a tenth for every trick more. Anyone
/// else loses as many as they said.
final class CallBreakEngine
    implements CardEngine<CallBreakState, CallBreakMove> {
  const CallBreakEngine();

  static const _players = CallBreakState.players;
  static final _full = List.filled(_players, CallBreakState.handSize);

  @override
  GameKind get kind => GameKind.callBreak;

  @override
  CallBreakState start(GameRules rules, int players, {int round = 1}) {
    final first = (round - 1) % _players;
    return CallBreakState(
      rules: rules as CallBreakRules,
      first: first,
      turn: first,
      counts: _full,
      seats: [
        for (var seat = 0; seat < _players; seat++) CallBreakSeat(seat: seat),
      ],
    );
  }

  @override
  CallBreakState deal(CallBreakState state, Random random) =>
      _with(state, held: HeldCards.seeded(random).dealt(state.counts));

  @override
  CallBreakState read(RoomSnapshot snapshot) {
    final RoomSnapshot(:room, :players) = snapshot;
    final state = room.state;
    final first = (state['first'] as num?)?.toInt() ?? room.turnSeat ?? 0;
    final seats = [
      for (final RoomPlayer(:seat, :score, state: own) in players)
        CallBreakSeat(
          seat: seat,
          score: score,
          hands: callBreakHandsOf(own['results']),
        ),
    ];
    return CallBreakState(
      rules: room.rules as CallBreakRules,
      seats: seats,
      turn: room.turnSeat,
      hand:
          (state['hand'] as num?)?.toInt() ??
          max(1, seats.firstOrNull?.hands.length ?? 1),
      first: first,
      bids: bidsOf(state['bids']),
      lead: (state['lead'] as num?)?.toInt() ?? first,
      trick: PlayingCard.listOf(state['trick']),
      counts: callBreakCounts(state['n'], fallback: CallBreakState.handSize),
      won: callBreakCounts(state['won']),
      seen: PlayingCard.listOf(state['seen']),
      held: HeldCards.read(state),
    );
  }

  @override
  RoomSnapshot write(CallBreakState state, RoomSnapshot snapshot) =>
      snapshot.copyWith(
        room: snapshot.room.copyWith(
          turnSeat: state.turn,
          status: state.turn == null ? RoomStatus.finished : RoomStatus.playing,
          state: {
            'hand': state.hand,
            'first': state.first,
            'bids': state.bids,
            'lead': state.lead,
            'trick': PlayingCard.codesOf(state.trick),
            'n': state.counts,
            'won': state.won,
            'seen': PlayingCard.codesOf(state.seen),
            if (state.held != HeldCards.none) HeldCards.key: state.held.toMap(),
          },
        ),
        players: [
          for (final player in snapshot.players)
            switch (state.at(player.seat)) {
              null => player,
              final seat => player.copyWith(
                score: seat.score,
                state: {
                  'results': [for (final hand in seat.hands) hand.toMap()],
                },
              ),
            },
        ],
      );

  @override
  CallBreakMove? readMove(Map<String, Object?> data) => switch (data['t']) {
    'bid' => CallBreakBid((data['n']! as num).toInt()),
    'play' => CallBreakPlay(PlayingCard.of(data['c']! as String)),
    _ => null,
  };

  @override
  bool allows(CallBreakState state, CallBreakMove move) =>
      state.turn != null &&
      switch (move) {
        CallBreakBid(:final tricks) =>
          state.isBidding &&
              tricks >= CallBreakState.leastBid &&
              tricks <= CallBreakState.mostBid,
        CallBreakPlay(:final card) =>
          !state.isBidding &&
              !state.seen.contains(card) &&
              !state.trick.contains(card) &&
              // Nobody but the server knows what the others hold.
              (state.allowed?.contains(card) ?? true),
      };

  @override
  CallBreakMove choose(
    CallBreakState state,
    Random random, {
    BotLevel level = BotLevel.medium,
  }) {
    final brain = CallBreakBrain(random, level);
    return state.isBidding
        ? CallBreakBid(brain.bid(state))
        : CallBreakPlay(brain.card(state));
  }

  @override
  CallBreakMove standIn(CallBreakState state, Random random) =>
      choose(state, random);

  @override
  CallBreakState? passOn(CallBreakState state) => null;

  @override
  Played<CallBreakState> play(CallBreakState state, CallBreakMove move) {
    if (!allows(state, move)) throw const IllegalMove('not that card');
    final seat = state.turn!;
    switch (move) {
      case CallBreakBid(:final tricks):
        final bids = [
          for (final (at, bid) in state.bids.indexed) at == seat ? tricks : bid,
        ];
        // All the way round, it is the first one's turn again, to lead.
        return Played(
          _with(state, bids: bids, turn: (seat + 1) % _players),
          CallBreakSaid(tricks).toMap(),
        );
      case CallBreakPlay(:final card):
        return _play(state, card);
    }
  }

  Played<CallBreakState> _play(CallBreakState state, PlayingCard card) {
    final seat = state.turn!;
    final trick = [...state.trick, card];
    final counts = state.counts.withAt(seat, state.counts[seat] - 1);
    final held = state.held.without(seat, [card]);
    if (trick.length < _players) {
      return Played(
        _with(
          state,
          trick: trick,
          counts: counts,
          held: held,
          turn: (seat + 1) % _players,
        ),
        CallBreakPlayed(card).toMap(),
      );
    }
    final winner = TrickHistory.seatAt(
      state.lead,
      Trick(trick).bestAt(CallBreakState.trumps)!,
    );
    final won = state.won.withAt(winner, state.won[winner] + 1);
    if (counts.any((count) => count > 0)) {
      return Played(
        _with(
          state,
          trick: const [],
          lead: winner,
          turn: winner,
          counts: counts,
          won: won,
          seen: [...state.seen, ...trick],
          held: held,
        ),
        CallBreakPlayed(card, winner: winner).toMap(),
      );
    }
    return _end(state, card, winner: winner, won: won);
  }

  Played<CallBreakState> _end(
    CallBreakState state,
    PlayingCard card, {
    required int winner,
    required List<int> won,
  }) {
    final hands = [
      for (final (seat, bid) in state.bids.indexed)
        CallBreakHand(
          bid: bid!,
          won: won[seat],
          points: CallBreakHand.worthOf(bid, won[seat]),
        ),
    ];
    final isOver = state.hand >= state.rules.hands;
    final first = (state.first + 1) % _players;
    return Played(
      CallBreakState(
        rules: state.rules,
        seats: [
          for (final one in state.seats)
            CallBreakSeat(
              seat: one.seat,
              score: one.score + hands[one.seat].points,
              hands: [...one.hands, hands[one.seat]],
            ),
        ],
        turn: isOver ? null : first,
        hand: isOver ? state.hand : state.hand + 1,
        first: isOver ? state.first : first,
        bids: isOver ? state.bids : const [null, null, null, null],
        won: isOver ? won : const [0, 0, 0, 0],
        counts: isOver ? List.filled(_players, 0) : _full,
        held: isOver ? HeldCards.none : state.held.dealt(_full),
      ),
      CallBreakPlayed(
        card,
        winner: winner,
        hands: hands,
        isOver: isOver,
      ).toMap(),
    );
  }

  static CallBreakState _with(
    CallBreakState state, {
    int? turn,
    List<int?>? bids,
    int? lead,
    List<PlayingCard>? trick,
    List<int>? counts,
    List<int>? won,
    List<PlayingCard>? seen,
    HeldCards? held,
  }) => CallBreakState(
    rules: state.rules,
    seats: state.seats,
    turn: turn ?? state.turn,
    hand: state.hand,
    first: state.first,
    bids: bids ?? state.bids,
    lead: lead ?? state.lead,
    trick: trick ?? state.trick,
    counts: counts ?? state.counts,
    won: won ?? state.won,
    seen: seen ?? state.seen,
    held: held ?? state.held,
  );
}
