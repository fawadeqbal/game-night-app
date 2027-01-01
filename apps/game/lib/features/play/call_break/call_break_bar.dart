import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/call_break/call_break_game.dart';
import 'package:game_night/features/play/cards/card_hint.dart';
import 'package:game_night/features/play/cards/card_side.dart';
import 'package:game_night/features/play/cards/card_words.dart';
import 'package:game_night/features/play/cards/trick_board.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

int _mine(PlayTable table) => CardSide.of(table, TrickBoard.seats).mine ?? 0;

/// Which hand it is, and this player's score.
class CallBreakTally extends StatelessWidget {
  const CallBreakTally(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = CallBreakGame.stateOf(table);
    final score = state.at(_mine(table))?.score ?? 0;
    return TallyPill([
      (words.crdHandLabel, '${state.hand}/${state.rules.hands}'),
      (words.crdScoreLabel, GameKind.callBreak.scoreText(score)),
    ]);
  }
}

/// The tricks they took of those they called.
class CallBreakMine extends StatelessWidget {
  const CallBreakMine(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = CallBreakGame.stateOf(table);
    final mine = _mine(table);
    return BarFigure(
      figure: '\u200E${state.won[mine]}/${state.bids[mine] ?? '–'}',
      label: words.crdTricksLabel,
    );
  }
}

class CallBreakHint extends StatelessWidget {
  const CallBreakHint(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = CallBreakGame.stateOf(table);
    final suit = Trick(state.trick).suit;
    return CardHint(
      table,
      title: state.isBidding ? words.cbrCallTitle : words.yourTurn,
      detail: state.isBidding
          ? words.cbrCallHint
          : suit == null
          ? words.crdAny
          : words.crdLed(words.suitName(suit)),
      waiting: state.isBidding ? words.cbrWaitCall : null,
    );
  }
}
