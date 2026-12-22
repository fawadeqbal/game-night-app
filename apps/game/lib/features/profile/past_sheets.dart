import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/history/saved_game_days.dart';
import 'package:game_night/features/profile/profile_copies.dart';
import 'package:game_night/features/profile/profile_words.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The games behind a number of [player]'s profile.
Future<void> showPastGames(
  BuildContext context,
  PlayerProfile player,
  PastGames which,
) => showGameSheet(
  context,
  builder: (context) => GameSheet(
    title: AppLocalizations.of(context).pastGames(which),
    onClose: Navigator.of(context).pop,
    child: _Games(player, which),
  ),
);

/// The tournaments behind a number of [player]'s profile.
Future<void> showPastCups(
  BuildContext context,
  PlayerProfile player,
  PastCups which,
) => showGameSheet(
  context,
  builder: (context) => GameSheet(
    title: AppLocalizations.of(context).pastCups(which),
    onClose: Navigator.of(context).pop,
    child: PastCupList(player, player.tournaments.of(which)),
  ),
);

/// What [badge] takes, how far [player] is, and what counted for it.
Future<void> showBadge(
  BuildContext context,
  PlayerProfile player,
  Badge badge,
) => showGameSheet(context, builder: (_) => _BadgeSheet(player, badge));

class _BadgeSheet extends StatelessWidget {
  const _BadgeSheet(this.player, this.badge);

  final PlayerProfile player;
  final Badge badge;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final (emoji, name, description) = words.badge(badge);
    final count = badge.countOf(player);
    final isWon = badge.isOf(player);
    return GameSheet(
      title: name,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          Row(
            spacing: Space.x14,
            children: [
              BadgeMedal(emoji, isWon: isWon, size: 64),
              Expanded(child: Lead(description)),
            ],
          ),
          if (isWon)
            SmallNote(words.badgeUnlocked)
          else ...[
            XpBar.onCard(progress: count / badge.goal),
            SmallNote(words.badgeProgress(badge, count)),
          ],
          ListHeading(
            badge.games == null ? words.badgeWhichCups : words.badgeWhichGames,
          ),
          if (badge.games case final games?)
            _Games(player, games)
          else
            PastCupList(
              player,
              player.tournaments.of(
                badge == Badge.champion ? PastCups.won : PastCups.reached,
              ),
            ),
        ],
      ),
    );
  }
}

class PastCupList extends StatelessWidget {
  const PastCupList(this.player, this.cups, {super.key});

  final PlayerProfile player;
  final List<PastTournament> cups;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    if (cups.isEmpty) return SmallNote(words.noneYet);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x8,
      children: [
        for (final cup in cups)
          if (words.pastCup(cup, player) case (final emoji, final detail))
            TrophyRow(
              key: ValueKey(cup.id),
              emoji: emoji,
              title: cup.name,
              detail: detail,
              onPressed: () =>
                  AppNavigation.of(context)
                      .open(AppScreen.tournament.location(cup.id)),
            ),
      ],
    );
  }
}

class _Games extends ConsumerWidget {
  const _Games(this.player, this.which);

  final PlayerProfile player;
  final PastGames which;

  /// A sheet isn't the place for a whole history.
  static const _most = 60;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return switch (ref.watch(pastGamesProvider(player.userId)).value) {
      null => const LoadingArea(height: 184),
      Err(:final failure) => StatePanel(
        icon: const GameIcon(GameIcons.games),
        message: words.problem(failure),
        isError: true,
        actionLabel: words.tryAgain,
        onAction: () => ref.invalidate(pastGamesProvider(player.userId)),
      ),
      Ok(:final value) => switch ([
        for (final game in value)
          if (which.has(game, player)) game.record,
      ]) {
        [] => SmallNote(words.noneYet),
        final games => SavedGameDays(
          GameHistory(games.take(_most), userId: player.userId),
          isOnCard: true,
        ),
      },
    };
  }
}
