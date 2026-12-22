import 'package:flutter/widgets.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/ranked/ranked_copies.dart';
import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// How the seasons before ended.
class PastSeasons extends StatelessWidget {
  const PastSeasons({super.key});

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return CopyArea(
      pastSeasonsProvider,
      icon: GameIcons.podium,
      builder: (seasons) => seasons.isEmpty
          ? GameCard(
              child: StatePanel(
                icon: const GameIcon(GameIcons.podium),
                message: words.noPastSeasons,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.x10,
              children: [
                for (final past in seasons)
                  PastCard(
                    title: words.seasonName(SeasonMonth.parse(past.season)),
                    detail: words.playersCount(past.players),
                    mine: _Mine(past.mine),
                    podium: [
                      for (final row in past.podium)
                        PodiumLine(
                          place: row.place,
                          avatar: PlayerAvatar(
                            userId: row.userId,
                            name: row.name,
                            size: PodiumLine.avatarSize,
                          ),
                          name: row.name,
                          points: '${row.points}',
                        ),
                    ],
                  ),
              ],
            ),
    );
  }
}

class _Mine extends StatelessWidget {
  const _Mine(this.result);

  final SeasonResult? result;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final result = this.result;
    if (result == null) return Text(words.seasonNotPlayed);
    final SeasonResult(:place, :points, :reward, :tier) = result;
    final isPaid = reward.coins > 0 || reward.gems > 0;
    return Wrap(
      spacing: Space.x8,
      runSpacing: Space.x4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          place == null
              ? words.seasonPlayed(result.games, '$points')
              : words.seasonFinished('$place', '$points'),
        ),
        TierChip(tier.look, words.tierName(tier)),
        if (isPaid)
          CoinText(
            words.seasonGot(words.seasonReward(reward)),
            spoken: words.seasonGot(words.spokenReward(reward)),
          ),
      ],
    );
  }
}
