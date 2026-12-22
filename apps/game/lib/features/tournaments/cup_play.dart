import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/tournaments/cup_match.dart';
import 'package:game_night/features/tournaments/cup_my_match.dart';
import 'package:game_night/features/tournaments/cup_parts.dart';
import 'package:game_night/features/tournaments/cup_settings.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// From the draw to the champion: this player's match, the ones being played,
/// and where everyone stands.
class CupPlay extends ConsumerWidget {
  const CupPlay(this.code, this.cup, {super.key});

  final String code;
  final TournamentDetail cup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(accountProvider)?.id ?? '';
    final Tournament(:status, :format, :hostId, :clubs) = cup.tournament;
    final live = cup.liveFor(me);
    final (firstPoints, secondPoints) = cup.clubPoints;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x16,
      children: [
        if (status == TournamentStatus.finished) _Winner(cup, me: me),
        if (clubs != null)
          GameCard(
            child: ClubScore(
              first: (clubs.clubAName, firstPoints),
              second: (clubs.clubBName, secondPoints),
            ),
          ),
        if (cup.partOf(me) case final part?) CupMyMatch(cup, part, me: me),
        if (live.isNotEmpty) _LiveNow(cup, live),
        if (format.isKnockout) ...[
          _Fixtures(code, cup),
          _Players(cup, me: me),
        ] else ...[
          _Table(cup, me: me),
          _Matchdays(code, cup),
        ],
        if (hostId == me)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: GameCard(child: LeaveCup(code, isHost: true)),
            ),
          ),
      ],
    );
  }
}

class _Winner extends StatelessWidget {
  const _Winner(this.cup, {required this.me});

  final TournamentDetail cup;
  final String me;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final Tournament(:name, :championId, :championName, :format, :clubs) =
        cup.tournament;
    if (clubs != null) {
      final (a, b) = cup.clubPoints;
      return ChampionBanner(
        kicker: clubs.winnerId == null ? words.cupFullTime : words.cupWinners,
        name: clubs.winnerId == null
            ? words.cupDrawnClubs
            : clubs.winnerId == clubs.clubAId
            ? clubs.clubAName
            : clubs.clubBName,
        note: words.cupClubLine(clubs.clubAName, clubs.clubBName, '$a', '$b'),
      );
    }
    final players = words.playersCount(cup.players.length);
    final champion = championName ?? words.cupNoChampion;
    return ChampionBanner(
      kicker: words.cupChampion,
      name: championId == me ? words.cupYou(champion) : champion,
      note: format.isKnockout
          ? words.cupWonNote(name, players)
          : words.cupTopNote(name, players),
    );
  }
}

/// Matches of others, to watch.
class _LiveNow extends StatelessWidget {
  const _LiveNow(this.cup, this.matches);

  final TournamentDetail cup;
  final List<TournamentMatch> matches;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    (Widget, String) side(MatchSide side) {
      final name = side.name ?? '';
      return (cup.avatarOf(side.userId ?? '', name, size: 28), name);
    }

    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.x8,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: Space.x8),
                child: PulseDot(color: PulseDot.live, size: 10),
              ),
              Expanded(child: SectionTitle(words.cupsLive)),
            ],
          ),
          SmallNote(words.cupWatchNote),
          for (final match in matches)
            if (match.id case final id?)
              LiveMatchRow(
                key: ValueKey(id),
                first: side(match.first),
                second: side(match.second),
                stage: match.replays > 0
                    ? words.cupReplayTag(
                        words.stageTitle(cup.stage(match.round)),
                      )
                    : words.stageTitle(cup.stage(match.round)),
                action: words.watch,
                onPressed: () =>
                    AppNavigation.of(context)
                        .open(AppScreen.watch.location(id)),
              ),
        ],
      ),
    );
  }
}

/// The bracket of a knockout.
class _Fixtures extends StatelessWidget {
  const _Fixtures(this.code, this.cup);

  final String code;
  final TournamentDetail cup;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final round = cup.liveRound;
    return GameCard(
      padding: const EdgeInsets.symmetric(vertical: Space.x18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.x16),
            child: _Title(
              words.cupFixtures,
              note: cup.rounds > 1 ? words.cupSwipeStages : null,
            ),
          ),
          Bracket(
            rounds: [
              for (var round = 1; round <= cup.rounds; round++)
                (
                  title: words.stageTitle(cup.stage(round)),
                  matches: [
                    for (final match in cup.matchesIn(round))
                      CupMatch(code, cup, match),
                  ],
                ),
            ],
            now: round == null ? null : round - 1,
            championTitle: words.cupChampion,
            champion: cup.tournament.championName,
          ),
        ],
      ),
    );
  }
}

