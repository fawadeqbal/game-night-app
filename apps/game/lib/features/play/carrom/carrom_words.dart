import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// What the line under the board says.
typedef CarromStory = ({String? text, StatusTone tone});

/// Carrom as the players read it.
extension CarromWords on AppLocalizations {
  String colorOf(CarromColor color) => switch (color) {
    CarromColor.white => crmWhite,
    CarromColor.black => crmBlack,
    CarromColor.queen => crmQueen,
  };

  /// What is left of a side's pieces, and what it owes.
  String leftOf(CarromGame game, int team) {
    final left = crmLeft(game.leftOf(game.colorOf(team)));
    final due = game.dueOf(team);
    return due == 0 ? left : crmOwes('$due', left);
  }

  /// What this shot is for. Only for the player who shoots.
  String taskOf(CarromGame game, int team) {
    final color = colorOf(game.colorOf(team)).toLowerCase();
    if (!game.hasBroken) {
      return game.breakTries == 0
          ? crmBreakLine(color)
          : crmBreakAgain('${game.breakTries + 1}');
    }
    if (game.queenWith == team) return crmCoverLine;
    if (game.leftOf(game.colorOf(team)) == 1 &&
        game.queenOf == CarromGame.none) {
      return crmQueenFirstLine;
    }
    if (game.leftOf(game.colorOf(team).other) == 1) return crmTheirLastLine;
    if (game.dueOf(team) case final due when due > 0) return crmOweLine(due);
    return game.streak > 0
        ? crmAgainLine(color)
        : crmTurnLine(color, leftOf(game, team));
  }

  /// Where the queen is, for the chip at the top.
  String queenOf(CarromGame game, PlayTable table) {
    if (game.queenWith != CarromGame.none) return crmQueenCover;
    if (game.queenOf == CarromGame.none) return crmQueenOn;
    final players = sideOf(game, game.queenOf, table);
    return players.any(table.isMe)
        ? crmQueenYou
        : crmQueenOf(players.map((player) => player.name).join(' & '));
  }

  static List<RoomPlayer> sideOf(CarromGame game, int team, PlayTable table) =>
      [
        for (final player in table.view.snapshot.players)
          if (game.teamOf(player.seat) == team) player,
      ];

  /// A turn that was played. [name] is null when it is your own.
  CarromStory storyOf(CarromEvent event, {String? name}) {
    CarromStory say(StatusTone tone, String mine, String Function(String) of) =>
        (text: name == null ? mine : of(name), tone: tone);
    final CarromEvent(:verdict, :stroke) = event;
    if (stroke.shot == null) {
      return verdict.queen == CarromQueen.back
          ? (text: crmTimeQueen, tone: StatusTone.warning)
          : say(StatusTone.warning, crmTimeYou, crmTime);
    }
    if (verdict.foul == CarromFoul.striker && verdict.shootsAgain) {
      return say(StatusTone.bad, crmFoulAgainYou, crmFoulAgain);
    }
    if (verdict.foul ?? verdict.illegal case final foul?) {
      final text = switch (foul) {
        CarromFoul.striker => crmFoulStriker,
        CarromFoul.back => crmFoulBack,
        CarromIllegal.last => crmFoulLast,
        _ => crmFoulOther,
      };
      return (text: text, tone: StatusTone.bad);
    }
    if (verdict.isNoBreak) {
      return verdict.shootsAgain
          ? say(StatusTone.warning, crmBreakMissYou, crmBreakMiss)
          : (text: crmBreakLost, tone: StatusTone.warning);
    }
    switch (verdict.queen) {
      case CarromQueen.early when verdict.paid.isNotEmpty:
        return say(StatusTone.warning, crmQueenOwedYou, crmQueenOwed);
      case CarromQueen.early:
        return say(StatusTone.warning, crmQueenEarlyYou, crmQueenEarly);
      case CarromQueen.pend:
        return say(StatusTone.good, crmQueenInYou, crmQueenIn);
      case CarromQueen.cover:
        return say(StatusTone.good, crmCoveredYou, crmCovered);
      case CarromQueen.back:
        return (text: crmQueenBack, tone: StatusTone.warning);
      case null:
    }
    final (:text, :tone) = verdict.shootsAgain
        ? say(StatusTone.good, crmInYou, crmIn)
        : stroke.facts.pocketed.isNotEmpty
        ? say(StatusTone.plain, crmTheirsYou, crmTheirs)
        : say(StatusTone.plain, crmMissYou, crmMiss);
    return (text: verdict.paid.isEmpty ? text : crmPaid(text!), tone: tone);
  }

  /// The same in a word, across the board. Null when it isn't worth one.
  PopText? popOf(CarromEvent event) {
    final verdict = event.verdict;
    // The card says how the board was won or lost.
    if (event.stroke.shot == null || verdict.winner != null) return null;
    if (verdict.foul != null || verdict.illegal != null) {
      return PopText(
        crmFoulPop,
        PopKind.stamp,
        detail: verdict.hasDue
            ? crmPenaltyOwed
            : verdict.returned.isEmpty
            ? null
            : crmPenaltyBack(verdict.returned.length),
      );
    }
    return switch (verdict.queen) {
      CarromQueen.pend => PopText(
        crmQueenPop,
        PopKind.big,
        detail: crmQueenPopDetail,
      ),
      CarromQueen.cover => PopText(crmCoveredPop, PopKind.big),
      _ => null,
    };
  }

  /// How the board was won: in points, or by what the other side did.
  String whyWon(CarromEvent event) {
    final CarromEvent(:verdict, :stroke, :game) = event;
    switch (verdict.illegal) {
      case CarromIllegal.last:
        return crmLostLast;
      case CarromIllegal.opp:
        return crmLostOther;
      case null:
    }
    final left = stroke.board
        .where((piece) => piece.id != CarromBoard.queen)
        .length;
    final pieces = crmWonWhy(left);
    return verdict.queenPoints > 0 ? crmWonQueen(pieces) : pieces;
  }
}
