import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// How a game can end.
enum ResultCase { win, teamWin, tie, place, loss, watched }

PodiumPlayer _player(
  int place,
  int seat,
  String name,
  String score, {
  bool me = false,
}) => PodiumPlayer(
  name: name,
  color: GameAvatar.colors[seat],
  place: place,
  placeLabel: const ['1st', '2nd', '3rd', '4th'][place - 1],
  score: score,
  unit: 'points',
  me: me,
);

PodiumPlayer _team(
  int place,
  int seat,
  String first,
  String second,
  String score, {
  bool me = false,
}) => PodiumPlayer(
  name: first,
  color: GameAvatar.colors[seat],
  partner: PlayerFace(name: second, color: GameAvatar.colors[seat + 2]),
  teamName: '$first & $second',
  place: place,
  placeLabel: const ['1st', '2nd'][place - 1],
  score: score,
  unit: 'points',
  me: me,
);

/// The end of a game in one [result], as any game shows it.
Widget resultsUseCase(BuildContext context, ResultCase result) {
  final (tone, headline, subline) = switch (result) {
    ResultCase.win => (ResultTone.win, 'Victory!', 'Top score of 48.'),
    ResultCase.teamWin => (
      ResultTone.win,
      'Victory!',
      'You and Omar won 8 to 5.',
    ),
    ResultCase.tie => (ResultTone.tie, 'Draw!', 'Level on 48 points.'),
    ResultCase.place => (ResultTone.lose, '2nd place', 'Sara won with 48.'),
    ResultCase.loss => (ResultTone.lose, 'Defeat', 'Sara won with 48.'),
    ResultCase.watched => (ResultTone.watch, 'Sara wins!', 'Top score of 48.'),
  };
  final players = switch (result) {
    ResultCase.win => [
      _player(1, 0, 'Fawad', '48', me: true),
      _player(2, 1, 'Sara', '36'),
      _player(3, 2, 'Omar', '30'),
      _player(4, 3, 'Zain', '21'),
    ],
    ResultCase.teamWin => [
      _team(1, 0, 'Fawad', 'Omar', '8', me: true),
      _team(2, 1, 'Sara', 'Zain', '5'),
    ],
    ResultCase.tie => [
      _player(1, 0, 'Fawad', '48', me: true),
      _player(1, 1, 'Sara', '48'),
    ],
    ResultCase.place => [
      _player(1, 1, 'Sara', '48'),
      _player(2, 0, 'Fawad', '36', me: true),
      _player(3, 2, 'Omar', '30'),
    ],
    ResultCase.loss || ResultCase.watched => [
      _player(1, 1, 'Sara', '48'),
      _player(2, 0, 'Fawad', '36', me: result == ResultCase.loss),
    ],
  };
  return ResultScaffold(
    key: ValueKey(result),
    title: 'Room',
    onBack: () {},
    hero: ResultHero(
      enter: true,
      tone: tone,
      headline: headline,
      subline: subline,
      gameName: result == ResultCase.teamWin ? 'Carrom' : 'Double Six',
      gameArt: const DiceIcon(size: 30, color: GameColors.onFelt),
      place: 'Friday night',
      tag: ResultTag(
        label: 'Ranked',
        gold: tone == ResultTone.win,
        icon: const Icon(Icons.star),
      ),
      players: players,
      chips: const [ResultChip(label: '12 min', icon: Icon(Icons.schedule))],
    ),
    rewards: switch (result) {
      ResultCase.watched => null,
      ResultCase.tie => const RewardsCard.loading(title: 'Rewards'),
      ResultCase.win || ResultCase.teamWin => const RewardsCard(
        title: 'Rewards',
        tiles: [
          RewardTile.count(
            kind: RewardKind.coins,
            icon: CoinIcon(size: 26),
            amount: 200,
            label: 'coins',
          ),
          RewardTile.count(
            kind: RewardKind.gems,
            icon: GemIcon(size: 26),
            amount: 5,
            label: 'gems',
          ),
          LevelTile(level: 'Lv 8', to: .1, label: 'Level up!', levelUp: true),
        ],
        lines: [Text('Challenge done: win a game')],
      ),
      ResultCase.place || ResultCase.loss => const RewardsCard(
        title: 'Rewards',
        tiles: [
          RewardTile.count(
            kind: RewardKind.rankedLoss,
            amount: -12,
            label: 'ranked · 340 total',
          ),
          LevelTile(level: 'Lv 7', from: .2, to: .6, label: '60% to Lv 8'),
        ],
      ),
    },
    dock: ActionDock(
      child: DockButton(label: 'Rematch', onPressed: () {}),
    ),
    children: [
      ResultRowsCard(
        title: 'How everyone played',
        rows: [
          ResultRow(
            place: '1',
            name: 'Sara',
            color: GameAvatar.colors[1],
            note: '12 rolls · 1 cancelled',
            score: '48',
            winner: true,
          ),
          ResultRow(
            place: '2',
            name: 'Fawad',
            color: GameAvatar.colors[0],
            tag: 'you',
            note: '11 rolls · 3 cancelled',
            score: '36',
            me: true,
          ),
        ],
      ),
    ],
  );
}
