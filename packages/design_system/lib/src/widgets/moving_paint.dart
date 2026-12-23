import 'package:flutter/widgets.dart';

/// Draws [painter] anew at each step of [animation], and nothing else. An
/// [AnimatedBuilder] would build again too, and inside a [LayoutBuilder] that
/// lays out and draws everything around it as well.
class MovingPaint extends StatelessWidget {
  const MovingPaint({
    required this.animation,
    required this.painter,
    this.child,
    super.key,
  });

  final Listenable animation;

  /// What there is to draw at this moment, over [child]. Null for nothing.
  final CustomPainter? Function() painter;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final moving = _MovingPainter(animation, painter);
    return RepaintBoundary(
      child: child == null
          // It can be tapped, as anything that is drawn.
          ? CustomPaint(painter: moving)
          : CustomPaint(
              foregroundPainter: moving,
              child: RepaintBoundary(child: child),
            ),
    );
  }
}

class _MovingPainter extends CustomPainter {
  _MovingPainter(Listenable animation, this.painter)
    : super(repaint: animation);

  final CustomPainter? Function() painter;

  @override
  void paint(Canvas canvas, Size size) => painter()?.paint(canvas, size);

  @override
  bool shouldRepaint(_MovingPainter old) => true;
}
