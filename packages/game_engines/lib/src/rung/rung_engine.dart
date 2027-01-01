import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/cards/card_engine.dart';
import 'package:gn_game_engines/src/cards/held_cards.dart';
import 'package:gn_game_engines/src/cards/playing_card.dart';
import 'package:gn_game_engines/src/cards/tricks.dart';
import 'package:gn_game_engines/src/game_engine.dart';
import 'package:gn_game_engines/src/rung/rung_brain.dart';
import 'package:gn_game_engines/src/rung/rung_event.dart';
import 'package:gn_game_engines/src/rung/rung_state.dart';

/// What a player does on their turn.
sealed class RungMove {
  const RungMove();

  /// As the server takes it.
  Map<String, Object?> toMap();
}

/// Chooses the trumps.
final class RungCall extends RungMove {
  const RungCall(this.trumps);

  final CardSuit trumps;

  @override
  Map<String, Object?> toMap() => {'t': 'rung', 'r': trumps.code};
}

/// Plays a card.
final class RungPlay extends RungMove {
  const RungPlay(this.card);

  final PlayingCard card;

  @override
  Map<String, Object?> toMap() => {'t': 'play', 'c': card.code};
}

/// Rung, also known as Court Piece. By the rules of the server's
/// `rung_call_for` and `card_play_for`.
///
/// Four players in two teams. One sees five cards and chooses the trumps, then
/// everyone gets thirteen. They follow the suit that was led when they can.
/// The team with seven tricks wins the hand.
///
/// In single sir every trick counts at once, and the hand ends with the
/// seventh. In double sir the tricks lie in the middle until the same player
/// takes two in a row, and that player's team gets them all. Whoever takes the
/// last trick gets what is left.
final class RungEngine implements CardEngine<RungState, RungMove> {
  const RungEngine();

  static const _players = RungState.players;

  @override
  GameKind get kind => GameKind.rung;

  @override
  RungState start(GameRules rules, int players, {int round = 1}) {
    final caller = (round - 1) % _players;
    return RungState(
      rules: rules as RungRules,
      caller: caller,
      turn: caller,
      counts: List.filled(_players, RungState.firstCards),
      seats: [for (var seat = 0; seat < _players; seat++) RungSeat(seat: seat)],
    );
  }

  @override
  RungState deal(RungState state, Random random) =>
      _with(state, held: HeldCards.seeded(random).dealt(state.counts));

  /// Once the game is over the room may not have its state any more. What the
  /// players keep says how it went.
  @override
  RungState read(RoomSnapshot snapshot) {
    final RoomSnapshot(:room, :players) = snapshot;
    final state = room.state;
    final caller = (state['caller'] as num?)?.toInt() ?? room.turnSeat ?? 0;
    final hands = RungHand.listOf(players.firstOrNull?.state['results']);
    return RungState(
      rules: room.rules as RungRules,
      turn: room.turnSeat,
      hand: (state['hand'] as num?)?.toInt() ?? max(1, hands.length),
      caller: caller,
      trumps: CardSuit.of(state['rung']),
      lead: (state['lead'] as num?)?.toInt() ?? caller,
      trick: PlayingCard.listOf(state['trick']),
      counts: countsOf(state['n'], _players, fallback: RungState.firstCards),
      won: countsOf(state['won'], RungState.teams),
      pile: (state['pile'] as num?)?.toInt() ?? 0,
      last: (state['last'] as num?)?.toInt(),
      points: countsOf(state['pts'], RungState.teams),
      seen: PlayingCard.listOf(state['seen']),
      held: HeldCards.read(state),
      seats: [
        for (final RoomPlayer(:seat, :score, state: own) in players)
          RungSeat(
            seat: seat,
            score: score,
            own: (own['t'] as num?)?.toInt() ?? 0,
            hands: RungHand.listOf(own['results']),
          ),
      ],
    );
  }

