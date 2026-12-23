import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// A four just rolled: one piece can send another back.
Widget ludoBoardUseCase(BuildContext context) => Center(
  child: SizedBox(
    width: 360,
    child: LudoBoardView(
      look: LudoLook.classic,
      labelOf: (piece) => 'Piece ${piece + 1}',
      onTap: (_) {},
      state: const LudoState(
        rules: LudoRules(),
        turn: 0,
        die: 4,
        seats: [
          LudoSeat(seat: 0, corner: 0, pieces: [-1, 18, 30, 56]),
          LudoSeat(seat: 1, corner: 1, pieces: [9, 9, -1, 53]),
          LudoSeat(seat: 2, corner: 2, pieces: [0, -1, 56, 56]),
          LudoSeat(seat: 3, corner: 3, pieces: [-1, 5, 5, 5]),
        ],
      ),
    ),
  ),
);

/// Players beside their corners: on turn, a partner and one who left.
Widget cornerSeatsUseCase(BuildContext context) => OnFelt(
  children: [
    for (final (at, name, home, tag, state) in const [
      (0, 'You', 1, null, SeatState.active),
      (2, 'Zoya', 2, 'Partner', SeatState.waiting),
      (3, 'Omar', 0, null, SeatState.out),
    ])
      CornerSeat(
        SeatInfo(
          name: name,
          color: GameAvatar.colors[at],
          me: at == 0,
          state: state,
        ),
        home: home,
        pieces: 4,
        color: LudoColors.corners[at],
        tag: tag,
        isRight: at > 1,
      ),
  ],
);

/// The die of each table, and one in the air.
Widget ludoDiceUseCase(BuildContext context) => OnFelt(
  children: [
    Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x18,
      children: [
        for (final (at, look) in LudoLook.values.indexed)
          LudoDie(look: look, value: 6 - at, size: 62),
      ],
    ),
    const LudoDie(look: LudoLook.classic, value: 1, size: 62, isRolling: true),
  ],
);
