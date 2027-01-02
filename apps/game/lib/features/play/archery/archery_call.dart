import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/archery/archery_aim.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/turn_call.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Calls out every new turn, and where the target went when it moved.
class ArcheryCall extends StatelessWidget {
  const ArcheryCall(this.table, this.state, {super.key});

  final PlayTable table;
  final ArcheryState state;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final onTurn = table.onTurn;
    if (onTurn == null) return const SizedBox.shrink();
    final whose = table.isYou ? words.yourTurn : words.turnOf(onTurn.name);
    final metres = words.arcMetres('${state.target.distance}');
    final isNew = state.arrow == 1 && onTurn.seat == state.first;
    return TurnCall(
      turn: archeryTurnOf(table, state),
      isMine: table.isMyTurn,
      isFirst: isNew && state.round == 1 && !state.isDeciding,
      title: state.isDeciding && state.arrow == 1
          ? words.arcDecider
          : isNew
          ? metres
          : whose,
      detail: state.isDeciding
          ? words.arcDeciderNote
          : !isNew
          ? words.arcArrowOf('${state.arrow}', '${ArcheryState.arrowsInRound}')
          : state.round == 1
          ? whose
          : words.arcMovesBack,
    );
  }
}
