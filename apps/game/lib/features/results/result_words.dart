import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/results/results_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The first word of a name, for where there is little room.
String firstNameOf(String name) => name.split(' ').first;

/// What a result says: how it feels, the big words and the line under them.
typedef ResultSaid = ({ResultTone tone, String headline, String why});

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

  String unitOf(GameKind game, [GameRules? rules]) => switch (game) {
    GameKind.snakes => unitSquare,
    GameKind.ludo => unitHome,
    GameKind.bluff => unitCards,
    GameKind.rung when rules is RungRules && rules.target == 0 => unitTricks,
    _ => unitPoints,
  };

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

  ResultSaid saidOf(GameResult result) {
    final (tone, headline) = headlineOf(result);
    return (tone: tone, headline: headline, why: whyOf(result));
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
    final GameResult(:outcome, :snapshot, :room) = result;
    return whyOutcome(
      outcome,
      room.game,
      how: playGames[room.game]?.why(snapshot, outcome, this),
    );
  }

  /// [how] is what only the game itself knows about it.
  String whyOutcome(GameOutcome outcome, GameKind game, {String? how}) {
    final left = outcome.players.where((p) => p.hasLeft).firstOrNull;
    return [
      if (outcome.result == OutcomeFor.left)
        whyYouLeft
      else if (left != null)
        whyLeft(left.name),
      if (!outcome.isWalkover) how ?? _how(outcome, game),
    ].where((line) => line.isNotEmpty).join(' ');
  }

  String _how(GameOutcome outcome, GameKind game) {
    final score = outcome.sides.firstOrNull?.score ?? 0;
    final top = game.scoreText(score);
    final names = listed(outcome.winners.map((p) => p.name));
    if (game == GameKind.ticTacToe) {
      return sentence(outcome.isTie ? tttEndFull : katEndRow);
    }
    if (outcome.isTie) {
      return outcome.hasTeams ? whyTieTeams(top) : whyTie(names, top);
    }
    if (game == GameKind.ludo) return whyLudo;
    if (game == GameKind.bluff) return sentence(blfNoCards);
    if (outcome.hasTeams) return whyTeam(score, names);
    return game == GameKind.snakes ? whySquare(names) : whyTop(top);
  }

  /// What a friend gets to read with the link. [place] is the room's name.
  String shareTextOf(GameOutcome outcome, String? place) {
    final names = listed(outcome.winners.map((p) => p.name));
    return switch ((outcome.isTie, place)) {
      (true, final place?) => shareTie(names, place),
      (false, final place?) => shareWin(names, place),
      (true, null) => shareTiePlain(names),
      (false, null) => shareWinPlain(names),
    };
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
