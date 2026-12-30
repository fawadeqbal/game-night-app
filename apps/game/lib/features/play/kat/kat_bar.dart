import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/play/kat/kat_game.dart';
import 'package:game_night/features/play/kat/kat_hand.dart';
import 'package:game_night/features/play/kat/kat_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// How many pieces you still have to place, and after that how many are on
/// the board.
class KatCount extends ConsumerWidget {
  const KatCount(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    ref.watch(katHandProvider);
    final state = KatGame.stateOf(table);
    final hand = ref.read(katHandProvider.notifier).on(table, state);
    final mine = table.view.snapshot.players.where(table.isMe).firstOrNull;
    final side = mine == null ? state.position.side : state.sideOf(mine.seat);
    // A piece that was just put down has left the hand.
    final isPlaced =
        hand.move != null &&
        hand.move!.from == null &&
        side == state.position.side;
    final left = state.position.handOf(side) - (isPlaced ? 1 : 0);
    return BarFigure(
      figure: '${left > 0 ? left : countBits(state.position.of(side))}',
      label: left > 0 ? words.katToPlace : words.katOnBoard,
    );
  }
}

/// The middle of the bar: whose piece goes, and what there is to do.
class KatHint extends ConsumerWidget {
  const KatHint(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    ref.watch(katHandProvider);
    final state = KatGame.stateOf(table);
    final onTurn = table.onTurn;
    if (onTurn == null) return const SizedBox.shrink();
    final hand = ref.read(katHandProvider.notifier).on(table, state);
    // Your move is on the board, so it is their turn from here.
    final isMine = table.isMyTurn && !hand.isWhole;
    final next = table.isMyTurn && hand.isWhole
        ? table.view.snapshot.players
              .where((player) => player.seat != onTurn.seat)
              .firstOrNull
        : onTurn;
    final (title, detail) = isMine
        ? words.hintOf(state, hand)
        : (words.turnOf(next?.name ?? onTurn.name), words.katWait);
    final side = state.position.side;
    final goes = table.isMyTurn && hand.isWhole ? side.other : side;
    return TurnTint(
      turn: KatGame.colorOf(goes),
      child: ValueListenableBuilder(
        valueListenable: table.clock,
        builder: (context, clock, child) => TurnClockEdge(
          clock: clock,
          isTimed: table.isTimed,
          radius: HintPill.radius,
          child: child!,
        ),
        child: HintPill(
          title: title,
          detail: detail,
          isMine: isMine,
          picture: KatPiece(goes, size: 34),
        ),
      ),
    );
  }
}
