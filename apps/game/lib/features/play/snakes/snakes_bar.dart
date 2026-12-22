import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/snakes/snakes_game.dart';
import 'package:game_night/features/play/snakes/snakes_layout.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Where your own pawn is, or on a phone that goes round, the pawn of the
/// player on turn. And how much time is left.
class SnakesSquare extends StatelessWidget {
  const SnakesSquare(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final mine = table.view.snapshot.players.where(table.isMe).firstOrNull;
    final player = mine ?? table.onTurn;
    if (player == null) return const SizedBox.shrink();
    final square = SnakesGame.stateOf(table).at(player.seat)?.square ?? 0;
    return BarFigure(
      figure: square == 0 ? words.snkStart : '$square',
      label: mine == null ? player.name : words.snkSquare,
      isLabelFirst: true,
    );
  }
}

/// The die in the middle of the bar, which is the button. With room to spare
/// under the board it rises out of the bar and is bigger.
class SnakesDie extends ConsumerWidget {
  const SnakesDie(this.table, {super.key});

  final PlayTable table;

  /// The die lies like this before anyone has rolled.
  static const _atRest = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final onTurn = table.onTurn;
    final last = table.view.last;
    final size = SnakesLayout.of(context).die;
    return SizedBox.square(
      dimension: SnakesLayout.smallestDie,
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        minWidth: size,
        maxWidth: size,
        minHeight: size,
        maxHeight: size,
        child: ValueListenableBuilder(
          valueListenable: table.clock,
          builder: (context, clock, child) =>
              TurnClockEdge(clock: clock, radius: size * .28, child: child!),
          child: DieButton(
            label: table.isMyTurn || onTurn == null
                ? words.snkRollDie
                : words.isRolling(onTurn.name),
            value: last == null
                ? _atRest
                : SnakesRoll.fromMap(last.data).move.face,
            size: size,
            throwId: last?.id,
            isRolling: table.view.isThrowing,
            isMine: table.isMyTurn,
            skin: ref.watch(
              playerDiceProvider(
                (table.view.isThrowing ? null : last?.userId) ??
                    onTurn?.userId ??
                    '',
              ),
            ),
            onPressed: table.canPlay ? table.onPlay : null,
          ),
        ),
      ),
    );
  }
}
