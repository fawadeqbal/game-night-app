import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/profile/past_sheets.dart';
import 'package:game_night/features/profile/profile_copies.dart';
import 'package:game_night/features/profile/profile_words.dart';
import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The level, tier, club and medals under a player's name.
List<Widget> profileTags(
  BuildContext context,
  WidgetRef ref,
  String userId, {
  required int? level,
}) {
  final words = AppLocalizations.of(context);
  final look = ref.watch(playerLookProvider(userId)).value;
  final title = words.wornTitle(ref.watch(playerTitleProvider(userId)));
  return [
    if (title != null) TitleTag(title),
    if (level ?? look?.level case final level?)
      HeadTag(words.levelNumber('$level'), icon: GameIcons.star),
    if (look?.tier case final tier?) TierChip(tier.look, words.tierName(tier)),
    if (look?.clubTag case final club?) HeadTag(club, emoji: '🛡️'),
    for (final medal in look?.medals.take(3) ?? const <SeasonMedal>[])
      if (SeasonMonth.isId(medal.season))
        HeadTag(
          words.seasonName(SeasonMonth.parse(medal.season)),
          emoji: switch (medal.place) {
            1 => '🥇',
            2 => '🥈',
            _ => '🥉',
          },
        ),
  ];
}

/// Coins, gems and how rich they are. The player's own lead to the wallet.
List<Widget> profileWealth(
  BuildContext context,
  WidgetRef ref,
  String userId, {
  Money? balance,
  VoidCallback? onPressed,
}) {
  final words = AppLocalizations.of(context);
  final standing = ref.watch(playerStandingProvider(userId)).value;
  final money = balance ?? standing?.balance;
  String amount(int? value) => value == null ? '–' : formatShort(value);
  return [
    WealthCell(
      icon: const CoinIcon(size: 30),
      value: amount(money?.coins),
      label: words.coins,
      isGold: true,
      onPressed: onPressed,
    ),
    WealthCell(
      icon: const GemIcon(size: 30),
      value: amount(money?.gems),
      label: words.gems,
      onPressed: onPressed,
    ),
    WealthCell(
      icon: ExcludeSemantics(
        child: Text(
          '🏅',
          textScaler: TextScaler.noScaling,
          style: GameType.body(FontSizes.h2L, height: 1.25),
        ),
      ),
      value: standing == null ? '–' : words.wealthRank(standing),
      label: words.wealthRankLabel,
      isGold: true,
    ),
  ];
}

/// Games, wins and what they come to. Each leads to the games behind it.
class ProfileStats extends StatelessWidget {
  const ProfileStats(
    this.player, {
    required this.ranked,
    this.onRanked,
    super.key,
  });

  final PlayerProfile player;

  /// Points this season. Null until they are known.
  final int? ranked;
  final VoidCallback? onRanked;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final PlayRecord(:games, :wins) = player.withOthers;
    VoidCallback? show(PastGames which) => games == 0
        ? null
        : () => unawaited(showPastGames(context, player, which));
    return TileGrid(
      columns: isLargeText(context) ? 2 : 3,
      children: [
        FigureTile(
          value: '$games',
          label: words.gamesAll,
          onPressed: show(PastGames.all),
        ),
        FigureTile(
          value: '$wins',
          label: words.statWins,
          icon: const GameIcon(GameIcons.cupCrown),
          tone: TileTone.gold,
          onPressed: show(PastGames.wins),
        ),
        FigureTile(
          value: games == 0 ? '–' : '${(wins * 100 / games).round()}%',
          label: words.statWinRate,
          tone: TileTone.accent,
          onPressed: show(PastGames.all),
        ),
        FigureTile(
          value: '${player.winStreak}',
          label: words.statStreakBest,
          onPressed: player.winStreak == 0 ? null : show(PastGames.streak),
        ),
        FigureTile(
          value: '${player.tournaments.won.length}',
          label: words.statTitles,
          onPressed: () =>
              unawaited(showPastCups(context, player, PastCups.won)),
        ),
        FigureTile(
          value: ranked == null ? '–' : '$ranked',
          label: words.titleRanked,
          onPressed: onRanked,
        ),
      ],
    );
  }
}

/// Tournaments won, lost in the final and in the semi-final.
class TrophyCabinet extends StatelessWidget {
  const TrophyCabinet(this.player, {super.key});

  final PlayerProfile player;

