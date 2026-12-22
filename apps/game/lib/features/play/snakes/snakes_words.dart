import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// What the line under the board says.
typedef SnakesStory = ({String? text, StatusTone tone});

/// Snakes and ladders as the players read it.
extension SnakesWords on AppLocalizations {
  /// Where a pawn stands.
  String squareOf(int square) =>
      square == 0 ? snkStart : snkOnSquare('$square');

  /// A move as far as it has come. [name] is null when it is your own.
  SnakesStory story(SnakesRoll roll, SnakesStage stage, {String? name}) {
    final SnakesRoll(:move, :place) = roll;
    String say(String mine, String Function(String name) theirs) =>
        name == null ? mine : theirs(name);

    SnakesStory rolled() => (
      text: say(
        snkRolled('${move.face}'),
        (name) => snkRolledOf('${move.face}', name),
      ),
      tone: name == null ? StatusTone.mine : StatusTone.plain,
    );
    final from = '${move.land}';
    final to = '${move.to}';
    SnakesStory? carried() => switch (move.via) {
      SnakesVia.ladder => (
        text: say(snkClimbed(from, to), (name) => snkClimbedOf(from, name, to)),
        tone: StatusTone.good,
      ),
      SnakesVia.snake => (
        text: say(snkSlid(from, to), (name) => snkSlidOf(from, name, to)),
        tone: StatusTone.bad,
      ),
      null => null,
    };

    return switch (stage) {
      SnakesStage.rolling => (
        text: say(snkRollingNow, isRolling),
        tone: name == null ? StatusTone.mine : StatusTone.plain,
      ),
      SnakesStage.walking => rolled(),
      SnakesStage.carried => carried() ?? rolled(),
      SnakesStage.done when move.isOver => (
        text: () {
          final need = '${SnakesBoard.goal - move.from}';
          final face = '${move.face}';
          return say(
            snkNeed(face, need),
            (name) => snkNeedOf(face, name, need),
          );
        }(),
        tone: StatusTone.warning,
      ),
      SnakesStage.done when place != null && !roll.isEnd => (
        text: say(
          snkFinished(this.place(place)),
          (name) => snkFinishedOf(name, this.place(place)),
        ),
        tone: StatusTone.good,
      ),
      SnakesStage.done when place != null => (
        text: say(snkHome, snkHomeOf),
        tone: StatusTone.good,
      ),
      SnakesStage.done when roll.rollsAgain => (
        text: say(snkSixAgain, snkSixAgainOf),
        tone: StatusTone.mine,
      ),
      SnakesStage.done when roll.sixes >= 3 => (
        text: say(snkThreeSixes, snkThreeSixesOf),
        tone: StatusTone.warning,
      ),
      SnakesStage.done => carried() ?? rolled(),
    };
  }

  /// What jumps out of the board at that moment, if anything does.
  PopText? popOf(SnakesRoll roll, SnakesStage stage, {String? name}) {
    final SnakesRoll(:move, :place) = roll;
    return switch ((stage, move.via)) {
      (SnakesStage.carried, SnakesVia.ladder) => PopText(
        snkPopLadder,
        PopKind.lift,
        detail: snkPopWay('${move.land}', '${move.to}'),
      ),
      (SnakesStage.carried, SnakesVia.snake) => PopText(
        snkPopSnake,
        PopKind.stamp,
        detail: snkPopWay('${move.land}', '${move.to}'),
      ),
      (SnakesStage.done, _) when place != null => PopText(
        place > 1
            ? snkPopPlace(this.place(place))
            : name == null
            ? snkPopWin
            : resultWins(name),
        PopKind.big,
        detail: snkGoal,
      ),
      (SnakesStage.done, _) when roll.rollsAgain => PopText(
        popSix(1),
        PopKind.big,
        detail: popRollAgain,
      ),
      _ => null,
    };
  }
}
