import 'dart:math' as math;

import 'package:gn_design_system/src/game/die_body.dart';
import 'package:gn_design_system/src/game/die_face.dart';
import 'package:gn_design_system/src/game/die_sheet.dart';
import 'package:gn_design_system/src/looks/dice_skin.dart';
import 'package:gn_design_system/src/looks/look_art.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/widgets/moving_paint.dart';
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

/// About X, Y and Z, in degrees.
typedef _Angles = (double, double, double);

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
/// and hops, as the web does. While [rolling] it tumbles. Each goes on from
/// how the die lies at that moment, where the web jumps to the start of the
/// next. Reduced motion shows the result at once.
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
  _Angles _from = (0, 0, 0);
  late _Angles _to = _restOf(widget.value);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final m = Motion.of(context);
    _settle.duration = m.dieSettle;
    _tumble.duration = m.dieTumble * _tumbles;
    _syncTumble();
  }

  @override
  void didUpdateWidget(Die old) {
    super.didUpdateWidget(old);
    final now = _current(isTumbling: old.rolling);
    if (widget.rolling && !old.rolling) {
      _settle.stop();
      _from = _to = now;
    }
    if (old.rolling != widget.rolling) _syncTumble();
    if (widget.rolling) return;
    if (old.value != widget.value ||
        old.throwId != widget.throwId ||
        old.rolling) {
      _from = now;
      final (x, y, _) = _restOf(widget.value);
      _to = (
        _onward(now.$1, widget.spins.$1, x),
        _onward(now.$2, widget.spins.$2, y),
        _onward(now.$3, 0, 0),
      );
      _settle.forward(from: 0);
    }
  }

  static _Angles _restOf(int value) {
    final (x, y) = dieTurns[value]!;
    return (x, y, 0);
  }

  /// The turn like [rest] that is nearest to [spin] further than [from].
  static double _onward(double from, double spin, double rest) =>
      rest + ((from + spin - rest) / 360).round() * 360;

  void _syncTumble() {
    if (widget.rolling && _tumble.duration != Duration.zero) {
      _tumble.repeat(min: 0, max: 1);
    } else {
      _tumble.stop();
    }
  }

  /// Two tumbles bring the die back to where it was.
  static const _tumbles = 2;

  _Angles _current({required bool isTumbling}) {
    if (isTumbling) {
      final t = _tumble.value * _tumbles;
      final (x, y, z) = _to;
      return (x + 360 * t, y + 720 * t, z + 180 * t);
    }
    final t = Motion.full.dieSettleCurve.transform(
      _settle.isAnimating ? _settle.value : 1,
    );
    return (
      _from.$1 + (_to.$1 - _from.$1) * t,
      _from.$2 + (_to.$2 - _from.$2) * t,
      _from.$3 + (_to.$3 - _from.$3) * t,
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
    final sharpness = MediaQuery.devicePixelRatioOf(context);
    return Semantics(
      label: widget.rolling ? null : '${widget.value}',
      image: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: MovingPaint(
          animation: Listenable.merge([
            _settle,
            _tumble,
            ...widget.skin.pictures,
          ]),
          painter: () {
            final (x, y, z) = _current(isTumbling: widget.rolling);
            final hop = _settle.isAnimating
                ? _hop(_settle.value, motion.dieHopCurve)
                : 0.0;
            final isLit =
                widget.isLit ?? (!widget.rolling && widget.value == 6);
            return DiePainter(
              turn: dieTurn(x, y, z),
              sharpness: sharpness,
              hop: hop,
              below: widget.shadow,
              skin: widget.skin,
              lucky: isLit,
              // It comes up once the die lies still.
              shine: !isLit
                  ? 0
                  : _settle.isAnimating
                  ? ((_settle.value - .8) / .2).clamp(0, 1)
                  : 1,
            );
          },
        ),
      ),
    );
  }
}

/// Paints the cube turned by [turn], [hop] px up, over its shadow.
class DiePainter extends CustomPainter {
  DiePainter({
    required this.turn,
    this.hop = 0,
    this.lift = 0,
    this.lucky = false,
    this.below = onFelt,
    this.skin = DiceSkin.classic,
    this.sharpness,
    this.shine = 0,
  }) : super(repaint: skin.isPicture ? Listenable.merge(skin.pictures) : null);

