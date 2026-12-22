import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/features/ranked/past_seasons.dart';
import 'package:game_night/features/ranked/ranked_copies.dart';
import 'package:game_night/features/ranked/season_left.dart';
import 'package:game_night/features/ranked/season_news.dart';
import 'package:game_night/features/ranked/season_rewards.dart';
import 'package:game_night/features/ranked/season_standings.dart';
import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

enum _Tab {
  board,
  rewards,
  past;

  static _Tab of(String? address) => values.asNameMap()[address] ?? board;
}

/// A month of ranked games: who leads, what each tier pays and how the
/// seasons before ended.
class SeasonScreen extends ConsumerStatefulWidget {
  const SeasonScreen(this.address, {super.key});

  /// A tab, a month such as `2026-11`, or null for this month's table.
  final String? address;

  @override
  ConsumerState<SeasonScreen> createState() => _SeasonScreenState();
}

class _SeasonScreenState extends ConsumerState<SeasonScreen> {
  late _Tab _tab = _Tab.of(widget.address);
  late SeasonMonth? _month = _monthIn(widget.address);
  bool _friendsOnly = false;

  static SeasonMonth? _monthIn(String? address) =>
      address != null && SeasonMonth.isId(address)
      ? SeasonMonth.parse(address)
      : null;

  @override
  void didUpdateWidget(SeasonScreen old) {
    super.didUpdateWidget(old);
    if (old.address == widget.address) return;
    _tab = _Tab.of(widget.address);
    _month = _monthIn(widget.address);
  }

  StandingsOf _tableOf(RankedSeason ranked) =>
      (season: _month?.id ?? ranked.season, friendsOnly: _friendsOnly);

  Future<void> _refresh() {
    final ranked = ref.read(rankedProvider).value;
    return Future.wait<void>([
      refreshAll(ref),
      ref.read(rankedProvider.notifier).refresh(),
      switch (_tab) {
        _Tab.rewards => ref.read(seasonRulesProvider.notifier).refresh(),
        _Tab.past => ref.read(pastSeasonsProvider.notifier).refresh(),
        _Tab.board when ranked != null =>
          ref.read(standingsProvider(_tableOf(ranked)).notifier).refresh(),
        _Tab.board => Future.value(),
      },
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return SeasonNews(
      child: GamePage(
        title: words.titleSeason,
        onBack: AppNavigation.of(context).back,
        maxWidth: GamePage.mid,
        onRefresh: _refresh,
        child: CopyArea(
          rankedProvider,
          icon: GameIcons.podium,
          builder: (ranked) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.x14,
            children: [
              _Header(ranked),
              GameTabs(
                columns: _Tab.values.length,
                tabs: {
                  _Tab.board: words.standings,
                  _Tab.rewards: words.rewards,
                  _Tab.past: words.pastSeasons,
                },
                value: _tab,
                onChanged: (tab) => setState(() => _tab = tab),
              ),
              switch (_tab) {
                _Tab.board => SeasonStandings(
                  current: SeasonMonth.parse(ranked.season),
                  table: _tableOf(ranked),
                  onMonth: (month) => setState(() => _month = month),
                  onFriends: (on) => setState(() => _friendsOnly = on),
                ),
                _Tab.rewards => SeasonRewards(ranked),
                _Tab.past => const PastSeasons(),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.ranked);

  final RankedSeason ranked;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final season = SeasonMonth.parse(ranked.season);
    return SeasonCard(
      look: ranked.tier.look,
      tier: words.tierName(ranked.tier),
      season: words.seasonName(season),
      timeLeft: SeasonLeft(season),
      standing: ranked.record.games == 0
          ? words.notRankedYet
          : words.standingOf(ranked),
      note: words.seasonHow,
      action: GameButton(
        label: words.playRanked,
        kind: GameButtonKind.gold,
        compact: true,
        onPressed: () => AppNavigation.of(context).open(AppScreen.ranked.path),
      ),
    );
  }
}
