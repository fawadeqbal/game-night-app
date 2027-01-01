import 'package:game_night/features/play/cards/card_side.dart';
import 'package:game_night/features/play/cards/card_table.dart';
import 'package:game_night/features/play/cards/card_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// What is said at a table of Call Break.
extension CallBreakWords on AppLocalizations {
  /// Points with their sign, such as "+4.1". The sign stays in front in Urdu too.
  String signed(int tenths) =>
      '${tenths > 0 ? '\u200E+' : ''}${GameKind.callBreak.scoreText(tenths)}';

  CardStory callBreakStory(
    PlayTable table,
    CallBreakState state, {
    CallBreakEvent? landed,
    int? seat,
  }) {
    const plain = StatusTone.plain;
    final view = table.view;
    final onTurn = state.turn;
    if (landed != null && seat != null) return _news(table, landed, seat);
    if (view.isPlaying && !view.hasStarted) {
      return (text: waitingForBoards, tone: plain);
    }
    if (onTurn == null || view.isShowing) return (text: null, tone: plain);
    final isMine = table.isMyTurn;
    if (state.isBidding) {
      return isMine
          ? (text: cbrCallLine, tone: StatusTone.mine)
          : (
              text: cbrCalls(CardSide.nameOf(table, onTurn) ?? you),
              tone: plain,
            );
    }
    if (crdLate(table) case final late?) return late;
    return isMine && state.trick.isEmpty
        ? (text: crdLead, tone: StatusTone.mine)
        : (text: null, tone: plain);
  }

  CardStory _news(PlayTable table, CallBreakEvent landed, int seat) {
    switch (landed) {
      case CallBreakSaid(:final tricks):
        final name = CardSide.nameOf(table, seat);
        return (
          text: name == null ? cbrSaidYou('$tricks') : cbrSaid(name, '$tricks'),
          tone: StatusTone.plain,
        );
      case CallBreakPlayed(:final winner?):
        final name = CardSide.nameOf(table, winner);
        return (
          text: name == null ? crdTakesYou : crdTakes(name),
          tone: name == null ? StatusTone.good : StatusTone.plain,
        );
      case CallBreakPlayed():
        return (text: null, tone: StatusTone.plain);
    }
  }

  /// How a hand of several went, for everyone.
  RoundCard callBreakHandOver(
    PlayTable table,
    CallBreakState state,
    List<CallBreakHand> hands,
    int? mine,
  ) {
    final own = mine == null ? null : hands[mine];
    String line(int seat) =>
        '${CardSide.nameOf(table, seat) ?? you} '
        '\u2066${hands[seat].won}/${hands[seat].bid} '
        '(${signed(hands[seat].points)})\u2069';
    return RoundCard(
      round: crdHandOf('${state.hand}', '${state.rules.hands}'),
      title: own == null
          ? crdHandDone
          : own.isMade
          ? cbrMade
          : cbrMissed,
      points: own == null ? null : signed(own.points),
      why: [for (var seat = 0; seat < hands.length; seat++) line(seat)]
          .join('\n'),
      isOnCloth: true,
      isMine: own?.isMade ?? false,
    );
  }
}
