import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

List<PlayingCard> _cards(String codes) => [
  for (final code in codes.split(' ')) PlayingCard.of(code),
];

/// The faces of a pack, a card that is chosen, one that can't be played now,
/// and the back. Below them a hand where hearts have to be followed.
Widget playingCardsUseCase(BuildContext context) {
  final hand = _cards('KS 4S JH 5H 4H 2H KC TC 5C 2C QD 6D 4D');
  return OnFelt(
    children: [
      Wrap(
        spacing: Space.x8,
        runSpacing: Space.x8,
        children: [
          for (final card in _cards('AS KS QS JS TS KH QH JH AD 7C'))
            CardView(card, width: 60),
          CardView(PlayingCard.of('2D'), width: 60, edge: CardColors.chosen),
          CardView(PlayingCard.of('9H'), width: 60, isVeiled: true),
          const CardView(null, width: 60),
        ],
      ),
      CardHand(
        cards: hand,
        playable: {
          for (final card in hand)
            if (card.suit == CardSuit.hearts) card,
        },
        raised: {PlayingCard.of('JH')},
        onTap: (_) {},
        labelOf: (card) => card.code,
      ),
    ],
  );
}

/// Three cards of a trick, the best with a golden edge, and the pile of Bluff
/// with the last three cards on top.
Widget cardTablesUseCase(BuildContext context) => OnFelt(
  children: [
    TrickTableView(
      spots: _spotsFor(4),
      trick: [
        for (final (at, card) in _cards('QC AC 4C').indexed)
          (card: card, place: at + 1),
      ],
      best: 2,
    ),
    PileTableView(spots: _spotsFor(5), pile: 12, last: 3),
  ],
);

CardSpots _spotsFor(int players) =>
    CardSpots(const Size(320, 320), players: players, seat: const Size(80, 82));

/// What the player says: trumps, and how many tricks.
Widget choiceKeysUseCase(BuildContext context) => OnFelt(
  children: [
    ChoiceKeys(
      title: 'Choose the rung',
      keys: {
        for (final suit in CardSuit.values)
          suit: (SuitSign(suit, size: 28), suit.name),
      },
      onChosen: (_) {},
    ),
    ChoiceKeys(
      title: 'How many tricks will you take?',
      keys: {
        for (var tricks = 1; tricks <= 13; tricks++)
          tricks: (Text('$tricks'), '$tricks'),
      },
      best: 4,
      onChosen: (_) {},
    ),
  ],
);
