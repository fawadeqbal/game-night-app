import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/call_break/call_break_game.dart';
import 'package:game_night/features/play/call_break/call_break_words.dart';
import 'package:game_night/features/play/cards/card_side.dart';
import 'package:game_night/features/play/cards/trick_board.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The table of Call Break: the trick in the middle, and the calls to choose
/// from before the first one.
class CallBreakBoard extends StatelessWidget {
  const CallBreakBoard(this.table, {super.key});

  final PlayTable table;

  static TrickMove moveOf(RoomEvent move) =>
      switch (CallBreakEvent.fromMap(move.data)) {
        CallBreakSaid(:final isAuto) => (
          card: null,
          winner: null,
          isHandOver: false,
          isOver: false,
          isAuto: isAuto,
        ),
        CallBreakPlayed(
          :final card,
          :final winner,
          :final hands,
          :final isOver,
          :final isAuto,
        ) =>
          (
            card: card,
            winner: winner,
            isHandOver: hands != null,
            isOver: isOver,
            isAuto: isAuto,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = CallBreakGame.stateOf(table);
    final mine = CardSide.of(table, TrickBoard.seats).mine;
    return TrickBoard(
      table: table,
      moveOf: moveOf,
      stand: (
        trick: state.trick,
        lead: state.lead,
        trumps: CallBreakState.trumps,
        hand: state.handOf(mine),
        allowed: table.isMyTurn ? state.allowed : null,
      ),
      onCard: (card) => table.onPlay(CallBreakPlay(card)),
      storyOf: (landed) => words.callBreakStory(
        table,
        state,
        landed: landed == null ? null : CallBreakEvent.fromMap(landed.data),
        seat: landed?.seat,
      ),
      popOf: (landed) => switch (CallBreakEvent.fromMap(landed.data)) {
        CallBreakPlayed(:final hands?, isOver: true) when mine != null =>
          PopText(
            words.signed(hands[mine].points),
            PopKind.big,
            detail: hands[mine].isMade ? words.cbrMade : words.cbrMissed,
          ),
        _ => null,
      },
      overOf: (move) => switch (CallBreakEvent.fromMap(move.data)) {
        CallBreakPlayed(:final hands?, isOver: false) =>
          words.callBreakHandOver(table, state, hands, mine),
        _ => null,
      },
      panel: state.isBidding && table.canPlay
          ? ChoiceKeys(
              title: words.cbrCall,
              keys: {
                for (
                  var n = CallBreakState.leastBid;
                  n <= CallBreakState.mostBid;
                  n++
                )
                  n: (Text('$n'), words.crdTricks(n)),
              },
              onChosen: (n) => table.onPlay(CallBreakBid(n)),
            )
          : null,
    );
  }
}
