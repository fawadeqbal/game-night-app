import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// The board of nine with a piece chosen, where it can go and what can be
/// taken.
Widget katBoardUseCase(BuildContext context) => Center(
  child: SizedBox.square(
    dimension: 340,
    child: KatBoardView(
      board: KatBoard.of(9),
      pieces: (_bits(const [0, 1, 12, 7]), _bits(const [4, 9, 17])),
      bottom: KatSide.light,
      isMyTurn: true,
      marks: (
        open: _bits(const [2]),
        movable: _bits(const [1, 7, 12]),
        takeable: _bits(const [4, 9, 17]),
        chosen: 1,
      ),
      labelOf: (point) => 'Point $point',
    ),
  ),
);

int _bits(List<int> points) =>
    points.fold(0, (bits, point) => bits | 1 << point);

/// What there is to do, for you and for the other player.
Widget hintPillUseCase(BuildContext context) => const OnFelt(
  children: [
    HintPill(
      title: 'Place a piece',
      detail: 'Tap an empty point',
      isMine: true,
      picture: KatPiece(KatSide.light),
    ),
    HintPill(
      title: "Sara's turn",
      detail: 'Waiting for their move',
      isMine: false,
      picture: KatPiece(KatSide.dark),
    ),
  ],
);

/// The other player asks something in the middle of a game.
Widget questionBarUseCase(BuildContext context) => OnFelt(
  children: [
    QuestionBar(
      text: 'Sara offers a draw',
      yes: 'Accept',
      no: 'No',
      onYes: () {},
      onNo: () {},
    ),
  ],
);
