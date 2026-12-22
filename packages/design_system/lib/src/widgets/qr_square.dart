import 'dart:math' as math;

import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

/// [link] as a square for another phone's camera. Dark on white on every
/// board, or some cameras can't read it.
class QrSquare extends StatelessWidget {
  const QrSquare(this.link, {required this.label, super.key});

  final String link;

  /// Read out.
  final String label;

  /// For the button that shows one.
  static const icon = GameIconData(
    stroke:
        'M4 4h6v6H4z M14 4h6v6h-6z M4 14h6v6H4z M14 14h2.5M20 14v2.5'
        'M14 17.5V20h2.5M20 20v0',
    width: 2.2,
  );

  static const double _most = 260;
  static const _paper = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _most),
      child: AspectRatio(
        aspectRatio: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _paper,
            borderRadius: BorderRadius.circular(Radii.input),
          ),
          child: Padding(
            // Cameras need the empty edge.
            padding: const EdgeInsets.all(Space.x22),
            child: CustomPaint(painter: _QrPainter(link)),
          ),
        ),
      ),
    ),
  );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.link)
    : _image = QrImage(QrCode(payload: QrPayload.fromString(link)));

  final String link;
  final QrImage _image;

  static const _ink = Color(0xFF2A1518);

  @override
  void paint(Canvas canvas, Size size) {
    final count = _image.moduleCount;
    final side = math.min(size.width, size.height) / count;
    // One path, so no light shows between the squares.
    final dark = Path();
    for (var row = 0; row < count; row++) {
      for (var column = 0; column < count; column++) {
        if (_image.isDark(row, column)) {
          dark.addRect(
            Rect.fromLTWH(column * side, row * side, side, side).inflate(.1),
          );
        }
      }
    }
    canvas.drawPath(dark, Paint()..color = _ink);
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.link != link;
}
