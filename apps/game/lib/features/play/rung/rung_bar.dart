import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/cards/card_hint.dart';
import 'package:game_night/features/play/cards/card_side.dart';
import 'package:game_night/features/play/cards/card_words.dart';
import 'package:game_night/features/play/cards/trick_board.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/rung/rung_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// How both teams stand, the own one first.
class RungTally extends StatelessWidget {
  const RungTally(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = RungGame.stateOf(table);
    final mine = CardSide.of(table, TrickBoard.seats).mine ?? 0;
    final team = RungState.teamOf(mine);
    String both(List<int> of) => '${of[team]} : ${of[1 - team]}';
    return TallyPill([
      (words.crdTricksLabel, both(state.won)),
      if (state.rules.target > 0)
        (words.toPoints('${state.rules.target}'), both(state.points)),
    ]);
  }
}

/// The suit that beats the others.
class RungTrumps extends StatelessWidget {
  const RungTrumps(this.table, {super.key});

  final PlayTable table;

  static const double _size = 30;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final trumps = RungGame.stateOf(table).trumps;
    return Semantics(
      label: trumps == null ? null : words.rngIs(words.suitName(trumps)),
      child: trumps == null
          ? BarFigure(figure: '–', label: words.gameRung)
          : BarPicture(
              picture: SuitSign(trumps, size: _size),
              label: words.gameRung,
            ),
    );
  }
}

class RungHint extends StatelessWidget {
  const RungHint(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = RungGame.stateOf(table);
    final suit = Trick(state.trick).suit;
    final isCalling = state.trumps == null;
    return CardHint(
      table,
      title: isCalling ? words.rngChoose : words.yourTurn,
      detail: isCalling
          ? words.rngChooseHint
          : suit == null
          ? words.crdAny
          : words.crdLed(words.suitName(suit)),
      waiting: isCalling ? words.rngWaitCall : null,
    );
  }
}
