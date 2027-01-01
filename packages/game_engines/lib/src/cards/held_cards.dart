import 'dart:math';

import 'package:gn_game_engines/src/cards/playing_card.dart';

/// The cards this phone knows of that lie face down for others.
///
/// Online that is only what this player holds: the server keeps the rest to
/// itself. A phone that is the referee knows all of them, and what is still to
/// be dealt.
final class HeldCards {
  const HeldCards({
    this.hands = const {},
    this.rest = const [],
    this.pile = const [],
    this.seed,
  });

  /// As it is in a room's state, under [key]. Nothing for someone who only
  /// watches.
  factory HeldCards.read(Map<String, Object?> state) {
    final map = (state[key] as Map?)?.cast<String, Object?>();
    if (map == null) return none;
    return HeldCards(
      hands: {
        for (final MapEntry(:key, :value)
            in (map['h'] as Map? ?? const <String, Object?>{}).entries)
          int.parse(key as String): PlayingCard.listOf(value),
      },
      rest: PlayingCard.listOf(map['rest']),
      pile: PlayingCard.listOf(map['pile']),
      seed: (map['seed'] as num?)?.toInt(),
    );
  }

  static const key = 'own';
  static const none = HeldCards();

  /// By seat.
  final Map<int, List<PlayingCard>> hands;

  /// Not dealt yet, the next one first.
  final List<PlayingCard> rest;

  /// Played face down, the last one at the end.
  final List<PlayingCard> pile;

  /// What the next deal is shuffled by. Only the referee has one.
  final int? seed;

  bool get isReferee => seed != null;

  Map<String, Object?> toMap() => {
    'h': {
      for (final MapEntry(:key, :value) in hands.entries)
        '$key': PlayingCard.codesOf(value),
    },
    if (rest.isNotEmpty) 'rest': PlayingCard.codesOf(rest),
    if (pile.isNotEmpty) 'pile': PlayingCard.codesOf(pile),
    if (seed != null) 'seed': seed,
  };

  static const _seeds = 1 << 31;

  /// What the first deal of a game is shuffled by.
  static HeldCards seeded(Random random) =>
      HeldCards(seed: random.nextInt(_seeds));

  /// A new deal: [counts] cards to each seat, the rest in [rest]. Nothing is
  /// dealt by a phone that isn't the referee.
  HeldCards dealt(List<int> counts) {
    final seed = this.seed;
    if (seed == null) return none;
    final random = Random(seed);
    final cards = [...PlayingCard.pack]..shuffle(random);
    var at = 0;
    return HeldCards(
      hands: {
        for (final (seat, count) in counts.indexed)
          seat: cards.sublist(at, at += count),
      },
      rest: cards.sublist(at),
      seed: random.nextInt(_seeds),
    );
  }

  /// [rest] as well, [each] to every seat.
  HeldCards dealtRest(int each) => !isReferee
      ? this
      : copyWith(
          hands: {
            for (final MapEntry(key: seat, :value) in hands.entries)
              seat: [...value, ...rest.skip(seat * each).take(each)],
          },
          rest: const [],
        );

  /// Without [cards] in the hand of [seat], where it is known.
  HeldCards without(int seat, Iterable<PlayingCard> cards) =>
      switch (hands[seat]) {
        null => this,
        final hand => copyWith(
          hands: {
            ...hands,
            seat: [
              for (final card in hand)
                if (!cards.contains(card)) card,
            ],
          },
        ),
      };

  HeldCards copyWith({
    Map<int, List<PlayingCard>>? hands,
    List<PlayingCard>? rest,
    List<PlayingCard>? pile,
  }) => HeldCards(
    hands: hands ?? this.hands,
    rest: rest ?? this.rest,
    pile: pile ?? this.pile,
    seed: seed,
  );
}
