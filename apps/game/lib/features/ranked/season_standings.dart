import 'package:flutter/widgets.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/profile/open_player.dart';
import 'package:game_night/features/ranked/ranked_copies.dart';
import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The table of one month.
class SeasonStandings extends StatelessWidget {
  const SeasonStandings({
    required this.current,
    required this.table,
    required this.onMonth,
    required this.onFriends,
    super.key,
  });

  /// The season that runs now.
  final SeasonMonth current;
  final StandingsOf table;
  final ValueChanged<SeasonMonth> onMonth;
  final ValueChanged<bool> onFriends;

  /// How many months there are to choose from.
  static const _months = 6;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final month = SeasonMonth.parse(table.season);
    final isOver = month != current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        ScrollPills(
          options: {
            for (var back = 0; back < _months; back++)
              current.before(back): words.seasonShortName(
                current.before(back),
                year: current.year,
              ),
          },
          value: month,
          onChanged: onMonth,
        ),
        FeltPills(
          options: {false: words.everyone, true: words.titleFriends},
          value: table.friendsOnly,
          onChanged: onFriends,
        ),
        CopyArea(
          standingsProvider(table),
          icon: GameIcons.podium,
          builder: (rows) => rows.isEmpty
              ? GameCard(
                  child: StatePanel(
                    icon: const GameIcon(GameIcons.podium),
                    message: table.friendsOnly
                        ? words.noFriendsRanked
                        : isOver
                        ? words.noRankedThen
                        : words.noRankedYet,
                  ),
                )
              : _Rows(rows, isOver: isOver),
        ),
      ],
    );
  }
}

class _Rows extends StatelessWidget {
  const _Rows(this.rows, {required this.isOver});

  final List<SeasonRow> rows;
  final bool isOver;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x6,
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0 && row.place - rows[i - 1].place > 1) const StandingGap(),
          StandingRow(
            key: ValueKey(row.userId),
            place: row.place,
            avatar: PlayerAvatar(userId: row.userId, name: row.name),
            name: row.name,
            note: words.winsInGames('${row.record.games}', row.record.wins),
            points: '${row.points}',
            tag: switch (row.tier) {
              final tier? => TierChip(tier.look, words.tierName(tier)),
              null => null,
            },
            isMe: row.isMe,
            isFinal: isOver,
            onOpen: () => openPlayer(context, row.userId),
          ),
        ],
      ],
    );
  }
}
