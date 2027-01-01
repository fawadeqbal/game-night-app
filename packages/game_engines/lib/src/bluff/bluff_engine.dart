import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/bluff/bluff_brain.dart';
import 'package:gn_game_engines/src/bluff/bluff_event.dart';
import 'package:gn_game_engines/src/bluff/bluff_state.dart';
import 'package:gn_game_engines/src/cards/card_engine.dart';
import 'package:gn_game_engines/src/cards/held_cards.dart';
import 'package:gn_game_engines/src/cards/playing_card.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// What a player does. Everything but a call only on their turn.
sealed class BluffMove {
  const BluffMove();

  /// As the server takes it.
  Map<String, Object?> toMap();
}

/// Puts [count] cards face down and says they are of [rank].
final class BluffPlay extends BluffMove {
  BluffPlay(List<PlayingCard> this.cards, this.rank) : count = cards.length;

  /// By someone whose cards this phone doesn't know.
  const BluffPlay.unseen(this.count, this.rank) : cards = null;

  final List<PlayingCard>? cards;
  final int count;
  final int rank;

  @override
  Map<String, Object?> toMap() => {
    't': 'play',
    'cards': PlayingCard.codesOf(cards ?? const []),
    'r': BluffEvent.codeOf(rank),
  };
}

final class BluffPass extends BluffMove {
  const BluffPass();

  @override
  Map<String, Object?> toMap() => const {'t': 'pass'};
}

/// Doesn't believe the last player.
final class BluffCall extends BluffMove {
  const BluffCall({this.shown});

  /// What was turned over. Null for a phone that is the referee, which knows.
  final List<PlayingCard>? shown;

  @override
  Map<String, Object?> toMap() => const {'t': 'call'};
}

/// Bluff, also known as Cheat or I Doubt It. By the rules of the server's
/// `bluff_play_for`, `bluff_pass_for` and `bluff_call_for`.
///
/// The whole pack is dealt to three to six players. Whoever starts a round
/// puts one to four cards face down and names their rank, true or not. The
/// others in turn put down cards of the same rank, or say they are, or pass.
/// Until someone else plays anyone can call the last player's bluff. Was it
/// one, they take the whole pile, and if not, whoever called does. The one who
/// was right starts the next round. When all the others pass, the pile is put
/// away and the last player starts again. The first without cards wins.
final class BluffEngine implements CardEngine<BluffState, BluffMove> {
  const BluffEngine();

  @override
  GameKind get kind => GameKind.bluff;

  @override
  BluffState start(GameRules rules, int players, {int round = 1}) {
    final lead = (round - 1) % players;
    return BluffState(
      rules: rules as BluffRules,
      turn: lead,
      seats: [
        for (final (seat, cards) in BluffState.dealOf(players, lead).indexed)
          BluffSeat(seat: seat, cards: cards),
      ],
    );
  }

  @override
  BluffState deal(BluffState state, Random random) => _with(
    state,
    held: HeldCards.seeded(random)
        .dealt([for (final one in state.seats) one.cards]),
  );

  @override
  BluffState read(RoomSnapshot snapshot) {
    final RoomSnapshot(:room, :players) = snapshot;
    final state = room.state;
    final counts = state['n'] as List?;
    final dealt = players.isEmpty
        ? const <int>[]
        : BluffState.dealOf(
            players.length,
            max(0, players.indexWhere((p) => p.seat == room.turnSeat)),
          );
    final turn = room.turnSeat;
    final by = (state['by'] as num?)?.toInt();
    // Whoever played last has left, or everyone who could have answered them
    // has: a new round starts, as on the server.
    final isOn =
        by != null && by != turn && players.any((one) => one.seat == by);
    int inRound(String key) => isOn ? (state[key] as num?)?.toInt() ?? 0 : 0;
    final held = HeldCards.read(state);
    return BluffState(
      rules: room.rules as BluffRules,
      turn: turn,
      rank: isOn ? BluffEvent.rankOf(state['rank']) : null,
      by: isOn ? by : null,
      last: inRound('last'),
      pile: inRound('pile'),
      passes: !isOn || turn == null
          ? 0
          : players.where((one) => _isBetween(one.seat, by, turn)).length,
      held: isOn || held.pile.isEmpty ? held : held.copyWith(pile: const []),
      seats: [
        for (final (at, player) in players.indexed)
          BluffSeat(
            seat: player.seat,
            // A game that is over may have lost its state.
            cards: counts != null && player.seat < counts.length
                ? (counts[player.seat]! as num).toInt()
                : room.status == RoomStatus.playing
                ? dealt[at]
                : player.score,
            tally: BluffTally.read(player.state),
          ),
      ],
    );
  }

  /// Whether [seat] comes after [by] and before [turn], round the table.
  static bool _isBetween(int seat, int by, int turn) =>
      by < turn ? seat > by && seat < turn : seat > by || seat < turn;

