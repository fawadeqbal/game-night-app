import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:material_ui/material_ui.dart';

/// `.ldot` and `.pulse`: a dot with a ring going out from it, for something
/// that happens now. Still with reduced motion.
class PulseDot extends StatefulWidget {
  const PulseDot({
    required this.color,
    this.size = 8,
    this.isStill = false,
    super.key,
  });

  final Color color;
  final double size;
  final bool isStill;

  static const online = Color(0xFF31C46C);
  static const off = Color(0xFF9A8A8C);
  static const live = GameColors.redDot;

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin {
  late final _ring = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  void _sync() {
    if (widget.isStill || !Motion.of(context).hasExtras) {
      _ring
        ..stop()
        ..value = 0;
    } else if (!_ring.isAnimating) {
      _ring.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PulseDot old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(widget.size),
      painter: _DotPainter(widget.color, _ring),
    ),
  );
}

class _DotPainter extends CustomPainter {
  _DotPainter(this.color, this.ring) : super(repaint: ring);

  final Color color;
  final Animation<double> ring;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    // Out to 7 px over the first 70%, fading on the way.
    final t = ring.value / .7;
    if (t > 0 && t < 1) {
      canvas.drawCircle(
        center,
        radius + 7 * t,
        Paint()..color = color.withValues(alpha: .55 * (1 - t)),
      );
    }
    canvas.drawCircle(center, radius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_DotPainter old) => old.color != color;
}
