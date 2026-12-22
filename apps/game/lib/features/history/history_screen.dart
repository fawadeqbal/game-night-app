import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/history/saved_game_row.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The games this phone keeps, newest first.
final myGamesProvider = StreamProvider.autoDispose<GameHistory>((ref) {
  final me = ref.watch(accountProvider.select((account) => account?.id));
  return ref
      .watch(servicesProvider)
      .history
      .watchMine()
      .map((records) => GameHistory(records, userId: me ?? ''));
});

enum _Show { all, wins, losses }

/// Every finished game of the player, and what they come to.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  static const _form = 10;

  GameKind? _game;
  _Show _show = _Show.all;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final all = ref.watch(myGamesProvider).value;
    return GamePage(
      title: words.yourGames,
      onBack: navigation.back,
      maxWidth: GamePage.mid,
      onRefresh: () => refreshAll(ref),
      child: switch (all) {
        null => const LoadingArea(height: 184),
        GameHistory(played: 0) => GameCard(
          child: StatePanel(
            icon: const GameIcon(GameIcons.games),
            message: words.historyNone,
            actionLabel: words.play,
            onAction: () => navigation.open(AppScreen.play.path),
          ),
        ),
        final all => _games(words, all),
      },
    );
  }

  Widget _games(AppLocalizations words, GameHistory all) {
    final played = {for (final (record, _) in all.games) record.game};
    final pool = _game == null
        ? all
        : all.where((record, _) => record.game == _game);
    final shown = switch (_show) {
      _Show.all => pool,
      _Show.wins => pool.where((_, outcome) => outcome.iWon),
      _Show.losses => pool.where((_, outcome) => !outcome.iWon),
    };
    final marks = [
      for (final (_, outcome) in pool.games.take(_form)) outcome.mark,
    ];
    final isOnARun = pool.streak > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x14,
      children: [
        StatCards([
          (value: '${pool.played}', label: words.statPlayed, isBest: false),
          (value: '${pool.wins}', label: words.statWins, isBest: true),
          (
            value: pool.winRate == null ? '–' : '${pool.winRate}%',
            label: words.statWinRate,
            isBest: false,
          ),
          (
            value: '${isOnARun ? pool.streak : pool.bestStreak}',
            label: isOnARun ? words.statStreakNow : words.statStreakBest,
            isBest: false,
          ),
        ]),
        if (marks.isNotEmpty)
          FormStrip(
            label: words.lastGames('${marks.length}'),
            marks: [
              for (final mark in marks)
                (mark, words.markWord(mark).characters.first),
            ],
            spokenLabel:
                '${words.lastGames('${marks.length}')}: '
                '${marks.map(words.markWord).join(', ')}',
          ),
        if (played.length > 1)
          ScrollPills<GameKind?>(
            options: {
              null: words.allGames,
              for (final game in GameKind.values)
                if (played.contains(game)) game: words.gameShort(game),
            },
            value: _game,
            onChanged: (game) => setState(() => _game = game),
          ),
        GameTabs<_Show>(
          tabs: {
            _Show.all: words.allFilter,
            _Show.wins: words.statWins,
            _Show.losses: words.statLosses,
          },
          columns: 3,
          value: _show,
          onChanged: (show) => setState(() => _show = show),
        ),
        if (shown.played == 0)
          GameCard(
            child: StatePanel(
              icon: const GameIcon(GameIcons.games),
              message: _show == _Show.wins
                  ? words.historyNoWins
                  : words.historyNoLosses,
            ),
          )
        else
          ..._days(words, shown),
      ],
    );
  }

  /// A card for each day.
  List<Widget> _days(AppLocalizations words, GameHistory shown) {
    final now = ref.watch(servicesProvider).clock.now();
    final days = <String, List<(GameRecord, GameOutcome)>>{};
    for (final game in shown.games) {
      (days[words.dayName(game.$1.finishedAt, now)] ??= []).add(game);
    }
    return [
      for (final MapEntry(key: day, value: games) in days.entries)
        GameCard(
          key: ValueKey(day),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.x8,
            children: [
              SectionTitle(day),
              for (final (record, outcome) in games)
                SavedGameRow(record, outcome, key: ValueKey(record.id)),
            ],
          ),
        ),
    ];
  }
}
