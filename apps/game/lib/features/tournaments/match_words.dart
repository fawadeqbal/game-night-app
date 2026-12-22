import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/features/results/results_session.dart';
import 'package:game_night/features/tournaments/match_cup.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

extension MatchWords on AppLocalizations {
  /// What the results of a match say. [of] is null until the tournament is
  /// known.
  ResultSaid matchSaid(
    GameResult result,
    CupOfMatch? of, {
    required String me,
  }) {
    if (of == null) {
      return (tone: ResultTone.watch, headline: matchDeciding, why: '');
    }
    final match = of.match;
    final end = of.endFor(me, isTied: result.outcome.isTie);
    final isMine = match.has(me);
    final winner = of.cup.player(match.winnerId ?? '')?.name ?? someone;
    final loser = match.first.userId == match.winnerId
        ? match.second.name
        : match.first.name;
    final scores = [match.first.score ?? 0, match.second.score ?? 0]..sort();
    final top = '${result.outcome.sides.firstOrNull?.score ?? scores.last}';
    final beat = match.walkover
        ? matchAwarded
        : matchBeat(
            winner,
            cupScoreTo('${scores.last}', '${scores.first}'),
            loser ?? someone,
          );
    final quit = result.outcome.players.where((p) => p.hasLeft).firstOrNull;
    final (tone, headline, why) = switch (end) {
      MatchEnd.deciding => (ResultTone.watch, matchDeciding, ''),
      MatchEnd.replay => (
        ResultTone.tie,
        resultTie,
        '${matchBothScored(top)} ${isMine ? matchReplayWhy : matchReplayWatch}',
      ),
      MatchEnd.draw => (
        ResultTone.tie,
        resultDraw,
        '${matchBothScored(top)} $matchPointEach',
      ),
      _ when !isMine => (
        ResultTone.watch,
        switch (end) {
          MatchEnd.champion => matchTheirCup(winner),
          MatchEnd.through => matchTheyThrough(winner),
          _ => resultWins(winner),
        },
        beat,
      ),
      MatchEnd.won => (
        ResultTone.win,
        resultVictory,
        '$beat $matchThreePoints',
      ),
      MatchEnd.lost => (ResultTone.lose, resultDefeat, beat),
      MatchEnd.through => (
        ResultTone.win,
        matchThrough,
        matchOnTo(stage(of.cup.stage(match.round + 1))),
      ),
      MatchEnd.champion => (
        ResultTone.win,
        matchChampion,
        matchWonCup(of.tournament.name),
      ),
      MatchEnd.runnerUp => (ResultTone.lose, cupRunnerUp, matchFinalLost),
      MatchEnd.knockedOut => (ResultTone.lose, cupKnockedOut, matchOutNow),
    };
    return (
      tone: tone,
      headline: headline,
      why: [
        if (quit != null && end != MatchEnd.deciding)
          quit.userId == me ? whyYouLeft : whyLeft(quit.name),
        if (why.isNotEmpty) why,
        if (match.status == MatchStatus.done && !match.walkover)
          ?playGames[result.room.game]?.why(
            result.snapshot,
            result.outcome,
            this,
          ),
      ].join(' '),
    );
  }

  /// Such as "Friday cup · Semi-final".
  String matchTitle(CupOfMatch of) =>
      '${of.tournament.name} · ${stageTitle(of.stage)}';

  /// How a match of [cup] is won.
  String howToWin(Tournament cup) => !cup.format.isKnockout
      ? cupTablePoints
      : cup.game == GameKind.doubleSix
      ? cupTieSuperOver
      : cupHigherGoesThrough;
}