  @override
  RoomSnapshot write(BluffState state, RoomSnapshot snapshot) {
    final places = state.places;
    final seats = snapshot.players.fold(0, (most, p) => max(most, p.seat + 1));
    return snapshot.copyWith(
      room: snapshot.room.copyWith(
        turnSeat: state.turn,
        status: state.turn == null ? RoomStatus.finished : RoomStatus.playing,
        state: {
          'n': [
            for (var seat = 0; seat < seats; seat++) state.at(seat)?.cards ?? 0,
          ],
          'rank': switch (state.rank) {
            null => null,
            final rank => BluffEvent.codeOf(rank),
          },
          'by': state.by,
          'last': state.last,
          'pile': state.pile,
          'pass': state.passes,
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
                'results': [seat.tally.toMap()],
                'place': ?places?[seat.seat],
              },
            ),
          },
      ],
    );
  }

  @override
  BluffMove? readMove(Map<String, Object?> data) => switch (data['t']) {
    'play' => BluffPlay.unseen(
      (data['n']! as num).toInt(),
      BluffEvent.rankOf(data['r'])!,
    ),
    'pass' => const BluffPass(),
    'call' => BluffCall(
      shown: switch (data['show']) {
        null => null,
        final cards => PlayingCard.listOf(cards),
      },
    ),
    _ => null,
  };

  /// Who goes is on turn in [state], also for a call from someone who isn't:
  /// it takes the turn.
  @override
  bool allows(BluffState state, BluffMove move) {
    final seat = state.turn;
    if (seat == null) return false;
    switch (move) {
      case BluffPass():
        return state.mayPass(seat);
      case BluffCall():
        return state.mayCall(seat);
      case BluffPlay(:final cards, :final count, :final rank):
        final hand = state.handOf(seat);
        return state.mayPlay(seat) &&
            count >= 1 &&
            count <= BluffState.mostAtOnce &&
            count <= state.at(seat)!.cards &&
            (state.rank ?? rank) == rank &&
            (cards == null ||
                cards.toSet().length == count &&
                    (hand == null || cards.every(hand.contains)));
    }
  }

  @override
  BluffMove choose(
    BluffState state,
    Random random, {
    BotLevel level = BotLevel.medium,
  }) => switch (BluffBrain(random, level).decide(state)) {
    (isCall: true, cards: _, rank: _) => const BluffCall(),
    (isCall: _, cards: [], rank: _) => const BluffPass(),
    (isCall: _, :final cards, :final rank) => BluffPlay(cards, rank!),
  };

  /// Someone who isn't there never lies and never calls: they start with a
  /// card they have, and pass.
  @override
  BluffMove standIn(BluffState state, Random random) {
    if (state.by != null) return const BluffPass();
    final card = state.handOf(state.turn)!.first;
    return BluffPlay([card], card.rank);
  }

  @override
  BluffState? passOn(BluffState state) => null;

  @override
  Played<BluffState> play(BluffState state, BluffMove move) {
    if (!allows(state, move)) throw const IllegalMove('not now');
    return switch (move) {
      final BluffPlay play => _play(state, play),
      BluffPass() => _pass(state),
      final BluffCall call => _call(state, call),
    };
  }

  Played<BluffState> _play(BluffState state, BluffPlay move) {
    final seat = state.turn!;
    final BluffPlay(:cards, :count, :rank) = move;
    final held = state.held;
    return Played(
      BluffState(
        rules: state.rules,
        turn: state.after(seat),
        rank: rank,
        by: seat,
        last: count,
        pile: state.pile + count,
        held: cards == null
            ? held
            : held
                  .without(seat, cards)
                  .copyWith(
                    pile: held.isReferee ? [...held.pile, ...cards] : null,
                  ),
        seats: _seats(state, {
          seat: state.at(seat)!.cards - count,
        }, (tally, at) => at == seat ? tally.plus(plays: 1) : tally),
      ),
      BluffPlayed(count: count, rank: rank).toMap(),
    );
  }

  Played<BluffState> _pass(BluffState state) {
    final passes = state.passes + 1;
    if (passes < state.seats.length - 1) {
      return Played(
        _with(state, turn: state.after(state.turn!), passes: passes),
        const BluffPassed().toMap(),
      );
    }
    // Nobody called: the last cards were good, whatever they were.
    final by = state.by!;
    final isWon = state.isLastChance;
    return Played(
      BluffState(
        rules: state.rules,
        turn: isWon ? null : by,
        seats: state.seats,
        held: state.held.copyWith(pile: const []),
      ),
      BluffPassed(isCleared: true, winner: isWon ? by : null).toMap(),
    );
  }

  Played<BluffState> _call(BluffState state, BluffCall move) {
    final caller = state.turn!;
    final by = state.by!;
    final pile = state.held.pile;
    final shown = move.shown ?? pile.sublist(pile.length - state.last);
    final isLie = shown.any((card) => card.rank != state.rank);
    final to = isLie ? by : caller;
    final isWon = !isLie && state.isLastChance;
    final hand = state.handOf(to);
    return Played(
      BluffState(
        rules: state.rules,
        turn: isWon
            ? null
            : isLie
            ? caller
            : by,
        held: state.held.copyWith(
          pile: const [],
          hands: {
            ...state.held.hands,
            if (hand != null) to: [...hand, ...pile],
          },
        ),
        seats: _seats(
          state,
          {to: state.at(to)!.cards + state.pile},
          (tally, at) => at == caller
              ? tally.plus(calls: 1, right: isLie ? 1 : 0)
              : at == by && isLie
              ? tally.plus(caught: 1)
              : tally,
        ),
      ),
      BluffCalled(
        of: by,
        shown: shown,
        isLie: isLie,
        to: to,
        pile: state.pile,
        winner: isWon ? by : null,
      ).toMap(),
    );
  }

  static List<BluffSeat> _seats(
    BluffState state,
    Map<int, int> cards,
    BluffTally Function(BluffTally tally, int seat) tallied,
  ) => [
    for (final one in state.seats)
      BluffSeat(
        seat: one.seat,
        cards: cards[one.seat] ?? one.cards,
        tally: tallied(one.tally, one.seat),
      ),
  ];

  static BluffState _with(
    BluffState state, {
    int? turn,
    int? passes,
    HeldCards? held,
  }) => BluffState(
    rules: state.rules,
    seats: state.seats,
    turn: turn ?? state.turn,
    rank: state.rank,
    by: state.by,
    last: state.last,
    pile: state.pile,
    passes: passes ?? state.passes,
    held: held ?? state.held,
  );
}
