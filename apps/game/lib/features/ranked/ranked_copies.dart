import 'package:game_night/app/copies.dart';

/// The player's season so far.
final rankedProvider = copyProvider((services) => services.seasons.current());

/// What each tier pays.
final seasonRulesProvider = copyProvider(
  (services) => services.seasons.rules(),
);

/// The table of a month, for everyone or only friends.
typedef StandingsOf = ({String season, bool friendsOnly});

final standingsProvider = copyProviderFamily(
  (services, StandingsOf table) => services.seasons.standings(
    season: table.season,
    friendsOnly: table.friendsOnly,
  ),
);

/// The seasons that are over.
final pastSeasonsProvider = copyProvider(
  (services) => services.seasons.history(),
);
