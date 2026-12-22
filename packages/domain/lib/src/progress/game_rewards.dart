import 'package:gn_domain/src/progress/progress.dart';
import 'package:gn_domain/src/social/notifications.dart';

/// What one game paid: the difference it made to everything the player has.
final class GameRewards {
  const GameRewards({
    required this.earned,
    required this.level,
    required this.intoLevel,
    required this.intoLevelBefore,
    this.isLevelUp = false,
    this.isBoosted = false,
    this.challengesDone = const [],
    this.newInStash = 0,
    this.activitiesReady = 0,
  });

  /// [before] is from during the game, once a table's entry was paid.
  factory GameRewards.between(
    Progress before,
    Progress after, {
    WaitingCounts? waitingBefore,
    WaitingCounts? waitingAfter,
  }) {
    int gain(int before, int after) => after > before ? after - before : 0;
    final isLevelUp = after.level > before.level;
    return GameRewards(
      earned: Money(
        coins: gain(before.balance.coins, after.balance.coins),
        gems: gain(before.balance.gems, after.balance.gems),
      ),
      level: after.level,
      intoLevel: after.intoLevel,
      intoLevelBefore: isLevelUp ? 0 : before.intoLevel,
      isLevelUp: isLevelUp,
      isBoosted: before.boostGames > after.boostGames,
      challengesDone: [
        for (final challenge in after.challenges)
          if (challenge.done &&
              !before.challenges.any((c) => c.id == challenge.id && c.done))
            challenge,
      ],
      newInStash: waitingBefore == null || waitingAfter == null
          ? 0
          : gain(waitingBefore.stash, waitingAfter.stash),
      activitiesReady: waitingAfter?.activities ?? 0,
    );
  }

  final Money earned;
  final int level;

  /// XP into the level, out of 100, now and before.
  final int intoLevel;
  final int intoLevelBefore;
  final bool isLevelUp;

  /// A coin boost doubled it.
  final bool isBoosted;
  final List<DailyChallenge> challengesDone;
  final int newInStash;

  /// All that can be claimed, also from before.
  final int activitiesReady;
}
