import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/tic_tac_toe/tic_tac_toe_game.dart';
import 'package:game_night/features/play/tic_tac_toe/tic_tac_toe_hand.dart';
import 'package:game_night/features/play/tic_tac_toe/tic_tac_toe_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// What you play with, or on a phone that goes round, the player on turn.
class TicTacToeMine extends StatelessWidget {
  const TicTacToeMine(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final mine = table.view.snapshot.players.where(table.isMe).firstOrNull;
    final player = mine ?? table.playing;
    if (player == null) return const SizedBox.shrink();
    return BarFigure(
      figure: words.signOf(TicTacToeGame.stateOf(table).markOf(player.seat)),
      label: mine == null ? player.name : words.tttYourMark,
    );
  }
}

/// The middle of the bar: whose mark goes, and what there is to do.
class TicTacToeHint extends ConsumerWidget {
  const TicTacToeHint(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    ref.watch(ticTacToeHandProvider);
    final state = TicTacToeGame.stateOf(table);
    final onTurn = table.onTurn;
    if (onTurn == null) return const SizedBox.shrink();
    final cell = ref.read(ticTacToeHandProvider.notifier).on(table, state);
    // Your mark is on the board, so it is their turn from here.
    final after = cell == null ? null : state.position.marked(cell);
    if (after != null && (after.isFull || after.won != null)) {
      return const SizedBox.shrink();
    }
    final isMine = table.isMyTurn && after == null;
    final next = after == null
        ? onTurn
        : table.view.snapshot.players
                  .where((player) => player.seat != onTurn.seat)
                  .firstOrNull ??
              onTurn;
    final mark = (after ?? state.position).next;
    final sign = words.signOf(mark);
    return TurnTint(
      turn: TicTacToeGame.colorOf(mark),
      child: ValueListenableBuilder(
        valueListenable: table.clock,
        builder: (context, clock, child) => TurnClockEdge(
          clock: clock,
          isTimed: table.isTimed,
          radius: HintPill.radius,
          child: child!,
        ),
        child: HintPill(
          title: isMine ? words.tttPlace(sign) : words.turnOf(next.name),
          detail: isMine ? words.tttPlaceHint : words.katWait,
          isMine: isMine,
          picture: TicTacToeSign(mark, size: 34),
        ),
      ),
    );
  }
}
