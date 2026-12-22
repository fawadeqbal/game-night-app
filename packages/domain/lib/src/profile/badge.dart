import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/history/game_record.dart';
import 'package:gn_domain/src/profile/profile.dart';

/// What a player can be proud of. Each counts something of their profile and
/// is theirs once it gets to [goal].
enum Badge {
  champion(1),
  finalist(1),
  firstWin(1, PastGames.wins),
  hatTrick(3, PastGames.streak),
  tenWins(10, PastGames.wins),
  royalty(50, PastGames.wins),
  regular(25, PastGames.all),
  veteran(100, PastGames.all),
  highRoller(30, PastGames.high),
  dangerous(3, PastGames.longChains),
  chainMaster(10, PastGames.chains),
  soClose(1, PastGames.cancelled),
  ladderClimber(1, PastGames.snakesWins);

  const Badge(this.goal, [this.games]);

  final int goal;

  /// The games that count for it. Null when tournaments do.
  final PastGames? games;

  int countOf(PlayerProfile player) => switch (this) {
    champion => player.tournaments.won.length,
    finalist =>
      player.tournaments.won.length + player.tournaments.finals.length,
    firstWin || tenWins || royalty => player.withOthers.wins,
    hatTrick => player.winStreak,
    regular || veteran => player.withOthers.games,
    highRoller => player.dice.bestResult,
    dangerous => player.dice.longestChain,
    chainMaster => player.dice.chains,
    soClose => player.dice.cancels,
    ladderClimber => player.byGame[GameKind.snakes]?.record.wins ?? 0,
  };

  bool isOf(PlayerProfile player) => countOf(player) >= goal;
}

/// Some of a player's games, for the number or the badge they made.
enum PastGames {
  all,
  wins,

  /// Those of the longest run of wins.
  streak,

  /// A roll of 30 or more.
  high,

  /// Three rolls in one chain.
  longChains,
  chains,

  /// A roll lost to three double sixes.
  cancelled,
  snakesWins;

  bool has(PastGame game, PlayerProfile player) {
    final (:record, :dice) = game;
    final isWin = record.player(player.userId)?.rank == 1;
    return switch (this) {
      all => true,
      wins => isWin,
      streak => player.winStreakGames.contains(record.id),
      high => dice.bestResult >= Badge.highRoller.goal,
      longChains => dice.longestChain >= Badge.dangerous.goal,
      chains => dice.chains > 0,
      cancelled => dice.cancels > 0,
      snakesWins => isWin && record.game == GameKind.snakes,
    };
  }
}
