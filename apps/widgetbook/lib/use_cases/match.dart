import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

MatchFace _face(
  String name,
  int seat, {
  Widget? note,
  bool isFirst = false,
  double size = 72,
}) => MatchFace(
  avatar: GameAvatar(
    name: name,
    color: GameAvatar.colors[seat],
    size: size,
    ring: MatchFace.ring,
  ),
  name: name,
  note: note,
  isFirst: isFirst,
);

/// As in the app, it scrolls when the text is large.
Widget _steps(List<Widget> cards) => SingleChildScrollView(
  child: Stack(
    children: [
      const Positioned.fill(child: Felt()),
      Padding(
        padding: const EdgeInsets.all(Space.x16),
        child: Column(spacing: Space.x16, children: cards),
      ),
    ],
  ),
);

/// Looking for someone at a table, and finding them.
Widget matchCardUseCase(BuildContext context) => _steps([
  for (final isFound in [false, true])
    MatchCard(
      colors: LitCard.ranked,
      emblem: const GameIcon(GameIcons.trophy),
      title: 'Skyline Terrace',
      tagline: 'High above the city',
      isFound: isFound,
      isGrand: isFound,
      mine: _face('Ali', 0, note: const LevelChip('Level 24')),
      theirs: isFound
          ? _face('Sara', 1)
          : const MatchFace(
              avatar: SearchingFace(size: 72),
              name: 'Searching…',
              isWaiting: true,
            ),
      prize: const MatchPrize(
        art: CoinPile(tier: 3),
        label: 'Prize',
        prize: Text('10K'),
        note: Text('Entry 5K each · Ranked'),
      ),
      status: Text(isFound ? 'Opponent found!' : 'Looking for a player'),
      place: 'Double six dice',
    ),
]);

/// The last look before the board, for two and for four.
Widget readyCardUseCase(BuildContext context) => _steps([
  for (final (names, headline) in const [
    (['You', 'Sara'], 'Get ready!'),
    (['You', 'Sara', 'Omar', 'Zara'], 'Rematch!'),
  ])
    ReadyCard(
      colors: names.length == 2 ? LitCard.ranked : LitCard.friendly,
      art: const GameIcon(GameIcons.trophy, size: 44),
      game: 'Double six dice',
      kind: const Text('Friendly game'),
      players: [
        for (final (seat, name) in names.indexed)
          _face(
            name,
            seat,
            isFirst: seat == 1,
            size: names.length == 2 ? 72 : 54,
          ),
      ],
      headline: headline,
      starts: 'Sara goes first',
      progress: const AlwaysStoppedAnimation(.4),
    ),
]);

/// Everyone's entry on its way into the pot, for two and for four.
Widget potCardUseCase(BuildContext context) => _steps([
  for (final names in const [
    ['You', 'Sara'],
    ['You', 'Sara', 'Omar', 'Zara'],
  ])
    PotCard(
      colors: LitCard.ranked,
      title: 'Skyline Terrace',
      tier: 3,
      pot: 5000 * names.length,
      entry: 5000,
      players: [
        for (final (seat, name) in names.indexed)
          _face(name, seat, size: names.length == 2 ? 72 : 54),
      ],
      potLabel: 'in the pot',
      winnerLabel: 'Winner takes',
      progress: const AlwaysStoppedAnimation(.36),
      time: const Duration(milliseconds: 3000),
    ),
  const Center(child: PotPill(coins: 10000, label: 'Pot')),
]);
