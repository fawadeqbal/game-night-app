import 'package:game_night/features/play/kat/kat_hand.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// What the line under the board says.
typedef KatStory = ({String? text, StatusTone tone});

/// What the bar says there is to do.
typedef KatHintText = (String title, String detail);

/// Kat as the players read it.
extension KatWords on AppLocalizations {
  String side(KatSide side) => side == KatSide.light ? katLight : katDark;

  /// How it ended. [loser] is who gave up, null for you.
  String endOf(KatEnd end, {String? loser}) => switch (end) {
    KatEnd.two => katEndTwo,
    KatEnd.block => katEndBlock,
    KatEnd.mill3 => katEndRow,
    KatEnd.full => katEndFull,
    KatEnd.rep => katEndRep,
    KatEnd.quiet => katEndQuiet,
    KatEnd.agree => katEndAgree,
    KatEnd.resign => loser == null ? katEndLoss : katEndResign(loser),
  };

  String nudgeOf(KatNudge nudge) => switch (nudge) {
    KatNudge.notEmpty => katNotEmpty,
    KatNudge.notMiddle => katNotMiddle,
    KatNudge.stuck => katStuck,
    KatNudge.ownFirst => katOwnFirst,
    KatNudge.tooFar => katTooFar,
    KatNudge.flyEmpty => katFlyEmpty,
    KatNudge.notThat => katNotThat,
  };

  /// The one thing the player on turn has to do.
  KatHintText hintOf(KatState state, KatHand hand) {
    final KatState(:position, :book) = state;
    if (hand.isTaking) {
      return (
        katTakeTitle,
        hand.move!.takes.isEmpty ? katTakeHint : katTakeMore,
      );
    }
    if (position.handOf(position.side) > 0) {
      return (katPlaceTitle, katPlaceHint);
    }
    if (hand.chosen != null) return (katPickTitle, katPickHint);
    return book.canFly(position, position.side)
        ? (katFlyTitle, katFlyHint)
        : (katMoveTitle, katMoveHint);
  }

  /// A move that is on the board. [name] is null when it is your own.
  KatStory? storyOf(KatEvent event, {String? name, String? winner}) {
    final KatEvent(:turn, :end) = event;
    if (end != null) return null;
    final taken = turn?.move.takes.length ?? 0;
    if (turn != null && turn.isAuto) {
      return (
        text: name == null ? katAutoYou : katAuto(name),
        tone: StatusTone.warning,
      );
    }
    if (taken == 0) return null;
    return name == null
        ? (text: katYouTook(taken), tone: StatusTone.good)
        : (text: katTook(taken, name), tone: StatusTone.plain);
  }

  /// Who won, as it jumps out of the board. [winner] is null for you.
  String wonBy(KatEvent event, {String? winner}) => event.winner == null
      ? katDraw
      : winner == null
      ? snkPopWin
      : resultWins(winner);

  /// A point as players write it down, such as "a7: Light".
  String pointOf(KatBoard board, int point, KatSide? piece) {
    final name = board.nameOf(point);
    return piece == null
        ? katPointEmpty(name)
        : katPointPiece(name, side(piece));
  }
}