  /// The rest is one tap away.
  static const _most = 5;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final cups = player.tournaments;
    final best = cups.of(PastCups.reached);
    void show(PastCups which) =>
        unawaited(showPastCups(context, player, which));
    TrophyTile tile(
      TrophyMetal metal,
      String emoji,
      PastCups which,
      String label,
    ) => TrophyTile(
      metal: metal,
      emoji: emoji,
      count: cups.of(which).length,
      label: label,
      onPressed: () => show(which),
    );
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          SectionTitle(words.trophyCabinet),
          TileGrid(
            columns: isLargeText(context) ? 1 : 3,
            children: [
              tile(TrophyMetal.gold, '🏆', PastCups.won, words.cupChampion),
              tile(
                TrophyMetal.silver,
                '🥈',
                PastCups.finals,
                words.cupRunnerUp,
              ),
              tile(
                TrophyMetal.bronze,
                '🥉',
                PastCups.semifinals,
                words.trophySemis,
              ),
            ],
          ),
          if (best.isNotEmpty)
            PastCupList(player, best.take(_most).toList())
          else
            SmallNote(
              player.relation == Relation.me
                  ? words.trophyNoneMine
                  : words.trophyNone,
            ),
          if (cups.played > 0)
            GameButton(
              label: words.pastCupsPlayedCount(cups.played),
              kind: GameButtonKind.secondary,
              fullWidth: true,
              onPressed: () => show(PastCups.all),
            ),
        ],
      ),
    );
  }
}

/// Every badge, won ones first.
class BadgeShelf extends StatelessWidget {
  const BadgeShelf(this.player, {super.key});

  final PlayerProfile player;

  static const double _least = 150;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final (won, open) = (
      [...Badge.values.where((badge) => badge.isOf(player))],
      [...Badge.values.where((badge) => !badge.isOf(player))],
    );
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(
            words.badges,
            count: words.badgeOf('${won.length}', '${Badge.values.length}'),
          ),
          LayoutBuilder(
            builder: (context, box) => TileGrid(
              columns: isLargeText(context)
                  ? 1
                  : (box.maxWidth / _least).floor().clamp(2, 5),
              children: [
                for (final badge in won.followedBy(open)) _tile(context, badge),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, Badge badge) {
    final words = AppLocalizations.of(context);
    final (emoji, name, description) = words.badge(badge);
    final count = badge.countOf(player);
    final isWon = badge.isOf(player);
    final counts = badge == Badge.champion || badge == Badge.finalist;
    final progress = words.badgeProgress(badge, count);
    return BadgeTile(
      emoji: emoji,
      name: counts && count > 1 ? '$name ×$count' : name,
      description: description,
      isWon: isWon,
      progress: count / badge.goal,
      progressLabel: progress,
      spokenLabel:
          '$name, $description, ${isWon ? words.badgeUnlocked : progress}',
      onPressed: () => unawaited(showBadge(context, player, badge)),
    );
  }
}

/// The best at Double six, and how the last games went.
class ProfileRecords extends ConsumerWidget {
  const ProfileRecords(this.player, {super.key});

  final PlayerProfile player;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final dice = player.dice;
    final stats = player.byGame[GameKind.doubleSix];
    VoidCallback? open(String? game) => game == null
        ? null
        : () => AppNavigation.of(context).open(AppScreen.game.location(game));
    final now = ref.watch(servicesProvider).clock.now();
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          SectionTitle(words.records),
          TileGrid(
            columns: 2,
            children: [
              FigureTile(
                isOnCard: true,
                value: '${stats?.best ?? 0}',
                label: words.recordBestGame,
                onPressed: open(stats?.bestGameId),
              ),
              FigureTile(
                isOnCard: true,
                value: (stats?.average ?? 0).toStringAsFixed(1),
                label: words.cardAverage,
              ),
              FigureTile(
                isOnCard: true,
                value: '${dice.bestResult}',
                label: words.cardBestRoll,
                onPressed: open(dice.bestResultGameId),
              ),
              FigureTile(
                isOnCard: true,
                value: '${dice.longestChain}',
                label: words.recordChain,
                onPressed: dice.longestChain == 0
                    ? null
                    : () => unawaited(
                        showPastGames(context, player, PastGames.chains),
                      ),
              ),
            ],
          ),
          SmallNote(words.recordsNote),
          if (player.recent.isNotEmpty) ...[
            ListHeading(words.lastGames('${player.recent.length}')),
            Wrap(
              spacing: Space.x6,
              runSpacing: Space.x6,
              children: [
                for (final game in player.recent)
                  RowButton(
                    label: game.rank == 1
                        ? words.markWin
                        : words.place(game.rank),
                    spokenLabel: [
                      if (game.rank == 1)
                        words.markWin
                      else
                        words.place(game.rank),
                      words.gameName(game.game),
                      words.since(game.at, now),
                    ].join(', '),
                    isAccent: game.rank == 1,
                    isQuiet: game.rank != 1,
                    onPressed: open(game.id),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
