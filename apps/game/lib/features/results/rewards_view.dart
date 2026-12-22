import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/features/results/rewards_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What the game in a room paid, once the server has counted.
class RewardsView extends ConsumerWidget {
  const RewardsView(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return switch (ref.watch(rewardsProvider(code))) {
      AsyncLoading() => RewardsCard.loading(title: words.rewards),
      AsyncData(:final value?) => _Rewards(value),
      _ => const SizedBox.shrink(),
    };
  }
}

class _Rewards extends StatelessWidget {
  const _Rewards(this.rewards);

  final GameRewards rewards;

  static const double _icon = 26;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final GameRewards(:earned, :level, :intoLevel, :isLevelUp) = rewards;
    return RewardsCard(
      title: words.rewards,
      tiles: [
        if (earned.coins > 0)
          RewardTile.count(
            kind: RewardKind.coins,
            icon: const CoinIcon(size: _icon),
            amount: earned.coins,
            label: rewards.isBoosted
                ? words.rewardCoinsBoosted
                : words.rewardCoins,
          ),
        if (earned.gems > 0)
          RewardTile.count(
            kind: RewardKind.gems,
            icon: const GemIcon(size: _icon),
            amount: earned.gems,
            label: words.rewardGems,
          ),
        LevelTile(
          level: words.levelShort(level),
          from: rewards.intoLevelBefore / 100,
          to: intoLevel / 100,
          label: isLevelUp
              ? words.levelUp
              : words.levelToNext('${level + 1}', '$intoLevel'),
          levelUp: isLevelUp,
        ),
      ],
      lines: [
        for (final challenge in rewards.challengesDone)
          if (words.challengeName(challenge.id) case final name?)
            Text(words.challengeDone(name, '${challenge.xp}')),
        if (rewards.newInStash > 0)
          _Link(
            words.stashNew(rewards.newInStash),
            onTap: () => navigation.open(AppScreen.stash.path),
          ),
        if (rewards.activitiesReady > 0)
          _Link(
            words.activitiesReady(rewards.activitiesReady),
            onTap: () => navigation.open(AppScreen.activities.path),
          ),
      ],
    );
  }
}

class _Link extends StatelessWidget {
  const _Link(this.text, {required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    label: text,
    onTap: onTap,
    builder: (context, {required pressed}) {
      final ink = GameColors.of(context).accentText;
      return Container(
        constraints: const BoxConstraints(minHeight: HitTarget.button),
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          text,
          style: TextStyle(
            color: ink,
            decoration: TextDecoration.underline,
            decorationColor: ink,
          ),
        ),
      );
    },
  );
}
