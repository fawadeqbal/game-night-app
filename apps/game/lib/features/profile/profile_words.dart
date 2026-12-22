import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:gn_domain/gn_domain.dart';

/// Some of a player's tournaments, for the list behind a number.
enum PastCups { won, finals, reached, semifinals, all }

extension CupsOf on TournamentRecord {
  List<PastTournament> of(PastCups which) => switch (which) {
    PastCups.won => won,
    PastCups.finals => finals,
    PastCups.reached => [
      ...won,
      ...finals,
    ]..sort((a, b) => (b.at ?? DateTime(0)).compareTo(a.at ?? DateTime(0))),
    PastCups.semifinals => semifinals,
    PastCups.all => all,
  };
}

extension BadgeWords on AppLocalizations {
  (String emoji, String name, String description) badge(Badge badge) =>
      switch (badge) {
        Badge.champion => ('🏆', badgeChampion, badgeChampionNote),
        Badge.finalist => ('🥈', badgeFinalist, badgeFinalistNote),
        Badge.firstWin => ('🎲', badgeFirstWin, badgeFirstWinNote),
        Badge.hatTrick => ('🔥', badgeHatTrick, badgeHatTrickNote),
        Badge.tenWins => ('⭐', badgeTenWins, badgeTenWinsNote),
        Badge.royalty => ('👑', badgeRoyalty, badgeRoyaltyNote),
        Badge.regular => ('🎮', badgeRegular, badgeRegularNote),
        Badge.veteran => ('💯', badgeVeteran, badgeVeteranNote),
        Badge.highRoller => ('🎰', badgeHighRoller, badgeHighRollerNote),
        Badge.dangerous => ('⚡', badgeDangerous, badgeDangerousNote),
        Badge.chainMaster => ('🌋', badgeChainMaster, badgeChainMasterNote),
        Badge.soClose => ('💥', badgeSoClose, badgeSoCloseNote),
        Badge.ladderClimber => ('🪜', badgeClimber, badgeClimberNote),
      };

  /// How far [count] is, never past the goal.
  String badgeProgress(Badge badge, int count) =>
      badgeOf('${count > badge.goal ? badge.goal : count}', '${badge.goal}');

  String pastGames(PastGames which) => switch (which) {
    PastGames.all => gamesAll,
    PastGames.wins => statWins,
    PastGames.streak => recordStreak,
    PastGames.high => gamesHigh,
    PastGames.longChains => gamesLongChains,
    PastGames.chains => gamesChains,
    PastGames.cancelled => gamesCancelled,
    PastGames.snakesWins => gamesSnakesWins,
  };

  String pastCups(PastCups which) => switch (which) {
    PastCups.won => pastCupsWon,
    PastCups.finals => pastCupsFinals,
    PastCups.reached => pastCupsReached,
    PastCups.semifinals => trophySemis,
    PastCups.all => pastCupsPlayed,
  };

  /// How one of [player]'s tournaments went.
  (String emoji, String detail) pastCup(
    PastTournament cup,
    PlayerProfile player,
  ) {
    final isWon = player.tournaments.won.any((won) => won.id == cup.id);
    final outIn = cup.wentOutIn;
    final (emoji, how) = switch (outIn?.roundsLeft) {
      _ when isWon => ('🏆', cupChampion),
      _ when player.tournaments.finals.any((lost) => lost.id == cup.id) => (
        '🥈',
        switch (cup.champion) {
          final champion? => cupRunnerUpTo(champion),
          null => cupRunnerUp,
        },
      ),
      1 => ('🥉', cupOutIn(stage(outIn!))),
      _? => ('🎲', cupOutIn(stage(outIn!))),
      _ when cup.isRunning => ('🎯', cupStillPlaying),
      _ => ('🎲', cupPlayedIt),
    };
    return (
      emoji,
      [
        how,
        playersCount(cup.players),
        if (cup.at case final at?) dateOf(at),
      ].join(' · '),
    );
  }

  /// "#2" for the richest three, then "Top 8%".
  String wealthRank(PlayerStanding standing) {
    final PlayerStanding(:place, :players, :balance) = standing;
    if (balance.coins == 0 || place == 0 || players == 0) return '–';
    if (place <= 3) return '#$place';
    final share = place / players * 100;
    return rankTop(
      share < 1 ? '${(share * 10).ceil() / 10}' : '${share.ceil()}',
    );
  }
}
