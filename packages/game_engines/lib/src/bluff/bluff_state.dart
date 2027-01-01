import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/cards/held_cards.dart';
import 'package:gn_game_engines/src/cards/playing_card.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// What everyone saw a player do in a game of Bluff.
final class BluffTally {
  const BluffTally({
    this.plays = 0,
    this.calls = 0,
    this.right = 0,
    this.caught = 0,
  });

  factory BluffTally.read(Map<String, Object?> state) {
    final map = switch (state['results']) {
      [final Map<Object?, Object?> line, ...] => line,
      _ => const <Object?, Object?>{},
    };
    int number(String key) => (map[key] as num?)?.toInt() ?? 0;
    return BluffTally(
      plays: number('p'),
      calls: number('c'),
      right: number('r'),
      caught: number('x'),
    );
  }

  /// How often they put cards down.
  final int plays;

  /// How often they called someone's bluff, and were right.
  final int calls;
  final int right;

  /// How often their own was found out.
  final int caught;

  BluffTally plus({
    int plays = 0,
    int calls = 0,
    int right = 0,
    int caught = 0,
  }) => BluffTally(
    plays: this.plays + plays,
    calls: this.calls + calls,
    right: this.right + right,
    caught: this.caught + caught,
  );

  Map<String, Object?> toMap() => {
    'p': plays,
    'c': calls,
    'r': right,
    'x': caught,
  };
}

final class BluffSeat implements SeatState {
  const BluffSeat({
    required this.seat,
    required this.cards,
    this.tally = const BluffTally(),
  });

  @override
  final int seat;

  /// How many cards they hold.
  final int cards;
  final BluffTally tally;

  /// The same as [cards], so here less is better.
  @override
  int get score => cards;
}

/// A game of Bluff. In a round everyone puts cards face down and says they are
/// all of one rank.
final class BluffState implements GameState {
  const BluffState({
    required this.rules,
    required this.seats,
    this.turn,
    this.rank,
    this.by,
    this.last = 0,
    this.pile = 0,
    this.passes = 0,
    this.held = HeldCards.none,
  });

  static const leastPlayers = 3;
  static const mostPlayers = 6;

  /// There are only four of a rank.
  static const mostAtOnce = 4;

  final BluffRules rules;

  /// Without those who left.
  @override
  final List<BluffSeat> seats;
  @override
  final int? turn;

  /// What this round is about, 2 to 14. Null until someone starts it.
  final int? rank;

  /// Who put cards down last, and how many. Null at the start of a round.
  final int? by;
  final int last;

  /// Everything in the middle.
  final int pile;

  /// How many passed since [by] played.
  final int passes;
  final HeldCards held;

  /// What everyone gets: as many each as there are, and the cards left over
  /// to the first ones from [lead] on.
  static List<int> dealOf(int players, int lead) => [
    for (var seat = 0; seat < players; seat++)
      PlayingCard.pack.length ~/ players +
          ((seat - lead) % players < PlayingCard.pack.length % players ? 1 : 0),
  ];

  BluffSeat? at(int? seat) =>
      seats.where((one) => one.seat == seat).firstOrNull;

  List<PlayingCard>? handOf(int? seat) => held.hands[seat];

  /// Who goes after [seat].
  int after(int seat) =>
      seats.where((one) => one.seat > seat).firstOrNull?.seat ??
      seats.first.seat;

  /// Someone put down their last cards. Nobody plays on them: the others call
  /// the bluff, or let them win.
  bool get isLastChance => by != null && at(by)?.cards == 0;

  bool mayPlay(int seat) => turn == seat && !isLastChance;
  bool mayPass(int seat) => turn == seat && by != null;

  /// Anyone may call a bluff until someone else plays, whoever's turn it is.
  bool mayCall(int seat) =>
      turn != null && by != null && by != seat && at(seat) != null;

  @override
  Map<int, int>? get places => turn == null
      ? {
          for (final one in seats)
            one.seat:
                1 + seats.where((other) => other.cards < one.cards).length,
        }
      : null;
}
