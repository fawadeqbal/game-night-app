import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// Your turn, with a dot in every square you can take.
Widget ticTacToeBoardUseCase(BuildContext context) =>
    const _Board('120010000', isOpen: true);

/// Three in a row, struck through.
Widget ticTacToeWinUseCase(BuildContext context) => const _Board('122010001');

/// What there is to do, for you and for the other player.
Widget ticTacToeHintUseCase(BuildContext context) => const OnFelt(
  children: [
    HintPill(
      title: 'Place your X',
      detail: 'Tap an empty square',
      isMine: true,
      picture: TicTacToeSign(TicTacToeMark.x, size: 34),
    ),
    HintPill(
      title: "Sara's turn",
      detail: 'Waiting for their move',
      isMine: false,
      picture: TicTacToeSign(TicTacToeMark.o, size: 34),
    ),
  ],
);

class _Board extends StatelessWidget {
  const _Board(this.marks, {this.isOpen = false});

  /// One character a square: 0 empty, 1 X, 2 O.
  final String marks;
  final bool isOpen;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox.square(
      dimension: 340,
      child: TicTacToeBoardView(
        position: TicTacToePosition.fromText(marks),
        isMyTurn: isOpen,
        onTap: isOpen ? (_) {} : null,
        labelOf: (cell) => 'Square $cell',
      ),
    ),
  );
}
