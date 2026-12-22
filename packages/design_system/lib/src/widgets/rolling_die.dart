import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/game/die_face.dart';
import 'package:gn_design_system/src/looks/dice_skin.dart';
import 'package:gn_design_system/src/looks/worn_dice.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/widgets/looping.dart';

/// A die that rolls. Whatever loads, sends or refreshes shows this one, in the
/// size of its place and in the player's own dice.
class RollingDie extends StatelessWidget {
  const RollingDie({this.size = area, this.turn, super.key});

  /// Of its side.
  final double size;

  /// Where it is in its roll, from 0 to 1. It goes on by itself when this is
  /// left out.
  final double? turn;

  /// In a button or a line of text.
  static const double small = 18;

  /// Where part of a page comes.
  static const double area = 34;

  /// Where a whole screen comes.
  static const double page = 48;

  static const _period = Duration(milliseconds: 900);

  @override
  Widget build(BuildContext context) {
    final skin = WornDice.of(context);
    Widget die(Animation<double> turn) => CustomPaint(
      size: _DiePainter.grid * (size / _DiePainter.die),
      painter: _DiePainter(turn, skin),
    );
    return switch (turn) {
      final turn? => die(AlwaysStoppedAnimation(turn)),
      null => Looping(period: _period, builder: (_, turn) => die(turn)),
    };
  }
}

class _DiePainter extends CustomPainter {
  _DiePainter(this.turn, this.skin)
    : super(repaint: Listenable.merge([turn, skin.art]));

  final Animation<double> turn;
  final DiceSkin skin;

  /// The web's sizes. Everything is drawn on this grid.
  static const double die = 30;
  static const grid = Size(die, 44);

  static const double _hop = 12;
  static const _edge = Color(0x1F000000);
  static const _shadow = Color(0x40000000);
  static const _pips = [
    Offset.zero, Offset(-8, -8), Offset(8, 8), Offset(-8, 8), Offset(8, -8), //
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
    final (:up, :round) = _at(turn.value);
    canvas
      ..translate(die / 2, grid.height / 2 - up * _hop)
      ..drawRRect(shape.shift(shadow.offset), shadow.toPaint())
      ..rotate(round * 2 * math.pi)
      ..clipRRect(shape);
    if (skin.art?.image case final faces?) {
      DieFacePainter.drawArt(canvas, faces, 5, box);
      return;
    }
    canvas
      ..drawRect(box, skin.paintFor(box))
      ..drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(box),
          Path()..addRRect(shape.shift(const Offset(0, -3))),
        ),
        Paint()..color = _edge,
      );
    for (final pip in _pips) {
      canvas.drawCircle(pip, 3.5, Paint()..color = skin.pip);
    }
  }

  @override
  bool shouldRepaint(_DiePainter old) => old.turn != turn || old.skin != skin;
}
