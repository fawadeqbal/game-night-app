/// The four suits, by the letter they are stored with.
enum CardSuit {
  spades('S'),
  hearts('H'),
  clubs('C'),
  diamonds('D');

  const CardSuit(this.code);

  final String code;

  bool get isRed => this == hearts || this == diamonds;

  static CardSuit? of(Object? code) =>
      values.where((suit) => suit.code == code).firstOrNull;
}

/// A card of a pack of 52. The ace is the highest.
final class PlayingCard {
  const PlayingCard(this.rank, this.suit);

  /// From two characters, such as "TH" for the ten of hearts.
  factory PlayingCard.of(String code) =>
      PlayingCard(ranks.indexOf(code[0]) + lowest, CardSuit.of(code[1])!);

  /// From the lowest to the highest.
  static const ranks = '23456789TJQKA';
  static const lowest = 2;
  static const ace = 14;

  static final List<PlayingCard> pack = List.unmodifiable([
    for (final suit in CardSuit.values)
      for (var rank = lowest; rank <= ace; rank++) PlayingCard(rank, suit),
  ]);

  /// 2 to 10, then 11 for the jack up to 14 for the ace.
  final int rank;
  final CardSuit suit;

  /// The rank as it is stored: one character.
  String get rankCode => ranks[rank - lowest];
  String get code => '$rankCode${suit.code}';

  /// [cards] as a player holds them: by suit, black and red in turns, and the
  /// highest first.
  static List<PlayingCard> sorted(Iterable<PlayingCard> cards) =>
      [...cards]..sort((a, b) {
        final bySuit = _places[a.suit]! - _places[b.suit]!;
        return bySuit != 0 ? bySuit : b.rank - a.rank;
      });

  /// The same by rank, for a game where the suits say nothing.
  static List<PlayingCard> sortedByRank(Iterable<PlayingCard> cards) =>
      [...cards]..sort((a, b) {
        final byRank = b.rank - a.rank;
        return byRank != 0 ? byRank : _places[a.suit]! - _places[b.suit]!;
      });

  static const _places = {
    CardSuit.spades: 0,
    CardSuit.hearts: 1,
    CardSuit.clubs: 2,
    CardSuit.diamonds: 3,
  };

  static List<PlayingCard> listOf(Object? json) => [
    for (final code in json as List? ?? const <Object?>[])
      PlayingCard.of(code! as String),
  ];

  static List<String> codesOf(Iterable<PlayingCard> cards) => [
    for (final card in cards) card.code,
  ];

  @override
  bool operator ==(Object other) =>
      other is PlayingCard && other.rank == rank && other.suit == suit;

  @override
  int get hashCode => rank * 4 + suit.index;

  @override
  String toString() => code;
}
