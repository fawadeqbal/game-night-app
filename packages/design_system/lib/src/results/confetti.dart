import 'dart:async';
import 'dart:math' as math;

import 'package:gn_design_system/src/tokens/graphics.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/widgets/game_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// Confetti falling once over [child] (`confetti()` in js/app.js). It takes no
/// taps, and nothing falls with reduced motion.
class Confetti extends StatefulWidget {
  const Confetti({
    required this.child,
    this.isOn = true,
    this.pieces = 80,
    super.key,
  });

  /// It falls once, from the moment this is true.
  final bool isOn;

  final Widget child;
  final int pieces;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final _fall = AnimationController(vsync: this);
  late final _pieces = _Piece.some(
    Graphics.isLightOf(context) ? widget.pieces ~/ 2 : widget.pieces,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  @override
  void didUpdateWidget(Confetti old) {
    super.didUpdateWidget(old);
    _start();
  }

  void _start() {
    if (_started || !widget.isOn) return;
    _started = true;
    final motion = Motion.of(context);
    if (motion.isReduced) return;
    _fall.duration = motion.confetti;
    unawaited(_fall.forward());
  }

  @override
  void dispose() {
    _fall.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      widget.child,
      Positioned.fill(
        child: IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(painter: _ConfettiPainter(_pieces, _fall)),
          ),
        ),
      ),
    ],
  );
}

/// One piece: where it falls, and when, as parts of the whole.
class _Piece {
  _Piece(math.Random random, this.color)
    : across = random.nextDouble(),
      start = random.nextDouble() * .15,
      length = .45 + random.nextDouble() * .4;

  static List<_Piece> some(int count) {
    final random = math.Random();
    const colors = GameAvatar.colors;
    return [
      for (var i = 0; i < count; i++) _Piece(random, colors[i % colors.length]),
    ];
  }

  final Color color;
  final double across;
  final double start;
  final double length;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.fall) : super(repaint: fall);

  final List<_Piece> pieces;
  final Animation<double> fall;

  static const _size = Size(10, 14);

  @override
  void paint(Canvas canvas, Size size) {
    if (fall.value == 0 || fall.isCompleted) return;
    final paint = Paint();
    for (final piece in pieces) {
      final at = (fall.value - piece.start) / piece.length;
      if (at <= 0 || at >= 1) continue;
      canvas
        ..save()
        ..translate(piece.across * size.width, -20 + at * (size.height + 40))
        ..rotate(at * 4 * math.pi)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: _size.width,
            height: _size.height,
          ),
          paint..color = piece.color,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}
