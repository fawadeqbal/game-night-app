import 'package:material_ui/material_ui.dart';

/// The web's coin (`COIN` in js/app.js) with a star for its mark, drawn on a 24 unit grid.
class CoinIcon extends StatelessWidget {
  const CoinIcon({this.size = 20, super.key});

  final double size;

  /// Draws one [size] wide, where many of them move at once.
  static void paint(Canvas canvas, double size) =>
      const _CoinPainter().paint(canvas, Size.square(size));

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _CoinPainter());
}

/// The gem from the web (`GEM` in js/app.js).
class GemIcon extends StatelessWidget {
  const GemIcon({this.size = 20, super.key});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _GemPainter());
}

Paint _stroke(Color c, double w) => Paint()
  ..style = PaintingStyle.stroke
  ..color = c
  ..strokeWidth = w;

class _CoinPainter extends CustomPainter {
  const _CoinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    const c = Offset(12, 12);
    canvas
      ..drawCircle(c, 10, Paint()..color = const Color(0xFFFFC94D))
      ..drawCircle(c, 10, _stroke(const Color(0xFFB8862A), 2))
      ..drawCircle(c, 6.2, _stroke(const Color(0xFFE0A92C), 1.6))
      ..drawPath(
        Path()
          ..moveTo(12, 7.4)
          ..lineTo(13.35, 10.14)
          ..lineTo(16.38, 10.58)
          ..lineTo(14.19, 12.71)
          ..lineTo(14.71, 15.72)
          ..lineTo(12, 14.3)
          ..lineTo(9.29, 15.72)
          ..lineTo(9.81, 12.71)
          ..lineTo(7.62, 10.58)
          ..lineTo(10.65, 10.14)
          ..close(),
        Paint()..color = const Color(0xFF8A5A12),
      );
  }

  @override
  bool shouldRepaint(_CoinPainter old) => false;
}

class _GemPainter extends CustomPainter {
  const _GemPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    const edge = Color(0xFF155F7D);
    final body = Path()
      ..moveTo(7, 3)
      ..lineTo(17, 3)
      ..lineTo(21, 9)
      ..lineTo(12, 21)
      ..lineTo(3, 9)
      ..close();
    canvas
      ..drawPath(body, Paint()..color = const Color(0xFF6FE3FF))
      ..drawPath(body, _stroke(edge, 1.7)..strokeJoin = StrokeJoin.round)
      ..drawPath(
        Path()
          ..moveTo(3, 9)
          ..lineTo(21, 9)
          ..moveTo(9, 3)
          ..lineTo(12, 9)
          ..lineTo(15, 3)
          ..moveTo(12, 9)
          ..lineTo(12, 21),
        _stroke(edge.withValues(alpha: .75), 1.1),
      )
      ..drawLine(
        const Offset(8, 5),
        const Offset(6, 8),
        _stroke(const Color(0xCCFFFFFF), 1.4)..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(_GemPainter old) => false;
}
