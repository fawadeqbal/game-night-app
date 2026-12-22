import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/widgets/looping.dart';

/// `.dload`: two dice that roll, one after the other. Whatever loads, sends or
/// refreshes shows these, from the start screen to a small button.
class RollingDice extends StatelessWidget {
  const RollingDice({this.size = 30, this.turn, super.key});

  /// Of one die.
  final double size;

  /// Where they are in their roll, from 0 to 1. They go on by themselves when
  /// this is left out.
  final double? turn;

  /// In a button or a line of text.
  static const double small = 14;

  static const _period = Duration(milliseconds: 1100);

  @override
  Widget build(BuildContext context) {
    Widget dice(Animation<double> turn) => CustomPaint(
      size: _DicePainter.grid * (size / _DicePainter.die),
      painter: _DicePainter(turn),
    );
    return switch (turn) {
      final turn? => dice(AlwaysStoppedAnimation(turn)),
      null => Looping(period: _period, builder: (_, turn) => dice(turn)),
    };
  }
}

class _DicePainter extends CustomPainter {
  _DicePainter(this.turn) : super(repaint: turn);

  final Animation<double> turn;

  /// The web's sizes. Everything is drawn on this grid.
  static const double die = 30;
  static const double _gap = 10;
  static const grid = Size(die * 2 + _gap, 44);

  static const double _hop = 12;
  static const double _behind = .18 / 1.1;
  static const _edge = Color(0x1F000000);
  static const _shadow = Color(0x40000000);
  static const _pips = [
    [Offset.zero, Offset(-8, -8), Offset(8, 8)],
    [Offset.zero, Offset(-8, -8), Offset(8, 8), Offset(-8, 8), Offset(8, -8)],
  ];

  /// `@keyframes dl`: how high it is and how far round, from 0 to 1.
  static ({double up, double round}) _at(double t) {
    double ease(double from, double to) =>
        Curves.easeInOut.transform((t - from) / (to - from));
    if (t <= 0 || t >= .7) return (up: 0, round: 0);
    if (t < .4) return (up: ease(0, .4), round: ease(0, .4) / 2);
    return (up: 1 - ease(.4, .7), round: .5 + ease(.4, .7) / 2);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / grid.width);
    final box = Rect.fromCircle(center: Offset.zero, radius: die / 2);
    final shape = RRect.fromRectAndRadius(box, const Radius.circular(8));
    final shadow = cssShadow(0, 4, 8, _shadow);
    for (final (i, pips) in _pips.indexed) {
      final (:up, :round) = _at(turn.value - i * _behind);
      canvas
        ..save()
        ..translate(die / 2 + i * (die + _gap), grid.height / 2 - up * _hop)
        ..drawRRect(shape.shift(shadow.offset), shadow.toPaint())
        ..rotate(round * 2 * math.pi)
        ..clipRRect(shape)
        ..drawRect(box, Paint()..color = GameColors.die)
        ..drawPath(
          Path.combine(
            PathOperation.difference,
            Path()..addRect(box),
            Path()..addRRect(shape.shift(const Offset(0, -3))),
          ),
          Paint()..color = _edge,
        );
      for (final pip in pips) {
        canvas.drawCircle(pip, 3.5, Paint()..color = GameColors.pip);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_DicePainter old) => old.turn != turn;
}
