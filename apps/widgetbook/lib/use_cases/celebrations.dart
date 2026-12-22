import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// What there is to celebrate.
enum MomentCase { champion, team, runnerUp, levelUp, pot }

PlayerFace _winner(String name, int seat) =>
    PlayerFace(name: name, color: GameAvatar.colors[seat]);

RewardTile _coins(int amount) => RewardTile.count(
  kind: RewardKind.coins,
  icon: const CoinIcon(size: 26),
  amount: amount,
  label: 'coins',
);

const _gems = RewardTile.count(
  kind: RewardKind.gems,
  icon: GemIcon(size: 26),
  amount: 25,
  label: 'gems',
);

const _title = RewardTile(
  kind: RewardKind.title,
  icon: CustomPaint(size: Size(31, 22), painter: CrownPainter()),
  value: 'Champion',
  label: 'title',
);

/// A big moment, as every game and tournament shows it.
Widget celebrationUseCase(BuildContext context, MomentCase moment) =>
    switch (moment) {
      MomentCase.champion => CelebrationMoment(
        key: ValueKey(moment),
        headline: 'Champion!',
        art: TrophyArt(winners: [_winner('Fawad', 0)]),
        title: 'Friday Cup',
        subline: 'You beat Sara 3 to 1 in the final',
        rewards: [_coins(12500), _gems, _title],
        balance: 4200,
        action: 'Collect',
        onAction: () {},
        shareLabel: 'Share your win',
        onShare: () {},
      ),
      MomentCase.team => CelebrationMoment(
        key: ValueKey(moment),
        headline: 'Champions!',
        art: TrophyArt(winners: [_winner('Fawad', 0), _winner('Omar', 2)]),
        title: 'Carrom Doubles Cup',
        subline: 'You and Omar beat Sara and Zain 25 to 18 in the final',
        rewards: [_coins(5000), _gems],
        action: 'Collect',
        onAction: () {},
        busyLabel: 'Collecting…',
        shareLabel: 'Share your win',
        onShare: () {},
      ),
      MomentCase.runnerUp => CelebrationMoment(
        key: ValueKey(moment),
        headline: 'Runner-up!',
        art: TrophyArt(winners: [_winner('Fawad', 0)], isSilver: true),
        title: 'Friday Cup',
        subline: 'Sara won the final 3 to 1',
        rewards: [_coins(3000)],
        action: 'Collect',
        onAction: () {},
        hasConfetti: false,
      ),
      MomentCase.pot => CelebrationMoment(
        key: ValueKey(moment),
        headline: 'You won the pot!',
        art: const MomentGlow(child: CoinPile(tier: 3, width: 150)),
        winnings: 10000,
        title: 'Every coin is yours',
        balance: 12480,
        action: 'Collect',
        onAction: () {},
      ),
      MomentCase.levelUp => CelebrationMoment(
        key: ValueKey(moment),
        headline: 'Level up!',
        art: const LevelArt('12'),
        title: "You're level 12",
        rewards: [_coins(500), _gems],
        action: 'Collect',
        onAction: () {},
      ),
    };

/// Who is in for another game, where the pot went, and the quiet buttons of
/// the results.
Widget afterGameUseCase(BuildContext context) {
  RematchFace face(int seat, String name, {required bool isIn}) => RematchFace(
    avatar: GameAvatar(
      name: name,
      color: GameAvatar.colors[seat],
      size: RematchFace.avatarSize,
    ),
    name: name,
    isIn: isIn,
    label: isIn ? '$name is in' : "$name hasn't answered yet",
  );
  return PageBackdrop(
    child: Padding(
      padding: const EdgeInsets.all(Space.x16),
      child: Column(
        spacing: Space.x14,
        children: [
          GameCard(
            child: Center(
              child: RematchRoster([
                face(0, 'You', isIn: true),
                face(1, 'Sara', isIn: true),
                face(2, 'Omar', isIn: false),
              ]),
            ),
          ),
          const PotNote(coins: 2000, label: 'You won the pot', isMine: true),
          const PotNote(coins: 2000, label: 'Sara won the pot'),
          Wrap(
            spacing: Space.x10,
            runSpacing: Space.x10,
            children: [
              FeltPill(
                label: 'Scorecard',
                icon: const GameIcon(GameIcons.resultCard),
                onPressed: () {},
              ),
              FeltPill(
                label: 'Share',
                icon: const GameIcon(GameIcons.resultShare),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
