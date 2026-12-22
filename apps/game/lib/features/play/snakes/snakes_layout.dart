import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// How big the board and the die are on a screen. The board takes all it can;
/// the die grows into what is left under it.
@immutable
final class SnakesLayout {
  const SnakesLayout._({required this.board, required this.die});

  factory SnakesLayout.of(BuildContext context) {
    final media = MediaQuery.of(context);
    final metrics = FrameMetrics.of(context);
    final line = StatusPill.heightIn(context) + gap;
    final height = metrics.boardHeight(media);
    final width = media.size.width - 2 * metrics.pad - media.padding.horizontal;
    final board = math.max(_smallest, math.min(width, height - line));
    final under = (height - board - line) / 2 + FrameMetrics.underBoard - 10;
    return SnakesLayout._(
      board: board.floorToDouble(),
      die: smallestDie + under.clamp(0, _mostLift).floorToDouble(),
    );
  }

  /// Between the board and the line under it.
  static const double gap = 8;
  static const double smallestDie = 62;
  static const double _mostLift = 30;
  static const double _smallest = 200;

  final double board;
  final double die;
}
