import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';

extension TierLooks on RankTier {
  TierLook get look => switch (this) {
    RankTier.bronze => TierLook.bronze,
    RankTier.silver => TierLook.silver,
    RankTier.gold => TierLook.gold,
    RankTier.diamond => TierLook.diamond,
  };
}

extension SeasonWords on AppLocalizations {
  String tierName(RankTier tier) => switch (tier) {
    RankTier.bronze => tierBronze,
    RankTier.silver => tierSilver,
    RankTier.gold => tierGold,
    RankTier.diamond => tierDiamond,
  };

  /// Such as "December 2026".
  String seasonName(SeasonMonth season) =>
      DateFormat.yMMMM(localeName).format(season.firstDay);

  /// Such as "December".
  String seasonMonthName(SeasonMonth season) =>
      DateFormat.MMMM(localeName).format(season.firstDay);

  /// Such as "Dec", or "Dec 25" when it isn't in [year].
  String seasonShortName(SeasonMonth season, {required int year}) => DateFormat(
    season.year == year ? 'MMM' : 'MMM yy',
    localeName,
  ).format(season.firstDay);

  /// Until a season ends.
  String seasonLeft(Duration left) {
    final time = left.isNegative ? Duration.zero : left;
    final hours = time.inHours % Duration.hoursPerDay;
    final minutes = time.inMinutes % Duration.minutesPerHour;
    return switch (time.inDays) {
      > 1 => seasonDaysLeft('${time.inDays}'),
      1 => seasonDayLeft('$hours'),
      _ when hours > 0 => seasonHoursLeft('$hours', '$minutes'),
      _ => seasonMinutesLeft('$minutes'),
    };
  }

  /// Points, and the place once there is one.
  String standingOf(RankedSeason ranked) => ranked.place == null
      ? rankedPoints('${ranked.points}')
      : rankedStanding(
          '${ranked.place}',
          '${ranked.players}',
          '${ranked.points}',
        );

  /// What a season pays, for a [CoinText].
  String seasonReward(Money reward) => _amounts(
    reward,
    coins: CoinText.amount(reward.coins),
    gems: CoinText.gems(reward.gems),
  );

  /// [seasonReward] to read out.
  String spokenReward(Money reward) => _amounts(
    reward,
    coins: '${reward.coins} $rewardCoins',
    gems: '${reward.gems} $rewardGems',
  );

  String _amounts(Money reward, {required String coins, required String gems}) {
    final amounts = [if (reward.coins > 0) coins, if (reward.gems > 0) gems];
    return amounts.isEmpty ? rewardBadge : amounts.join(' + ');
  }
}
