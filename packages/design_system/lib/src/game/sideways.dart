import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/game/frame_metrics.dart';
import 'package:gn_design_system/src/tokens/breakpoints.dart';

/// How a game lies on a phone that is held sideways: the board in the middle
/// as high as the screen, what stands beside it, and a panel at either end.
///
/// The left panel has the table's name and the players. The right one has the
/// room strip at the top, the line that is under the board otherwise in its
/// middle, and the bottom bar at its foot.
@immutable
final class Sideways {
  const Sideways._({
    required this.board,
    required this.panel,
    required this.cell,
    required this.cellLeft,
    required this.lineTop,
  });

  /// Null while the phone is upright, or the screen is as high as a tablet's.
  /// [beside] is what stands at each side of the board.
  static Sideways? of(BuildContext context, {required double beside}) {
    final media = MediaQuery.of(context);
    final size = media.size;
    if (size.width <= size.height || size.height > Breakpoints.shortLandscape) {
      return null;
    }
    final m = FrameMetrics.of(context);
    final width = size.width - media.padding.horizontal;
    final height = size.height - media.padding.vertical - 2 * gap;
    final free = width - 2 * (m.pad + gap + beside);
    final board = math
        .max(_leastBoard, math.min(height, free - 2 * _leastPanel))
        .floorToDouble();
    final cell = board + 2 * beside;
    return Sideways._(
      board: board,
      panel: math.min(_widestPanel, (free - board) / 2),
      cell: cell,
      cellLeft: (width - cell) / 2,
      lineTop: m.room + m.rowGap,
    );
  }

  /// Over and under everything, and between the board and the panels.
  static const double gap = 8;

  /// How high the bottom bar is at the foot of its panel.
  static const double hud = 132;

  static const double _leastBoard = 180;
  static const double _leastPanel = 150;
  static const double _widestPanel = 260;

  /// The board's side, and how wide a panel is.
  final double board;
  final double panel;

  /// The board with what stands beside it, and where that begins.
  final double cell;
  final double cellLeft;

  /// Where the line's place begins in the right panel. It ends at the [hud].
  final double lineTop;
}

/// Round what is in a panel of a [Sideways] frame, which lays itself out for
/// a narrow place.
class FramePanel extends InheritedWidget {
  const FramePanel({required super.child, super.key});

  static bool isRound(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FramePanel>() != null;

  @override
  bool updateShouldNotify(FramePanel old) => false;
}
