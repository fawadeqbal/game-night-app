import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The winner's crown (`crown` in js/app.js), drawn on an 84×60 grid.
class CrownPainter extends CustomPainter {
  const CrownPainter();

  static const _band = Color(0xFFE0A92C);
  static const _ruby = Color(0xFFC42A40);
  static const _jade = Color(0xFF2EC4B6);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 84, size.height / 60);
    final body = Path()
      ..moveTo(8, 50)
      ..lineTo(4, 14)
      ..relativeLineTo(20, 16)
      ..lineTo(42, 4)
      ..relativeLineTo(18, 26)
      ..relativeLineTo(20, -16)
      ..relativeLineTo(-4, 36)
      ..close();
    canvas
      ..drawPath(body, Paint()..color = GameColors.gold)
      ..drawPath(
        body,
        Paint()
          ..color = GameColors.goldEdge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(8, 48, 68, 9),
          const Radius.circular(3),
        ),
        Paint()..color = _band,
      )
      ..drawCircle(const Offset(42, 34), 6, Paint()..color = _ruby)
      ..drawCircle(const Offset(22, 40), 4, Paint()..color = _jade)
      ..drawCircle(const Offset(62, 40), 4, Paint()..color = _jade);
  }

  @override
  bool shouldRepaint(CrownPainter old) => false;
}
