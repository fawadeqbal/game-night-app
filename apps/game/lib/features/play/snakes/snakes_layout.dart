import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/board_size.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// How big the board and the die are on a screen. The board takes all it can;
/// the die grows into what is left under it.
@immutable
final class SnakesLayout {
  const SnakesLayout._({required this.board, required this.die});

  factory SnakesLayout.of(BuildContext context) {
    final media = MediaQuery.of(context);
    final metrics = FrameMetrics.of(context);
    final board = BoardSize.of(context);
    final free = metrics.boardHeight(media) - board - BoardSize.lineOf(context);
    final under = free / 2 + FrameMetrics.underBoard - 10;
    return SnakesLayout._(
      board: board,
      die: smallestDie + under.clamp(0, _mostLift).floorToDouble(),
    );
  }

  static const double smallestDie = 62;
  static const double _mostLift = 30;

  final double board;
  final double die;
}
