import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/cards/card_side.dart';
import 'package:game_night/features/play/cards/card_words.dart';
import 'package:game_night/features/play/cards/trick_board.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/rung/rung_game.dart';
import 'package:game_night/features/play/rung/rung_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// The table of Rung: the trick in the middle, partners across from each
/// other, and the suits to choose from.
class RungBoard extends StatelessWidget {
  const RungBoard(this.table, {super.key});

  final PlayTable table;

  static TrickMove moveOf(RoomEvent move) =>
      switch (RungEvent.fromMap(move.data)) {
        RungCalled(:final isAuto) => (
          card: null,
          winner: null,
          isHandOver: false,
          isOver: false,
          isAuto: isAuto,
        ),
        RungPlayed(
          :final card,
          :final winner,
          :final hand,
          :final isOver,
          :final isAuto,
        ) =>
          (
            card: card,
            winner: winner,
            isHandOver: hand != null,
            isOver: isOver,
            isAuto: isAuto,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = RungGame.stateOf(table);
    final mine = CardSide.of(table, TrickBoard.seats).mine;
    final trumps = state.trumps;
    return TrickBoard(
      table: table,
      moveOf: moveOf,
      stand: (
        trick: state.trick,
        lead: state.lead,
        trumps: trumps,
        hand: state.handOf(mine),
        allowed: table.isMyTurn ? state.allowed : null,
      ),
      onCard: (card) => table.onPlay(RungPlay(card)),
      badges: {if (trumps != null) state.caller: SuitSign(trumps)},
      tags: {
        if (mine != null && !table.isShared)
          RungState.partnerOf(mine): words.ludoPartner,
      },
      storyOf: (landed) => words.rungStory(
        table,
        state,
        landed: landed == null ? null : RungEvent.fromMap(landed.data),
        seat: landed?.seat,
      ),
      popOf: (landed) =>
          words.rungPop(table, RungEvent.fromMap(landed.data), mine),
      overOf: (move) => switch (RungEvent.fromMap(move.data)) {
        RungPlayed(:final hand?, isOver: false) => words.rungHandOver(
          table,
          state,
          hand,
          mine,
        ),
        _ => null,
      },
      panel: trumps == null && table.canPlay
          ? ChoiceKeys(
              title: words.rngChoose,
              keys: {
                for (final suit in CardSuit.values)
                  suit: (
                    SuitSign(suit, size: 32, isBare: true),
                    words.suitName(suit),
                  ),
              },
              onChosen: (suit) => table.onPlay(RungCall(suit)),
            )
          : null,
    );
  }
}
