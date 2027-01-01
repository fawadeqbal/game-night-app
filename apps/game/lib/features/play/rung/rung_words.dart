import 'package:game_night/features/play/cards/card_side.dart';
import 'package:game_night/features/play/cards/card_table.dart';
import 'package:game_night/features/play/cards/card_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// What is said at a table of Rung.
extension RungWords on AppLocalizations {
  /// What just happened, or else how it stands.
  CardStory rungStory(
    PlayTable table,
    RungState state, {
    RungEvent? landed,
    int? seat,
  }) {
    const plain = StatusTone.plain;
    final view = table.view;
    final onTurn = state.turn;
    if (landed != null && seat != null) return _rungNews(table, landed, seat);
    if (view.isPlaying && !view.hasStarted) {
      return (text: waitingForBoards, tone: plain);
    }
    if (onTurn == null || view.isShowing) return (text: null, tone: plain);
    final isMine = table.isMyTurn;
    final name = CardSide.nameOf(table, onTurn);
    if (state.trumps == null) {
      return isMine
          ? (text: rngChooseLine, tone: StatusTone.mine)
          : (text: rngChooses(name ?? you), tone: plain);
    }
    if (crdLate(table) case final late?) return late;
    if (state.trick.isEmpty && state.pile > 0) {
      return (text: rngPile(state.pile), tone: plain);
    }
    if (isMine && state.trick.isEmpty) {
      return (text: crdLead, tone: StatusTone.mine);
    }
    return (text: null, tone: plain);
  }

  CardStory _rungNews(PlayTable table, RungEvent landed, int seat) {
    switch (landed) {
      case RungCalled(:final trumps):
        final name = CardSide.nameOf(table, seat);
        return (
          text: name == null
              ? rngCalledYou(suitName(trumps))
              : rngCalled(name, suitName(trumps)),
          tone: StatusTone.plain,
        );
      case RungPlayed(:final winner?, :final took):
        final name = CardSide.nameOf(table, winner);
        return (
          text: took > 1
              ? name == null
                    ? rngTookYou(took)
                    : rngTook(took, name)
              : name == null
              ? crdTakesYou
              : crdTakes(name),
          tone: name == null ? StatusTone.good : StatusTone.plain,
        );
      case RungPlayed():
        return (text: null, tone: StatusTone.plain);
    }
  }

  PopText? rungPop(PlayTable table, RungEvent landed, int? mine) =>
      switch (landed) {
        RungCalled(:final trumps) => PopText(
          rngIs(suitName(trumps)),
          PopKind.big,
        ),
        RungPlayed(:final hand?, isOver: true) => PopText(
          hand.isKot ? rngKot : rungTeam(table, hand.winner, mine),
          PopKind.big,
          detail: crdTrickScore(
            '${hand.won[hand.winner]}',
            '${hand.won[1 - hand.winner]}',
          ),
        ),
        _ => null,
      };

  /// "Your team wins!", or by their names.
  String rungTeam(PlayTable table, int team, int? mine) =>
      mine != null && RungState.teamOf(mine) == team
      ? resultTeamWins
      : resultWinMany(
          [
            for (final seat in [team, team + RungState.teams])
              CardSide.playerIn(table, seat).name,
          ].join(' & '),
        );

  /// How a hand of several ended.
  RoundCard rungHandOver(
    PlayTable table,
    RungState state,
    RungHand hand,
    int? mine,
  ) {
    final RungHand(:winner, :won, :caller, :isKot) = hand;
    final isCallers = RungState.teamOf(caller) == winner;
    final next = !isCallers
        ? (caller + 1) % RungState.players
        : isKot
        ? RungState.partnerOf(caller)
        : caller;
    final name = CardSide.nameOf(table, next);
    return RoundCard(
      round: crdHand('${state.hand}'),
      title: rungTeam(table, winner, mine),
      points: '\u200E+${hand.points[winner]}',
      why: [
        if (isKot) rngKot,
        crdTrickScore('${won[winner]}', '${won[1 - winner]}'),
      ].join(' '),
      next: name == null ? rngNextYou : rngNext(name),
      isOnCloth: true,
      isMine: mine != null && RungState.teamOf(mine) == winner,
    );
  }
}
