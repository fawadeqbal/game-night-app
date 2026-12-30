import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/board_size.dart';
import 'package:game_night/features/play/carrom/carrom_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Where the board and its line are: the line under the board, or in the right
/// panel while the phone lies on its side.
class CarromPlace extends StatelessWidget {
  const CarromPlace({
    required this.size,
    required this.board,
    required this.line,
    super.key,
  });

  /// The board's side.
  final double size;

  /// As wide as it may be, with the board in its middle.
  final Widget board;
  final Widget line;

  /// The line, laid out for where it goes.
  static StatusPill pillOf(BuildContext context, CarromStory line) {
    final (:text, :tone) = line;
    return Sideways.of(context, beside: carromBeside) == null
        ? StatusPill(text, tone: tone)
        : StatusPill.card(text, tone: tone);
  }

  @override
  Widget build(BuildContext context) {
    final sideways = Sideways.of(context, beside: carromBeside);
    if (sideways == null) {
      return Column(
        children: [
          const Spacer(),
          SizedBox(height: size, child: board),
          const SizedBox(height: BoardSize.gap),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: FrameMetrics.of(context).pad,
            ),
            child: line,
          ),
          const Spacer(),
        ],
      );
    }
    return Stack(
      children: [
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: sideways.cell,
          child: Center(
            child: SizedBox(height: size, child: board),
          ),
        ),
        Positioned(
          right: FrameMetrics.of(context).pad,
          top: sideways.lineTop,
          bottom: Sideways.hud,
          width: sideways.panel,
          child: Center(child: line),
        ),
      ],
    );
  }
}
