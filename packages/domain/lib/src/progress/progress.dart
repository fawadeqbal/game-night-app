import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_domain/src/progress/lucky_play.dart';

part 'progress.freezed.dart';

/// Coins and gems together: a balance, a price or a reward.
@freezed
abstract class Money with _$Money {
  const factory Money({@Default(0) int coins, @Default(0) int gems}) = _Money;
}

/// How the next challenge swap today is paid for.
enum SwapCost { free, item, gems }

/// Everything the player has earned, as the server counts it.
@freezed
abstract class Progress with _$Progress {
  const factory Progress({
    required Money balance,
    required int xp,
    required int level,

    /// XP into the current level, out of 100.
    required int intoLevel,
    required int streak,
    required int bestStreak,
    required bool claimedToday,

    /// Streak freezes the next claim will use. 0 when none are needed.
    required int freezesNeeded,
    required List<DailyChallenge> challenges,
    required int swapsUsed,
    required SwapCost swapCost,

    /// The free top-up for players who ran low is there to take.
    required bool canTopUp,

    /// Games left with double coins and XP.
    required int boostGames,

    /// What the player owns, as `kind:id`, such as `dice:gold`.
    required Set<String> owned,

    /// Consumables by id, such as `freeze`.
    required Map<String, int> items,

    /// What is worn, by kind: `dice`, `theme`, `frame`, `title`, `sound`.
    required Map<String, String> equipped,

    /// The server's day, which daily rewards and challenges follow.
    required DateTime today,

    /// Day 1 to 7 of the reward waiting. Null once claimed.
    int? nextRewardDay,

    /// Free rolls of the Lucky dice left today.
    @Default(0) int luckyLeft,

    /// A play of the Lucky dice that wasn't cashed in.
    LuckyPlay? lucky,
  }) = _Progress;

  const Progress._();

  /// Swaps of a challenge in a day, and what one costs after the free one.
  static const swapsPerDay = 3;
  static const swapGems = 5;

  int get swapsLeft => (swapsPerDay - swapsUsed).clamp(0, swapsPerDay);

  /// Day 1 to 7 of the daily reward that is on, or was taken last.
  int get rewardDay => nextRewardDay ?? _lastRewardDay;

  int get _lastRewardDay => streak == 0 ? 0 : (streak - 1) % 7 + 1;

  /// Days of this week's seven whose reward was taken.
  int get rewardDaysDone => claimedToday ? _lastRewardDay : rewardDay - 1;

  bool owns(String kind, String id) => owned.contains('$kind:$id');
}

/// One of today's three challenges. The app has the words for each [id].
@freezed
abstract class DailyChallenge with _$DailyChallenge {
  const factory DailyChallenge({
    required String id,
    required int goal,
    required int progress,
    required int xp,
    required int coins,
    required bool done,
  }) = _DailyChallenge;
}

/// What claiming the day gave.
@freezed
abstract class DailyReward with _$DailyReward {
  const factory DailyReward({
    required int day,
    required Money money,
    required int xp,
    required int streak,
    required int freezesUsed,
  }) = _DailyReward;
}

/// One change to the player's coins or gems.
@freezed
abstract class WalletEntry with _$WalletEntry {
  const factory WalletEntry({
    required int id,
    required DateTime at,
    required Money change,
    required Money balance,

    /// Why, such as `daily` or `level:4`.
    required String reason,
  }) = _WalletEntry;
}