/// Everyone in a knockout, and how far they got.
class _Players extends StatelessWidget {
  const _Players(this.cup, {required this.me});

  final TournamentDetail cup;
  final String me;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          SectionTitle(words.rulePlayers),
          for (final player in cup.byProgress)
            PlayerRow(
              key: ValueKey(player.userId),
              avatar: cup.avatarOf(player.userId, player.name),
              name: player.userId == me
                  ? words.nameYou(player.name)
                  : player.name,
              detail: [
                _standing(words, player),
                words.cupWins(cup.winsOf(player.userId)),
              ].join(' · '),
              isGood:
                  player.outInRound == null &&
                  cup.tournament.status == TournamentStatus.playing,
              trailing: _isChampion(player)
                  ? GoldPill(words.cupChampion)
                  : null,
            ),
        ],
      ),
    );
  }

  bool _isChampion(TournamentPlayer player) =>
      player.userId == cup.tournament.championId;

  String _standing(AppLocalizations words, TournamentPlayer player) =>
      switch (player.outInRound) {
        _ when _isChampion(player) => words.cupChampion,
        null => words.cupStillIn,
        final round when round == cup.rounds => words.cupRunnerUp,
        final round => words.cupOutIn(words.stage(cup.stage(round))),
      };
}

/// The table when everyone plays everyone.
class _Table extends StatelessWidget {
  const _Table(this.cup, {required this.me});

  final TournamentDetail cup;
  final String me;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final isForClubs = cup.tournament.clubs != null;
    final isOver = cup.tournament.status == TournamentStatus.finished;
    final played = cup.matches
        .where((match) => match.status == MatchStatus.done)
        .length;
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(
            isForClubs ? words.rulePlayers : words.cupTable,
            count: words.cupPlayedOf('${cup.matches.length}', '$played'),
          ),
          LeagueTable(
            heads: (
              player: words.cupColPlayer,
              played: words.cupColPlayed,
              won: words.cupColWon,
              drawn: words.cupColDrawn,
              lost: words.cupColLost,
              difference: words.cupColDiff,
              points: words.cupColPoints,
            ),
            lines: [
              for (final (at, line) in cup.table.indexed)
                LeagueLine(
                  avatar: cup.avatarOf(
                    line.player.userId,
                    line.player.name,
                    size: LeagueTable.avatar,
                  ),
                  name: line.player.name,
                  tag: cup.clubOf(line.player),
                  played: line.played,
                  won: line.won,
                  drawn: line.drawn,
                  lost: line.lost,
                  difference: line.difference,
                  points: line.points,
                  spoken: words.cupLine(
                    '${line.points} ${words.cupColPoints}',
                    '${line.drawn}',
                    '${line.lost}',
                    '${line.played}',
                    '${line.won}',
                  ),
                  isMe: line.player.userId == me,
                  isChampion: isOver && !isForClubs && at == 0,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Matchdays extends StatelessWidget {
  const _Matchdays(this.code, this.cup);

  final String code;
  final TournamentDetail cup;

  static const double _least = 300;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Title(words.cupFixtures, note: words.cupAnyOrder),
          for (var round = 1; round <= cup.rounds; round++) ...[
            const SizedBox(height: Space.x12),
            ListHeading(words.stageTitle(cup.stage(round))),
            LayoutBuilder(
              builder: (context, box) {
                final inRow = (box.maxWidth / _least).floor().clamp(1, 3);
                final width = (box.maxWidth - (inRow - 1) * Space.x10) / inRow;
                return Wrap(
                  spacing: Space.x10,
                  children: [
                    for (final match in cup.matchesIn(round))
                      SizedBox(
                        width: width.floorToDouble(),
                        child: Padding(
                          padding: const EdgeInsets.only(top: Space.x6),
                          child: CupMatch(code, cup, match),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

/// `.bhead`: a part's title with a hint under it.
class _Title extends StatelessWidget {
  const _Title(this.text, {this.note});

  final String text;
  final String? note;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionTitle(text),
      if (note case final note?) SmallNote(note),
      const SizedBox(height: Space.x10),
    ],
  );
}
