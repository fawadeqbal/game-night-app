import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

PodiumPlayer _player(int seat, String name, String score, {bool me = false}) =>
    PodiumPlayer(
      name: name,
      color: GameAvatar.colors[seat],
      place: seat + 1,
      placeLabel: const ['1st', '2nd', '3rd', '4th'][seat],
      score: score,
      unit: 'points',
      me: me,
    );

/// The results screen's pieces for one [tone].
Widget resultsUseCase(BuildContext context, ResultTone tone) => PageBackdrop(
  child: SingleChildScrollView(
    padding: const EdgeInsets.all(Space.x12),
    child: Column(
      spacing: Space.x14,
      children: [
        ResultHero(
          key: ValueKey(tone),
          enter: true,
          tone: tone,
          headline: switch (tone) {
            ResultTone.win => 'Victory!',
            ResultTone.tie => 'Draw!',
            ResultTone.lose => 'Defeat',
            ResultTone.watch => 'Sara wins!',
          },
          subline: 'Top score of 48.',
          gameName: 'Double Six',
          gameArt: const DiceIcon(size: 30, color: GameColors.onFelt),
          place: 'Friday night',
          tag: ResultTag(
            label: 'Ranked',
            gold: tone == ResultTone.win,
            icon: const Icon(Icons.star),
          ),
          players: [
            _player(0, 'Sara', '48'),
            _player(1, 'Fawad', '36', me: true),
            _player(2, 'Omar', '30'),
            _player(3, 'Zain', '21'),
          ],
          chips: const [
            ResultChip(label: '12 min', icon: Icon(Icons.schedule)),
          ],
        ),
        const RewardsCard(
          title: 'Rewards',
          tiles: [
            RewardTile(
              kind: RewardKind.coins,
              icon: CoinIcon(size: 26),
              value: '+200',
              label: 'coins',
            ),
            RewardTile(
              kind: RewardKind.gems,
              icon: GemIcon(size: 26),
              value: '+5',
              label: 'gems',
            ),
            LevelTile(level: 'Lv 7', from: .2, to: .6, label: '60% to Lv 8'),
          ],
          lines: [Text('Challenge done: win a game')],
        ),
        const RewardsCard.loading(title: 'Rewards'),
        ResultRowsCard(
          title: 'How everyone played',
          rows: [
            ResultRow(
              place: '1',
              name: 'Sara',
              color: GameAvatar.colors[0],
              note: '12 rolls · 1 cancelled',
              score: '48',
              winner: true,
            ),
            ResultRow(
              place: '2',
              name: 'Fawad',
              color: GameAvatar.colors[1],
              tag: 'you',
              note: '11 rolls · 3 cancelled',
              score: '36',
              me: true,
            ),
          ],
        ),
      ],
    ),
  ),
);
