import 'dart:math' as math;

import 'package:gn_design_system/src/game/die_face.dart';
import 'package:gn_design_system/src/looks/dice_skin.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:material_ui/material_ui.dart';

/// The die's turn for each value, in degrees about X then Y (the web's
/// `ORI`), so that face is toward the player.
const dieTurns = <int, (double, double)>{
  1: (0, 0),
  2: (-90, 0),
  3: (0, -90),
  4: (0, 90),
  5: (90, 0),
  6: (0, 180),
};

/// Where each face sits on the cube (`.f1` to `.f6`), as turns about X and Y
/// before it is pushed out by half the size.
const _faceTurns = <int, (double, double)>{
  1: (0, 0),
  6: (0, 180),
  3: (0, 90),
  4: (0, -90),
  2: (90, 0),
  5: (-90, 0),
};

double _rad(double deg) => deg * math.pi / 180;

/// The cube's own turn, `rotateX(x) rotateY(y) rotateZ(z)`.
Matrix4 dieTurn(double x, double y, [double z = 0]) => Matrix4.identity()
  ..rotateX(_rad(x))
  ..rotateY(_rad(y))
  ..rotateZ(_rad(z));

/// The 3D die (`.dwrap` with its `.cube`), with its shadow on the felt.
///
/// Drawn without perspective: on the web the stage's `perspective: 900px`
/// never reaches the cube, because `.dwrap` between them flattens it.
///
/// Set [value] to show a result: the die turns to it with two extra spins
/// and hops, as the web does. While [rolling] it tumbles. Reduced motion
/// shows the result at once.
class Die extends StatefulWidget {
  const Die({
    required this.value,
    this.size = 92,
    this.rolling = false,
    this.spins = (720, 1080),
    this.throwId,
    this.isLit,
    this.shadow = DiePainter.onFelt,
    this.skin = DiceSkin.classic,
    super.key,
  });

  final int value;
  final double size;
  final bool rolling;

  /// Extra degrees about X and Y on the way to each new value.
  final (double, double) spins;

  /// Which throw [value] is from. A new one lands again, also on the same
  /// face.
  final Object? throwId;

  /// Whether the die shines. Without it, a 6 does.
  final bool? isLit;

  /// How far under the die its shadow reaches, and how high it is.
  final (double, double) shadow;
  final DiceSkin skin;

  @override
  State<Die> createState() => _DieState();
}

class _DieState extends State<Die> with TickerProviderStateMixin {
  late final _settle = AnimationController(vsync: this);
  late final _tumble = AnimationController(vsync: this);
  (double, double) _from = (0, 0);
  late (double, double) _to = dieTurns[widget.value]!;
  (double, double) _spin = (0, 0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final m = Motion.of(context);
    _settle.duration = m.dieSettle;
    _tumble.duration = m.dieTumble;
    _syncTumble();
  }

  @override
  void didUpdateWidget(Die old) {
    super.didUpdateWidget(old);
    if (old.rolling != widget.rolling) _syncTumble();
    if (old.value != widget.value ||
        old.throwId != widget.throwId ||
        (old.rolling && !widget.rolling)) {
      _from = _current;
      _spin = (_spin.$1 + widget.spins.$1, _spin.$2 + widget.spins.$2);
      final o = dieTurns[widget.value]!;
      _to = (o.$1 + _spin.$1, o.$2 + _spin.$2);
      _settle.forward(from: 0);
    }
  }

  void _syncTumble() {
    if (widget.rolling && _tumble.duration != Duration.zero) {
      _tumble.repeat();
    } else {
      _tumble.stop();
    }
  }

  (double, double) get _current {
    final t = Motion.full.dieSettleCurve.transform(
      _settle.isAnimating ? _settle.value : 1,
    );
    return (
      _from.$1 + (_to.$1 - _from.$1) * t,
      _from.$2 + (_to.$2 - _from.$2) * t,
    );
  }

