import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// What the line under the board says.
typedef LudoStory = ({String? text, StatusTone tone});

/// Who a move is about. A name is null when it is your own.
typedef LudoCast = ({
  /// Who played.
  String? player,

  /// Who won with it, a team by both names.
  String? winner,

  /// Whose pieces were sent back.
  List<String> hit,
  bool isMeHit,
});

/// Ludo as the players read it.
extension LudoWords on AppLocalizations {
  String homeOf(int home, int pieces) => ludoHomeOf('$pieces', '$home');

  /// A piece that can go, for a screen reader.
  String ludoPieceAt(int piece, int step) => step == LudoTrack.yard
      ? ludoPieceYard('${piece + 1}')
      : ludoPieceAway('${piece + 1}', LudoTrack.home - step);

  /// A move as far as it has come.
  LudoStory ludoStory(LudoEvent event, LudoStage stage, LudoCast cast) {
    final face = '${event.face}';
    final isMine = cast.player == null;
    final mine = isMine ? StatusTone.mine : StatusTone.plain;
    String say(String mine, String Function(String name) theirs) =>
        switch (cast.player) {
          null => mine,
          final name => theirs(name),
        };
    LudoStory rolled() => (
      text: say(snkRolled(face), (name) => snkRolledOf(face, name)),
      tone: mine,
    );
    LudoStory again() => (text: say(snkSixAgain, snkSixAgainOf), tone: mine);

    return switch ((event, stage)) {
      (LudoRolled(), LudoStage.rolling) => (
        text: say(snkRollingNow, isRolling),
        tone: mine,
      ),
      (LudoRolled(isVoid: true), _) => (
        text: say(snkThreeSixes, snkThreeSixesOf),
        tone: StatusTone.warning,
      ),
      (LudoRolled(choices: [], rollsAgain: false), _) => (
        text: say(ludoNoMove(face), (name) => ludoNoMoveOf(face, name)),
        tone: isMine ? StatusTone.warning : StatusTone.plain,
      ),
      (LudoRolled(choices: []), _) => again(),
      (LudoMoved(isEnd: true), LudoStage.done) => (
        text: switch (cast.winner) {
          null => ludoAllHome,
          final name => ludoAllHomeOf(name),
        },
        tone: StatusTone.good,
      ),
      (LudoMoved(captures: [_, ...]), LudoStage.sentBack || LudoStage.done) => (
        text: say(
          ludoSentBack(listed(cast.hit)),
          (name) => cast.isMeHit
              ? ludoSentYouBack(name)
              : ludoSentBackOf(name, listed(cast.hit)),
        ),
        tone: isMine
            ? StatusTone.good
            : cast.isMeHit
            ? StatusTone.bad
            : StatusTone.plain,
      ),
      (LudoMoved(to: LudoTrack.home), LudoStage.done) => (
        text: say(ludoGotHome, ludoGotHomeOf),
        tone: StatusTone.good,
      ),
      (LudoMoved(rollsAgain: true), LudoStage.done) => again(),
      _ => rolled(),
    };
  }

  /// What jumps out of the board at that moment, if anything does.
  PopText? ludoPop(LudoEvent event, LudoStage stage, LudoCast cast) =>
      switch ((event, stage)) {
        (LudoMoved(captures: [_, ...]), LudoStage.sentBack || LudoStage.done) =>
          PopText(
            ludoPopBack,
            cast.isMeHit
                ? PopKind.stamp
                : cast.player == null
                ? PopKind.lift
                : PopKind.big,
          ),
        (LudoMoved(isEnd: true), LudoStage.done) => PopText(
          cast.winner == null ? snkPopWin : resultWins(cast.winner!),
          PopKind.big,
        ),
        (LudoMoved(to: LudoTrack.home), LudoStage.done) => PopText(
          ludoPopHome,
          PopKind.lift,
        ),
        _ => null,
      };
}
