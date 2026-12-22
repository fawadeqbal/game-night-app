import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/features/ranked/ranked_copies.dart';
import 'package:game_night/features/ranked/season_left.dart';
import 'package:game_night/features/ranked/season_news.dart';
import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The player's tier, a way into a ranked game and one to the season.
class RankedScreen extends ConsumerWidget {
  const RankedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    return SeasonNews(
      child: GamePage(
        title: words.titleRanked,
        onBack: navigation.back,
        maxWidth: GamePage.mid,
        onRefresh: () => Future.wait<void>([
          refreshAll(ref),
          ref.read(rankedProvider.notifier).refresh(),
          ref.read(seasonRulesProvider.notifier).refresh(),
        ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x14,
          children: [
            CopyArea(rankedProvider, icon: GameIcons.medal, builder: _Rank.new),
            GameButton(
              label: words.playRanked,
              kind: GameButtonKind.gold,
              icon: const GameIcon(GameIcons.bolt),
              onPressed: () => navigation.open(AppScreen.quick.path),
            ),
            FeltNote(words.rankedHow),
            _Season(ref.watch(rankedProvider).value),
          ],
        ),
      ),
    );
  }
}

class _Rank extends ConsumerWidget {
  const _Rank(this.ranked);

  final RankedSeason ranked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final RankedSeason(:tier, :points) = ranked;
    final season = SeasonMonth.parse(ranked.season);
    final next = tier.next;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        RankCard(
          look: tier.look,
          tier: words.tierName(tier),
          season: words.seasonOf(words.seasonName(season)),
          timeLeft: SeasonLeft(season),
          points: words.standingOf(ranked),
          progress: tier.progress(points),
          next: next == null
              ? words.topTier
              : words.pointsToTier(
                  '${next.from - points}',
                  words.tierName(next),
                ),
          reward: _reward(words, ref.watch(seasonRulesProvider).value),
        ),
        if (ranked.medals.isNotEmpty)
          Wrap(
            spacing: Space.x8,
            runSpacing: Space.x8,
            children: [
              for (final medal in ranked.medals)
                SoftPill(
                  '${medalOf(medal.place) ?? '#${medal.place}'} '
                  '${words.seasonName(SeasonMonth.parse(medal.season))}',
                ),
            ],
          ),
      ],
    );
  }

  Widget? _reward(AppLocalizations words, SeasonRules? rules) {
    final reward = rules?.rewards[ranked.tier];
    if (rules == null || reward == null) return null;
    final missing = rules.minGames - ranked.record.games;
    return missing > 0
        ? Text(words.seasonRewardNeeds(missing))
        : CoinText(
            words.seasonRewardSoFar(words.seasonReward(reward)),
            spoken: words.seasonRewardSoFar(words.spokenReward(reward)),
          );
  }
}

class _Season extends StatelessWidget {
  const _Season(this.ranked);

  final RankedSeason? ranked;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return NavCard(
      icon: GameIcons.podium,
      title: words.seasonStandings,
      detail: switch (ranked) {
        RankedSeason(:final place?, :final players, :final season) =>
          words.seasonYourPlace(
            words.seasonMonthName(SeasonMonth.parse(season)),
            '$place',
            '$players',
          ),
        _ => words.seasonWhoLeads,
      },
      onPressed: () => AppNavigation.of(context).open(AppScreen.season.path),
    );
  }
}
