import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/results/results_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The first word of a name, for where there is little room.
String firstNameOf(String name) => name.split(' ').first;

extension ResultWords on AppLocalizations {
  /// "Ali, Sara and Omar".
  String listed(Iterable<String> names) {
    final all = names.toList();
    if (all.length < 2) return all.firstOrNull ?? someone;
    final last = all.removeLast();
    return listAnd(all.join(', '), last);
  }

  String place(int place) => switch (place) {
    1 => placeFirst,
    2 => placeSecond,
    3 => placeThird,
    _ => placeOther('$place'),
  };

  String unitOf(GameKind game) =>
      game == GameKind.snakes ? unitSquare : unitPoints;

  /// Partners, short: "Ali & Sara".
  String sideName(OutcomeSide side) =>
      side.players.map((p) => firstNameOf(p.name)).join(' & ');

  /// The big words of a result, and how they feel.
  (ResultTone, String) headline(GameOutcome outcome) {
    final hasTeams = outcome.hasTeams;
    final isDuel = outcome.sidesLeft <= 2;
    return switch (outcome.result) {
      OutcomeFor.win => (
        ResultTone.win,
        hasTeams ? resultTeamWins : resultVictory,
      ),
      OutcomeFor.tie => (ResultTone.tie, isDuel ? resultDraw : resultTie),
      OutcomeFor.left => (ResultTone.lose, resultYouLeft),
      OutcomeFor.loss => (
        ResultTone.lose,
        hasTeams
            ? resultTeamLost
            : isDuel
            ? resultDefeat
            : resultPlace(place(outcome.mine!.place)),
      ),
      OutcomeFor.watched => (ResultTone.watch, _watched(outcome)),
    };
  }

  /// On one phone every win is worth a cheer, whoever holds it.
  (ResultTone, String) headlineOf(GameResult result) {
    final (tone, words) = headline(result.outcome);
    final isCheer = result.local == LocalMode.onePhone && !result.outcome.isTie;
    return (isCheer ? ResultTone.win : tone, words);
  }

  String _watched(GameOutcome outcome) {
    if (outcome.isTie) return resultTie;
    final winner = outcome.winningSides.firstOrNull;
    if (winner == null) return resultTie;
    return winner.players.length > 1
        ? resultWinMany(sideName(winner))
        : resultWins(winner.players.single.name);
  }

  /// The line under the headline: who left, and how it was won.
  String whyOf(GameResult result) {
    final outcome = result.outcome;
    final left = outcome.players.where((p) => p.hasLeft).firstOrNull;
    return [
      if (outcome.result == OutcomeFor.left)
        whyYouLeft
      else if (left != null)
        whyLeft(left.name),
      if (!outcome.isWalkover) _how(result),
    ].join(' ');
  }

  String _how(GameResult result) {
    final GameResult(:outcome, :snapshot, :room) = result;
    if (playGames[room.game]?.why(snapshot, outcome, this) case final why?) {
      return why;
    }
    final top = outcome.sides.firstOrNull?.score ?? 0;
    final names = listed(outcome.winners.map((p) => p.name));
    if (outcome.isTie) {
      return outcome.hasTeams ? whyTieTeams('$top') : whyTie(names, '$top');
    }
    if (outcome.hasTeams) return whyTeam(top, names);
    return room.game == GameKind.snakes ? whySquare(names) : whyTop('$top');
  }

  /// What a friend gets to read with the link to the scorecard.
  String shareTextOf(GameResult result) {
    final names = listed(result.outcome.winners.map((p) => p.name));
    final room = result.room.name;
    return result.outcome.isTie ? shareTie(names, room) : shareWin(names, room);
  }

  /// Null for a challenge this version of the app doesn't know.
  String? challengeName(String id) => switch (id) {
    'play3' => challengePlay3,
    'win2' => challengeWin2,
    'dsix2' => challengeDoubleSixes,
    'lastroll' => challengeLastRoll,
    'chain1' => challengeChain,
    'score20' => challengeScore20,
    'ladders3' => challengeLadders,
    'snakewin' => challengeSnakes,
    _ => null,
  };
}
