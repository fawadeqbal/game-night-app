import 'package:game_night/app/copies.dart';
import 'package:gn_domain/gn_domain.dart';

/// Which table of a game is asked for.
typedef BoardOf = ({
  GameKind game,
  LeaderboardScope scope,
  DateTime? since,
  int? rolls,
});

final leaderboardProvider = copyProviderFamily(
  (services, BoardOf board) => services.seasons.leaderboard(
    board.game,
    since: board.since,
    scope: board.scope,
    results: board.rolls,
  ),
);

/// How many rolls a player had in the games of Double six so far.
final rollCountsProvider = copyProvider(
  (services) => services.seasons.doubleSixLengths(),
);