  static const onFelt = (26.0, 18.0);

  final Matrix4 turn;
  final double hop;

  /// Moves the die and its shadow together, down the screen.
  final double lift;
  final bool lucky;

  /// How far under the die its shadow reaches, and how high it is.
  final (double, double) below;
  final DiceSkin skin;

  /// Pixels to the point. With it the faces come from a [DieSheet], which a die
  /// that moves needs. Without it they are painted here.
  final double? sharpness;

  /// How much of the light round a premium die there is, from 0 to 1.
  final double shine;

  /// How far that light reaches, for a die of 1.
  static const _shineReach = 1.85;

  static const shadow = Color(0x59000000);

  @override
  void paint(Canvas canvas, Size size) {
    if (lift == 0) return _paint(canvas, size);
    canvas
      ..save()
      ..translate(0, lift);
    _paint(canvas, size);
    canvas.restore();
  }

  void _paint(Canvas canvas, Size size) {
    final s = size.width;
    final h = s / 2;
    if (shine > 0) {
      if (skin.shine?.image case final light?) {
        canvas.drawImageRect(
          light,
          wholeOf(light),
          Rect.fromCircle(center: Offset(h, h + hop), radius: h * _shineReach),
          Paint()
            ..filterQuality = FilterQuality.medium
            ..color = shadow.withValues(alpha: shine),
        );
      }
    }
    final view = Matrix4.identity()
      ..translateByDouble(h, h + hop, 0, 1)
      ..multiply(turn);
    // `.dwrap::after`: an 18 px ellipse 26 px under the die, 8% in. The web
    // paints it over the cube, which then looks see-through where it leans
    // into it.
    final (reach, height) = below;
    canvas.drawOval(
      Rect.fromLTRB(s * .08, s + reach - height, s * .92, s + reach),
      Paint()..color = shadow,
    );
    final sides = [
      for (final MapEntry(key: value, value: (fx, fy)) in _faceTurns.entries)
        (
          value,
          view.clone()
            ..multiply(dieTurn(fx, fy))
            ..translateByDouble(-h, -h, h, 1),
        ),
    ].where((side) => facesViewer(side.$2, s)).toList();
    if (sides.length == 1) {
      final (value, at) = sides.single;
      return _face(canvas, s, value, at);
    }
    // On the web the faces have round corners, so where three meet the die is
    // open. Here they are square and the die as a whole is round. As it comes
    // to lie flat, its face gets its own round corners back.
    final flat = [for (final (_, at) in sides) flatnessOf(at)].reduce(math.max);
    final body = dieBody(view, s, flat: flat, flatRound: DieFacePainter.round);
    canvas
      ..drawPath(body, Paint()..color = skin.body)
      ..save()
      ..clipPath(body);
    for (final (value, at) in sides) {
      _face(canvas, s, value, at, isSquare: true);
      final share = flatnessOf(at);
      if (share > 0) _face(canvas, s, value, at, share: share);
    }
    canvas.restore();
  }

  void _face(
    Canvas canvas,
    double s,
    int value,
    Matrix4 at, {
    bool isSquare = false,
    double share = 1,
  }) {
    canvas
      ..save()
      ..transform(at.storage);
    if (sharpness case final sharpness?) {
      DieSheet.of(
        skin,
        lucky: lucky,
        isSquare: isSquare,
        size: s,
        sharpness: sharpness,
      ).draw(canvas, value, s, share: share);
    } else {
      final box = Offset.zero & Size.square(s);
      if (share < 1) {
        canvas.saveLayer(box, Paint()..color = shadow.withValues(alpha: share));
      }
      DieFacePainter(
        value: value,
        lucky: lucky,
        isSquare: isSquare,
        skin: skin,
      ).paint(canvas, box.size);
      if (share < 1) canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(DiePainter old) =>
      old.turn != turn ||
      old.hop != hop ||
      old.lift != lift ||
      old.lucky != lucky ||
      old.skin != skin ||
      old.sharpness != sharpness ||
      old.shine != shine ||
      old.below != below;
}
