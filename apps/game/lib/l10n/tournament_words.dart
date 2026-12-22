import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';

extension StageWords on AppLocalizations {
  /// Such as "semi-final" or "matchday 3", in a sentence.
  String stage(MatchStage stage) => switch (stage.roundsLeft) {
    null => stageMatchday(stage.round),
    0 => stageFinal,
    1 => stageSemi,
    2 => stageQuarter,
    _ => stageRound(stage.round),
  };

  /// [stage] as a title of its own.
  String stageTitle(MatchStage stage) =>
      toBeginningOfSentenceCase(this.stage(stage));
}

extension TournamentWords on AppLocalizations {
  String cupFormatName(TournamentFormat format) => switch (format) {
    TournamentFormat.knockout => cupKnockout,
    TournamentFormat.roundRobin => cupRoundRobin,
    TournamentFormat.league => cupLeague,
    TournamentFormat.clubs => cupClubs,
  };

  String cupFormatNote(TournamentFormat format) => switch (format) {
    TournamentFormat.knockout => cupKnockoutNote,
    TournamentFormat.roundRobin => cupRoundRobinNote,
    TournamentFormat.league => cupLeagueNote,
    TournamentFormat.clubs => cupClubsNote,
  };

  /// What it comes to with [players]: rounds and matches.
  String cupPlan(TournamentFormat format, int players) {
    if (players < 2) return cupNeedsTwo;
    final (:rounds, :matches, :byes) = format.planFor(players);
    final names = [
      for (var round = 1; round <= rounds; round++)
        stageTitle(
          MatchStage(
            tournament: '',
            format: format,
            round: round,
            rounds: rounds,
          ),
        ),
    ];
    return [
      playersCount(players),
      if (format.isKnockout) ...[
        '${cupRounds(rounds)}: ${names.join(', ')}',
        if (byes > 0) cupByes(byes),
      ] else ...[
        cupMatches(matches),
        cupMatchdays(rounds),
      ],
    ].join(' · ');
  }

  /// Who gets the pot. [winnerPercent] is the champion's share of it.
  String cupPrize(TournamentFormat format, int winnerPercent) =>
      !format.isKnockout
      ? cupTopTakesPot
      : winnerPercent >= 100
      ? cupWholePot
      : cupPotSplit('$winnerPercent', '${100 - winnerPercent}');
}
