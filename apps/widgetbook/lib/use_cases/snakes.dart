import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// The die that is a button: waiting for a tap, waiting for the last roll to
/// be done, and someone else's.
Widget dieButtonUseCase(BuildContext context) => OnFelt(
  children: [
    TurnClockEdge(
      clock: const Countdown(
        left: Duration(seconds: 9),
        whole: Duration(seconds: 15),
        isRunning: false,
      ),
      radius: 92 * .28,
      child: DieButton(
        label: 'Roll the die',
        value: 5,
        size: 92,
        isMine: true,
        onPressed: () {},
      ),
    ),
    const Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x18,
      children: [
        DieButton(label: 'Roll the die', value: 6, size: 62, isMine: true),
        DieButton(label: 'Sara is rolling', value: 2, size: 62),
      ],
    ),
  ],
);

/// What just happened, under a board.
Widget statusPillUseCase(BuildContext context) => const OnFelt(
  children: [
    StatusPill('Your turn · tap the die to roll', tone: StatusTone.mine),
    StatusPill('Sara rolled *4*'),
    StatusPill('You climbed from *2* to *23*', tone: StatusTone.good),
    StatusPill('You slid from *17* down to *7*', tone: StatusTone.bad),
    StatusPill('You need exactly *2* to finish', tone: StatusTone.warning),
  ],
);

/// The hard board with pawns alone, together and on the top row.
Widget snakesBoardUseCase(BuildContext context) => Center(
  child: SizedBox.square(
    dimension: 340,
    child: SnakesBoardView(
      level: SnakesLevel.hard,
      start: 'START',
      isMyTurn: true,
      pawns: [
        for (final (seat, square) in const [98, 34, 34, 34, 7].indexed)
          SnakesPawn(
            seat: seat,
            square: square,
            color: GameAvatar.colors[seat],
            tag: seat == 0 ? 'YOU' : null,
            isMine: seat == 0,
            isOnTurn: seat == 0,
          ),
      ],
    ),
  ),
);
