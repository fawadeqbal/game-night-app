import 'package:flutter/widgets.dart';

void main() => runApp(
  const Directionality(
    textDirection: TextDirection.ltr,
    child: ColoredBox(
      color: Color(0xFF222244),
      child: CustomPaint(painter: _P(), size: Size.infinite),
    ),
  ),
);

class _P extends CustomPainter {
  const _P();
  @override
  void paint(Canvas canvas, Size size) {
    const s = Size(80, 80);
    final box = RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(12));
    Path cut() => Path.combine(
      PathOperation.difference,
      Path()..addRect((Offset.zero & s).inflate(200)),
      Path()..addRRect(box),
    );
    Path hole() => Path()
      ..fillType = PathFillType.evenOdd
      ..addRect((Offset.zero & s).inflate(200))
      ..addRRect(box);
    Path band() => Path.combine(
      PathOperation.difference,
      Path()..addRRect(box),
      Path()..addRRect(box.shift(const Offset(0, 12))),
    );
    final solid = Paint()..color = const Color(0xFF2ECC71);
    final blur = Paint()
      ..color = const Color(0xFF2ECC71)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    void at(int i, void Function() draw) {
      canvas
        ..save()
        ..translate(40.0 + (i % 3) * 130, 40.0 + (i ~/ 3) * 130)
        ..drawRect(Offset.zero & s, Paint()..color = const Color(0xFFFFFFFF));
      draw();
      canvas.restore();
    }

    at(0, () => canvas..clipPath(cut())..drawRRect(box.inflate(6), solid));
    at(1, () => canvas..clipPath(cut())..drawRRect(box.inflate(6), blur));
    at(2, () => canvas..clipPath(hole())..drawRRect(box.inflate(6), solid));
    at(3, () => canvas..clipPath(hole())..drawRRect(box.inflate(6), blur));
    at(4, () => canvas.drawPath(band(), solid));
    at(5, () => canvas.drawPath(cut()..fillType = PathFillType.evenOdd, Paint()..color = const Color(0x33FF0000)));
    at(6, () => canvas..clipPath(cut()..fillType = PathFillType.evenOdd)..drawRRect(box.inflate(6), solid));
    at(7, () => canvas..clipPath(band())..drawRRect(box.inflate(6), solid));
  }

  @override
  bool shouldRepaint(_P old) => false;
}
