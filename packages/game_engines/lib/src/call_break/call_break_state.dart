import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/cards/card_engine.dart';
import 'package:gn_game_engines/src/cards/held_cards.dart';
import 'package:gn_game_engines/src/cards/playing_card.dart';
import 'package:gn_game_engines/src/cards/tricks.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// A player's hand of Call Break that is over.
final class CallBreakHand {
  const CallBreakHand({
    required this.bid,
    required this.won,
    required this.points,
  });

  factory CallBreakHand.fromMap(Map<String, Object?> map) => CallBreakHand(
    bid: (map['b'] as num?)?.toInt() ?? 0,
    won: (map['w'] as num?)?.toInt() ?? 0,
    points: (map['p'] as num?)?.toInt() ?? 0,
  );

  /// How many tricks they said, and how many they took.
  final int bid;
  final int won;

  /// In tenths, as the score is.
  final int points;

  bool get isMade => won >= bid;

  /// What [bid] with [won] tricks is worth: the bid and a tenth for each trick
  /// over it, or less the bid.
  static int worthOf(int bid, int won) =>
      won >= bid ? 10 * bid + (won - bid) : -10 * bid;

  Map<String, Object?> toMap() => {'b': bid, 'w': won, 'p': points};
}

final class CallBreakSeat implements SeatState {
  const CallBreakSeat({
    required this.seat,
    this.score = 0,
    this.hands = const [],
  });

  @override
  final int seat;

  /// In tenths of a point: 32 is 3.2.
  @override
  final int score;
  final List<CallBreakHand> hands;
}

final class CallBreakState implements GameState {
  const CallBreakState({
    required this.rules,
    required this.seats,
    required this.first,
    required this.counts,
    this.turn,
    this.hand = 1,
    this.bids = const [null, null, null, null],
    int? lead,
    this.trick = const [],
    this.won = const [0, 0, 0, 0],
    this.seen = const [],
    this.held = HeldCards.none,
  }) : lead = lead ?? first;

  static const players = Trick.players;
  static const handSize = 13;

  /// Spades are always the trumps.
  static const trumps = CardSuit.spades;
  static const leastBid = 1;
  static const mostBid = 13;

  final CallBreakRules rules;
  @override
  final List<CallBreakSeat> seats;
  @override
  final int? turn;

  /// Which hand of the game this is, from 1.
  final int hand;

  /// Who bids first and leads the first trick.
  final int first;

  /// What everyone said, by seat. Null until they did.
  final List<int?> bids;
  final int lead;
  final List<PlayingCard> trick;
  final List<int> counts;

  /// The tricks everyone took in this hand.
  final List<int> won;

  /// The cards of this hand's tricks that are over, in order.
  final List<PlayingCard> seen;
  final HeldCards held;

  bool get isBidding => bids.contains(null);

  CallBreakSeat? at(int? seat) =>
      seats.where((one) => one.seat == seat).firstOrNull;

  List<PlayingCard>? handOf(int? seat) => held.hands[seat];

  /// What the player on turn may play. Null when their cards aren't known.
  List<PlayingCard>? get allowed => isBidding || turn == null
      ? null
      : switch (handOf(turn)) {
          null => null,
          final hand => Trick(trick).allowed(hand, trumps, mustWin: true),
        };

  @override
  Map<int, int>? get places => turn == null ? placesByScore(seats) : null;
}

/// Bids as they are stored: null for who hasn't said one.
List<int?> bidsOf(Object? json) {
  final list = json as List? ?? const <Object?>[];
  return [
    for (var seat = 0; seat < CallBreakState.players; seat++)
      seat < list.length ? (list[seat] as num?)?.toInt() : null,
  ];
}

/// Everyone's hand that just ended.
List<CallBreakHand> callBreakHandsOf(Object? json) => [
  for (final hand in json as List? ?? const <Object?>[])
    CallBreakHand.fromMap((hand! as Map).cast()),
];

/// See [countsOf].
List<int> callBreakCounts(Object? json, {int fallback = 0}) =>
    countsOf(json, CallBreakState.players, fallback: fallback);
