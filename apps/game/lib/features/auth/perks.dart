import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

extension Perks on AppLocalizations {
  /// What a guest gets by saving their progress.
  List<String> get savedPerks => [
    perkRanked,
    perkTournaments,
    perkFriends,
    perkCoins,
    perkPhoto,
    perkAnyPhone,
  ];

  /// What a guest takes along.
  List<String> keeps(Progress? progress) => [
    if (progress == null)
      keepBalance
    else ...[
      if (progress.balance.gems == 0)
        keepCoins(formatShort(progress.balance.coins))
      else
        keepCoinsAndGems(
          formatShort(progress.balance.coins),
          formatShort(progress.balance.gems),
        ),
      keepLevel(progress.level),
    ],
    keepLooks,
    keepGames,
  ];
}
