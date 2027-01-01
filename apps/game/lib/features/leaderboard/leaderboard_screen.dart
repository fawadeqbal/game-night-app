import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/leaderboard/board_words.dart';
import 'package:game_night/features/leaderboard/leader_table.dart';
import 'package:game_night/features/leaderboard/leaderboard_copies.dart';
import 'package:game_night/features/leaderboard/sort_sheet.dart';
import 'package:game_night/features/ranked/ranked_copies.dart';
import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Who plays best: in each game, and in this season's ranked games.
class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  /// Null for ranked.
  GameKind? _game = GameKind.doubleSix;
  LeaderboardScope _scope = LeaderboardScope.all;
  LeaderboardPeriod _period = LeaderboardPeriod.all;
  BoardSort _sort = plainSort;

  /// Only Double six has a choice of rolls.
  int? get _rolls => _game == GameKind.doubleSix ? _sort.rolls : null;

  LeaderboardScope get _scopeNow =>
      _game == null && _scope == LeaderboardScope.mine
      ? LeaderboardScope.all
      : _scope;

  BoardOf _board(GameKind game) => (
    game: game,
    scope: _scopeNow,
    since: _period.since(ref.read(servicesProvider).clock.now()),
    rolls: _rolls,
  );

  StandingsOf get _table => (
    season: SeasonMonth.at(ref.read(servicesProvider).clock.now()).id,
    friendsOnly: _scopeNow == LeaderboardScope.friends,
  );

  Future<void> _refresh() => Future.wait<void>([
    refreshAll(ref),
    switch (_game) {
      final game? =>
        ref.read(leaderboardProvider(_board(game)).notifier).refresh(),
      null => ref.read(standingsProvider(_table).notifier).refresh(),
    },
  ]);

  Future<void> _chooseSort(GameKind game) async {
    final sort = await showSortSheet(context, _sort, game: game);
    if (sort != null && mounted) setState(() => _sort = sort);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final game = _game;
    return GamePage(
      title: words.titleLeaderboard,
      onBack: navigation.back,
      maxWidth: GamePage.mid,
      onRefresh: _refresh,
      actions: [
        if (game != null)
          FeltButton(
            label: words.boardSort,
            icon: const GameIcon(GameIcons.FILTER_ICON),
            showLabel: false,
            count:
                (_sort.order == plainSort.order ? 0 : 1) +
                (_rolls == null ? 0 : 1),
            onPressed: () => unawaited(_chooseSort(game)),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          ScrollPills<GameKind?>(
            options: {
              for (final game in GameKind.values) game: words.gameShort(game),
              null: words.titleRanked,
            },
            value: game,
            onChanged: (game) => setState(() {
              _game = game;
              if (game != null &&
                  !LeaderboardOrder.forGame(game).contains(_sort.order)) {
                _sort = plainSort;
              }
            }),
          ),
          FeltPills(
            options: {
              for (final scope in LeaderboardScope.values)
                if (game != null || scope != LeaderboardScope.mine)
                  scope: words.boardScope(scope),
            },
            value: _scopeNow,
            onChanged: (scope) => setState(() => _scope = scope),
          ),
          if (game != null)
            FeltPills(
              options: {
                for (final period in LeaderboardPeriod.values)
                  period: words.boardPeriod(period),
              },
              value: _period,
              onChanged: (period) => setState(() => _period = period),
            ),
          FeltNote(
            game == null
                ? words.boardRankedCap
                : [
                    words.boardCaption(_sort.order, _scopeNow),
                    if (_rolls case final rolls?) words.boardRollsEach(rolls),
                  ].join(' · '),
          ),
          if (game == null)
            _Ranked(_table)
          else
            _Game(_board(game), order: _sort.order),
        ],
      ),
    );
  }
}

/// The table of one game.
class _Game extends StatelessWidget {
  const _Game(this.board, {required this.order});

  final BoardOf board;
  final LeaderboardOrder order;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final isFriends = board.scope == LeaderboardScope.friends;
    return CopyArea(
      leaderboardProvider(board),
      icon: GameIcons.trophy,
      builder: (rows) => rows.isEmpty || isFriends && rows.length < 2
          ? isFriends
                ? _Nobody(
                    words.boardOnlyYou,
                    action: words.findFriends,
                    screen: AppScreen.friends,
                  )
                : _Nobody(
                    switch (board.rolls) {
                      final rolls? => words.boardEmptyRolls(rolls),
                      null => words.boardEmpty,
                    },
                    action: words.play,
                    screen: AppScreen.play,
                  )
          : LeaderTable(
              [
                for (final (place, row) in order.rank(rows))
                  (
                    place: place,
                    userId: row.userId,
                    name: row.name,
                    note: words.boardRecord(row.record),
                    value: words.boardValue(order, row),
                    tag: null,
                    isMe: row.isMe,
                  ),
              ],
              unit: words.boardOrder(order),
              notOn: words.boardNotOn,
            ),
    );
  }
}

/// This season's ranked table.
class _Ranked extends StatelessWidget {
  const _Ranked(this.table);

  final StandingsOf table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        CopyArea(
          standingsProvider(table),
          icon: GameIcons.medal,
          builder: (rows) => rows.isEmpty
              ? _Nobody(
                  table.friendsOnly
                      ? words.boardRankedFriends
                      : words.boardRankedEmpty,
                  action: words.playRanked,
                  screen: AppScreen.ranked,
                )
              : LeaderTable(
                  [
                    for (final row in rows)
                      (
                        place: row.place,
                        userId: row.userId,
                        name: row.name,
                        note: words.winsInGames(
                          '${row.record.games}',
                          row.record.wins,
                        ),
                        value: '${row.points}',
                        tag: switch (row.tier) {
                          final tier? => TierChip(
                            tier.look,
                            words.tierName(tier),
                          ),
                          null => null,
                        },
                        isMe: row.isMe,
                      ),
                  ],
                  unit: words.unitPoints,
                  notOn: words.boardNotRanked,
                ),
        ),
        NavCard(
          icon: GameIcons.podium,
          title: words.seasonStandings,
          detail: words.seasonWhoLeads,
          onPressed: () =>
              AppNavigation.of(context).open(AppScreen.season.path),
        ),
      ],
    );
  }
}

/// An empty table, and how to change that.
class _Nobody extends StatelessWidget {
  const _Nobody(this.message, {required this.action, required this.screen});

  final String message;
  final String action;
  final AppScreen screen;

  @override
  Widget build(BuildContext context) => GameCard(
    child: StatePanel(
      icon: const GameIcon(GameIcons.trophy),
      message: message,
      actionLabel: action,
      onAction: () => AppNavigation.of(context).open(screen.path),
    ),
  );
}
