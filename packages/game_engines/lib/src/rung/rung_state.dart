import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/cards/card_engine.dart';
import 'package:gn_game_engines/src/cards/held_cards.dart';
import 'package:gn_game_engines/src/cards/playing_card.dart';
import 'package:gn_game_engines/src/cards/tricks.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// How a hand of Rung ended, as every player keeps it.
final class RungHand {
  const RungHand({
    required this.caller,
    required this.trumps,
    required this.won,
    required this.points,
    this.own = 0,
  });

  factory RungHand.fromMap(Map<String, Object?> map) => RungHand(
    caller: (map['c'] as num?)?.toInt() ?? 0,
    trumps: CardSuit.of(map['r']) ?? CardSuit.spades,
    won: countsOf(map['w'], RungState.teams),
    points: countsOf(map['p'], RungState.teams),
    own: (map['t'] as num?)?.toInt() ?? 0,
  );

  static List<RungHand> listOf(Object? json) => [
    for (final hand in json as List? ?? const <Object?>[])
      RungHand.fromMap((hand! as Map).cast()),
  ];

  /// Who chose the trumps.
  final int caller;
  final CardSuit trumps;

  /// The tricks of each team.
  final List<int> won;

  /// What each team got for it.
  final List<int> points;

  /// The tricks this player's own cards took.
  final int own;

  int get winner => won[0] > won[1] ? 0 : 1;

  /// The others didn't get a single trick.
  bool get isKot => won[1 - winner] == 0;

  /// Without what is different for each player.
  Map<String, Object?> toMap({bool withOwn = false}) => {
    'c': caller,
    'r': trumps.code,
    'w': won,
    'p': points,
    if (withOwn) 't': own,
  };
}

final class RungSeat implements SeatState {
  const RungSeat({
    required this.seat,
    this.score = 0,
    this.hands = const [],
    this.own = 0,
  });

  @override
  final int seat;

  /// Of the team: its tricks in a game of one hand, and otherwise its points.
  @override
  final int score;

  /// The hands that are over.
  final List<RungHand> hands;

  /// The tricks their cards took in this hand.
  final int own;
}

/// A game of Rung. Partners sit across from each other, so a team has the
/// seats 0 and 2 or 1 and 3.
final class RungState implements GameState {
  const RungState({
    required this.rules,
    required this.seats,
    required this.caller,
    required this.counts,
    this.turn,
    this.hand = 1,
    this.trumps,
    int? lead,
    this.trick = const [],
    this.won = const [0, 0],
    this.pile = 0,
    this.last,
    this.points = const [0, 0],
    this.seen = const [],
    this.held = HeldCards.none,
  }) : lead = lead ?? caller;

  static const players = Trick.players;
  static const teams = 2;

  /// What the caller sees before choosing.
  static const firstCards = 5;
  static const handSize = 13;

  /// Tricks that win a hand.
  static const toWin = 7;

  final RungRules rules;
  @override
  final List<RungSeat> seats;

  /// Null once the game is over.
  @override
  final int? turn;

  /// Which hand of the game this is, from 1.
  final int hand;

  /// Who chooses the trumps and plays the first card.
  final int caller;

  /// Null until they are chosen.
  final CardSuit? trumps;

  /// Who played the first card of [trick].
  final int lead;
  final List<PlayingCard> trick;

  /// How many cards everyone holds, by seat.
  final List<int> counts;

  /// The tricks each team has in this hand.
  final List<int> won;

  /// Tricks that lie in the middle because nobody took two in a row yet. Only
  /// in double sir.
  final int pile;

  /// Who took the newest of them.
  final int? last;

  /// Each team's points from the hands before.
  final List<int> points;

  /// The cards of this hand's tricks that are over, in order.
  final List<PlayingCard> seen;
  final HeldCards held;

  static int teamOf(int seat) => seat % teams;

  /// Who sits across.
  static int partnerOf(int seat) => (seat + teams) % players;

  RungSeat? at(int? seat) => seats.where((one) => one.seat == seat).firstOrNull;

  /// What they hold, or null when this phone doesn't know.
  List<PlayingCard>? handOf(int? seat) => held.hands[seat];

  /// What the player on turn may play. Null when their cards aren't known.
  List<PlayingCard>? get allowed => trumps == null || turn == null
      ? null
      : switch (handOf(turn)) {
          null => null,
          final hand => Trick(trick).allowed(hand, trumps),
        };

  @override
  Map<int, int>? get places {
    if (turn != null) return null;
    final best = seats
        .map((seat) => seat.score)
        .reduce((a, b) => a > b ? a : b);
    return {for (final one in seats) one.seat: one.score == best ? 1 : 2};
  }
}