  @override
  void dispose() {
    _settle.dispose();
    _tumble.dispose();
    super.dispose();
  }

  /// `@keyframes hop`: up 70, down, up 16, down, each leg on the hop curve.
  static double _hop(double t, Curve curve) {
    const keys = [
      (0.0, 0.0),
      (.25, -70.0),
      (.55, 0.0),
      (.7, -16.0),
      (.85, 0.0),
    ];
    for (var i = keys.length - 1; i >= 0; i--) {
      final (at, y) = keys[i];
      if (t >= at) {
        if (i == keys.length - 1) return y;
        final (next, ny) = keys[i + 1];
        return y + (ny - y) * curve.transform((t - at) / (next - at));
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final motion = Motion.of(context);
    return Semantics(
      label: widget.rolling ? null : '${widget.value}',
      image: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: Listenable.merge([_settle, _tumble]),
          builder: (context, _) {
            final Matrix4 turn;
            if (widget.rolling && !motion.isReduced) {
              final t = _tumble.value;
              turn = dieTurn(360 * t, 720 * t, 180 * t);
            } else {
              final (x, y) = _current;
              turn = dieTurn(x, y);
            }
            final hop = _settle.isAnimating
                ? _hop(_settle.value, motion.dieHopCurve)
                : 0.0;
            return CustomPaint(
              painter: DiePainter(
                turn: turn,
                hop: hop,
                below: widget.shadow,
                skin: widget.skin,
                lucky: widget.isLit ?? (!widget.rolling && widget.value == 6),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Paints the cube turned by [turn], [hop] px up, over its shadow.
class DiePainter extends CustomPainter {
  const DiePainter({
    required this.turn,
    this.hop = 0,
    this.lucky = false,
    this.below = onFelt,
    this.skin = DiceSkin.classic,
  });

  static const onFelt = (26.0, 18.0);

  final Matrix4 turn;
  final double hop;
  final bool lucky;

  /// How far under the die its shadow reaches, and how high it is.
  final (double, double) below;
  final DiceSkin skin;

  static const shadow = Color(0x59000000);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final h = s / 2;
    final view = Matrix4.identity()
      ..translateByDouble(h, h + hop, 0, 1)
      ..multiply(turn);
    for (final MapEntry(key: value, value: (fx, fy)) in _faceTurns.entries) {
      final m = view.clone()
        ..multiply(dieTurn(fx, fy))
        ..translateByDouble(-h, -h, h, 1);
      if (!_facesViewer(m, s)) continue;
      canvas
        ..save()
        ..transform(m.storage);
      DieFacePainter(
        value: value,
        lucky: lucky,
        skin: skin,
      ).paint(canvas, Size.square(s));
      canvas.restore();
    }
    // `.dwrap::after`: an 18 px ellipse 26 px under the die, 8% in. The
    // web paints it after the cube, so it also darkens the die's lower
    // edge when the die leans back; kept for a like-for-like look.
    final (reach, height) = below;
    canvas.drawOval(
      Rect.fromLTRB(s * .08, s + reach - height, s * .92, s + reach),
      Paint()..color = shadow,
    );
  }

  /// Back faces are hidden (`backface-visibility: hidden`): a face shows
  /// when its corners still run clockwise on screen.
  static bool _facesViewer(Matrix4 m, double s) {
    final e = m.storage;
    Offset at(double x, double y) {
      final w = e[3] * x + e[7] * y + e[15];
      return Offset(
        (e[0] * x + e[4] * y + e[12]) / w,
        (e[1] * x + e[5] * y + e[13]) / w,
      );
    }

    final a = at(0, 0);
    final b = at(s, 0);
    final c = at(0, s);
    final cross = (b - a).dx * (c - a).dy - (b - a).dy * (c - a).dx;
    return cross > 1e-6;
  }

  @override
  bool shouldRepaint(DiePainter old) =>
      old.turn != turn ||
      old.hop != hop ||
      old.lucky != lucky ||
      old.skin != skin ||
      old.below != below;
}
