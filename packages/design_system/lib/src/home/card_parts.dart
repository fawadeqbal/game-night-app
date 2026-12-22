import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// The button look inside a card that is one whole button.
class CardTag extends StatelessWidget {
  const CardTag(
    this.label, {
    required this.fill,
    required this.ink,
    required this.radius,
    this.isPressed = false,
    super.key,
  });

  final String label;
  final Color fill;
  final Color ink;
  final double radius;
  final bool isPressed;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: isPressed ? .8 : 1,
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x12,
        vertical: Space.x8,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Text(
          label,
          style: GameType.body(
            FontSizes.base,
            weight: GameFonts.black,
            height: 1.4,
          ).copyWith(color: ink),
        ),
      ),
    ),
  );
}

/// The small cross that takes a card away.
class CloseCross extends StatelessWidget {
  const CloseCross({
    required this.label,
    required this.color,
    required this.onPressed,
    super.key,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onTap: onPressed,
    builder: (context, {required pressed}) => SizedBox.square(
      dimension: 48,
      child: Center(
        child: CustomPaint(
          size: const Size.square(10),
          painter: _CrossPainter(color),
        ),
      ),
    ),
  );
}

class _CrossPainter extends CustomPainter {
  const _CrossPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..strokeWidth = 2;
    canvas
      ..drawLine(Offset.zero, size.bottomRight(Offset.zero), line)
      ..drawLine(
        size.topRight(Offset.zero),
        size.bottomLeft(Offset.zero),
        line,
      );
  }

  @override
  bool shouldRepaint(_CrossPainter old) => old.color != color;
}
