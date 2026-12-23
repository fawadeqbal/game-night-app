import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/ludo/ludo_film.dart';

/// The die of a Ludo board, from pictures of a real one. It turns through the
/// air while [isRolling], and lands on [value].
class LudoDie extends StatefulWidget {
  const LudoDie({
    required this.look,
    required this.value,
    required this.size,
    this.throwId,
    this.isRolling = false,
    super.key,
  });

  final LudoLook look;
  final int value;
  final double size;

  /// Which throw [value] is from. A new one lands again, also on the same
  /// number.
  final Object? throwId;
  final bool isRolling;

  @override
  State<LudoDie> createState() => _LudoDieState();
}

class _LudoDieState extends State<LudoDie> with TickerProviderStateMixin {
  static const _oneTurn = Duration(milliseconds: 420);

  late final _spin = AnimationController(vsync: this, duration: _oneTurn);
  late final _land = AnimationController(
    vsync: this,
    duration: LudoFilm.landing,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(LudoDie old) {
    super.didUpdateWidget(old);
    if (old.isRolling != widget.isRolling) _sync();
    if (widget.isRolling) return;
    if (old.throwId != widget.throwId && !Motion.of(context).isReduced) {
      unawaited(_land.forward(from: 0));
    }
  }

  void _sync() {
    if (widget.isRolling && !Motion.of(context).isReduced) {
      unawaited(_spin.repeat());
    } else {
      _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    _land.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.isRolling ? null : '${widget.value}',
    image: true,
    child: SizedBox.square(
      dimension: widget.size,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _DiePainter(
            look: widget.look,
            value: widget.value,
            spin: _spin,
            land: _land,
            isRolling: widget.isRolling,
          ),
        ),
      ),
    ),
  );
}

class _DiePainter extends CustomPainter {
  _DiePainter({
    required this.look,
    required this.value,
    required this.spin,
    required this.land,
    required this.isRolling,
  }) : super(repaint: Listenable.merge([spin, land, look.die]));

  final LudoLook look;
  final int value;
  final Animation<double> spin;
  final Animation<double> land;
  final bool isRolling;

  static const _numbers = 6;

  /// Pictures of it in the air.
  static const _turns = 12;

  /// The die is this much of its picture.
  static const _share = .72;

  /// It has stopped turning by this part of the landing, and only bounces.
  static const _still = .62;
  static const _spinsDown = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final image = look.die.image;
    if (image == null) return;
    final (picture, lift) = _now();
    final side = image.height.toDouble();
    final whole = size.width / _share;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(picture * side, 0, side, side),
      Rect.fromCenter(
        center: size.center(Offset(0, -lift * size.height)),
        width: whole,
        height: whole,
      ),
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  /// Which picture, and how high it is in shares of its size.
  (int, double) _now() {
    int inAir(double turn) => _numbers + (turn * _turns).floor() % _turns;
    if (isRolling) {
      final t = spin.value;
      return (inAir(t), .18 + .1 * (1 - (2 * t - 1) * (2 * t - 1)));
    }
    final t = land.value;
    if (t < _still) {
      final part = t / _still;
      final turned = _spinsDown * Curves.easeOut.transform(part);
      return (inAir(turned), .45 * 4 * part * (1 - part) + .1 * (1 - part));
    }
    final part = (t - _still) / (1 - _still);
    return (value - 1, .1 * 4 * part * (1 - part));
  }

  @override
  bool shouldRepaint(_DiePainter old) =>
      old.look != look || old.value != value || old.isRolling != isRolling;
}