  @override
  RoomSnapshot write(RungState state, RoomSnapshot snapshot) =>
      snapshot.copyWith(
        room: snapshot.room.copyWith(
          turnSeat: state.turn,
          status: state.turn == null ? RoomStatus.finished : RoomStatus.playing,
          state: {
            'hand': state.hand,
            'caller': state.caller,
            'rung': state.trumps?.code,
            'lead': state.lead,
            'trick': PlayingCard.codesOf(state.trick),
            'n': state.counts,
            'won': state.won,
            'pile': state.pile,
            'last': state.last,
            'pts': state.points,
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
                  't': seat.own,
                  'results': [
                    for (final hand in seat.hands) hand.toMap(withOwn: true),
                  ],
                },
              ),
            },
        ],
      );

  @override
  RungMove? readMove(Map<String, Object?> data) => switch (data['t']) {
    'rung' => RungCall(CardSuit.of(data['r'])!),
    'play' => RungPlay(PlayingCard.of(data['c']! as String)),
    _ => null,
  };

  @override
  bool allows(RungState state, RungMove move) =>
      state.turn != null &&
      switch (move) {
        RungCall() => state.trumps == null,
        RungPlay(:final card) =>
          state.trumps != null &&
              !state.seen.contains(card) &&
              !state.trick.contains(card) &&
              // Nobody but the server knows what the others hold.
              (state.allowed?.contains(card) ?? true),
      };

  @override
  RungMove choose(
    RungState state,
    Random random, {
    BotLevel level = BotLevel.medium,
  }) {
    final brain = RungBrain(random, level);
    return state.trumps == null
        ? RungCall(brain.trumps(state.handOf(state.turn)!))
        : RungPlay(brain.card(state));
  }

  @override
  RungMove standIn(RungState state, Random random) => choose(state, random);

  @override
  RungState? passOn(RungState state) => null;

  @override
  Played<RungState> play(RungState state, RungMove move) {
    if (!allows(state, move)) throw const IllegalMove('not that card');
    return switch (move) {
      RungCall(:final trumps) => Played(
        _with(
          state,
          trumps: trumps,
          counts: List.filled(_players, RungState.handSize),
          held: state.held.dealtRest(RungState.handSize - RungState.firstCards),
        ),
        RungCalled(trumps).toMap(),
      ),
      RungPlay(:final card) => _play(state, card),
    };
  }

  Played<RungState> _play(RungState state, PlayingCard card) {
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
        RungPlayed(card).toMap(),
      );
    }
    final winner = TrickHistory.seatAt(
      state.lead,
      Trick(trick).bestAt(state.trumps)!,
    );
    final team = RungState.teamOf(winner);
    final pile = state.pile + 1;
    final isLast = counts.every((count) => count == 0);
    final takes = !state.rules.isDouble || state.last == winner || isLast;
    final won = takes
        ? state.won.withAt(team, state.won[team] + pile)
        : state.won;
    final seats = [
      for (final one in state.seats)
        RungSeat(
          seat: one.seat,
          hands: one.hands,
          own: one.own + (one.seat == winner ? 1 : 0),
          score: state.rules.target == 0
              ? won[RungState.teamOf(one.seat)]
              : one.score,
        ),
    ];
    final after = RungState(
      rules: state.rules,
      seats: seats,
      turn: winner,
      hand: state.hand,
      caller: state.caller,
      trumps: state.trumps,
      lead: winner,
      counts: counts,
      won: won,
      pile: takes ? 0 : pile,
      last: takes ? null : winner,
      points: state.points,
      seen: [...state.seen, ...trick],
      held: held,
    );
    final took = takes ? pile : 0;
    if (!_isDecided(won, isDouble: state.rules.isDouble, isLast: isLast)) {
      return Played(
        after,
        RungPlayed(card, winner: winner, took: took).toMap(),
      );
    }
    return _end(after, card, winner: winner, took: took);
  }

  /// Seven tricks win. In double sir a team that has all of them so far plays
  /// on for a kot, which needs all thirteen.
  static bool _isDecided(
    List<int> won, {
    required bool isDouble,
    required bool isLast,
  }) =>
      isLast ||
      won.reduce(max) >= RungState.toWin && !(isDouble && won.reduce(min) == 0);

  /// What a hand is worth: 1 for the team that chose the trumps, 2 for the
  /// other one, and 3 and 4 for a kot.
  static int worthOf({required bool isCallers, required bool isKot}) =>
      switch ((isCallers, isKot)) {
        (true, false) => 1,
        (false, false) => 2,
        (true, true) => 3,
        (false, true) => 4,
      };

  Played<RungState> _end(
    RungState state,
    PlayingCard card, {
    required int winner,
    required int took,
  }) {
    final RungState(:won, :caller, :rules) = state;
    final team = won[0] > won[1] ? 0 : 1;
    final isKot = won[1 - team] == 0;
    final isCallers = team == RungState.teamOf(caller);
    final gained = const [
      0,
      0,
    ].withAt(team, worthOf(isCallers: isCallers, isKot: isKot));
    final points = [
      for (final (at, before) in state.points.indexed) before + gained[at],
    ];
    final isOver = rules.target == 0 || points[team] >= rules.target;
    RungHand lineOf(int own) => RungHand(
      caller: caller,
      trumps: state.trumps!,
      won: won,
      points: gained,
      own: own,
    );
    // Whoever chose keeps choosing while their team wins, and after a kot it
    // is their partner. Otherwise it goes on to the next player.
    final next = !isCallers
        ? caller + 1
        : isKot
        ? caller + 2
        : caller;
    final counts = List.filled(_players, RungState.firstCards);
    final seats = [
      for (final one in state.seats)
        RungSeat(
          seat: one.seat,
          hands: [...one.hands, lineOf(one.own)],
          score: rules.target == 0
              ? one.score
              : points[RungState.teamOf(one.seat)],
        ),
    ];
    return Played(
      isOver
          ? RungState(
              rules: rules,
              seats: seats,
              hand: state.hand,
              caller: caller,
              trumps: state.trumps,
              lead: state.lead,
              counts: state.counts,
              won: won,
              points: points,
              seen: state.seen,
              held: state.held,
            )
          : RungState(
              rules: rules,
              seats: seats,
              hand: state.hand + 1,
              caller: next % _players,
              turn: next % _players,
              counts: counts,
              points: points,
              held: state.held.dealt(counts),
            ),
      RungPlayed(
        card,
        winner: winner,
        took: took,
        hand: lineOf(0),
        isOver: isOver,
      ).toMap(),
    );
  }

  static RungState _with(
    RungState state, {
    int? turn,
    CardSuit? trumps,
    List<PlayingCard>? trick,
    List<int>? counts,
    HeldCards? held,
  }) => RungState(
    rules: state.rules,
    seats: state.seats,
    turn: turn ?? state.turn,
    hand: state.hand,
    caller: state.caller,
    trumps: trumps ?? state.trumps,
    lead: state.lead,
    trick: trick ?? state.trick,
    counts: counts ?? state.counts,
    won: state.won,
    pile: state.pile,
    last: state.last,
    points: state.points,
    seen: state.seen,
    held: held ?? state.held,
  );
}
