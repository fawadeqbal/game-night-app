import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// The place of a die that is a button, in the middle of the bar. With room to
/// spare under the board it rises out of the bar and is bigger. The time runs
/// round it.
class BarDie extends StatelessWidget {
  const BarDie(
    this.table, {
    required this.size,
    required this.smallest,
    required this.builder,
    super.key,
  });

  final PlayTable table;

  /// How big the die is without a clock, and how big it is at the least.
  final double size;
  final double smallest;

  /// Gets how big the die is.
  final Widget Function(BuildContext context, double size) builder;

  /// How much further out than the die the clock goes, at each side. The die
  /// gives up the rest of the room for it.
  static const double _out = 6;

  /// How far the clock may reach over the bar when the board leaves nothing
  /// free, so that it stays clear of the line under the board.
  static const double _over = 7;

  @override
  Widget build(BuildContext context) {
    final isTimed = table.isTimed;
    final most = FrameMetrics.of(context).hudCenter + _over + size - smallest;
    final whole = isTimed ? math.min(size + 2 * _out, most) : size;
    final die = isTimed ? whole - 2 * TurnClockEdge.lane : size;
    return SizedBox(
      width: whole,
      height: isTimed ? smallest + 2 * FrameMetrics.hudOver : smallest,
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        minWidth: whole,
        maxWidth: whole,
        minHeight: whole,
        maxHeight: whole,
        child: ValueListenableBuilder(
          valueListenable: table.clock,
          builder: (context, clock, child) => TurnClockEdge(
            clock: clock,
            isTimed: isTimed,
            radius: die * .28,
            child: child!,
          ),
          child: Builder(builder: (context) => builder(context, die)),
        ),
      ),
    );
  }
}
