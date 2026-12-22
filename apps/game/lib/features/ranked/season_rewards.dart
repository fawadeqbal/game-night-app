import 'package:flutter/widgets.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/features/ranked/ranked_copies.dart';
import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What each tier pays when the season ends, the best one first.
class SeasonRewards extends StatelessWidget {
  const SeasonRewards(this.ranked, {super.key});

  final RankedSeason ranked;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return CopyArea(
      seasonRulesProvider,
      icon: GameIcons.gift,
      builder: (rules) => GameCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x8,
          children: [
            SectionTitle(words.seasonRewards),
            SmallNote(words.seasonRewardsHow('${rules.minGames}')),
            for (final tier in RankTier.values.reversed)
              if (rules.rewards[tier] case final reward?)
                TierReward(
                  look: tier.look,
                  tier: words.tierName(tier),
                  from: _from(words, tier),
                  reward: CoinText(
                    words.seasonReward(reward),
                    spoken: words.spokenReward(reward),
                  ),
                  isMine: tier == ranked.tier,
                ),
            SmallNote(
              words.seasonCarry(
                '${rules.carryMost}',
                ranked.record.games,
                '${rules.carryPercent}',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _from(AppLocalizations words, RankTier tier) {
    final from = tier.from == 0
        ? words.tierStart
        : words.tierFrom('${tier.from}');
    return tier == ranked.tier ? words.tierYouAreHere(from) : from;
  }
}
