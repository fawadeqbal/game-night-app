import 'package:flutter/widgets.dart';
import 'package:path_parsing/path_parsing.dart';

part 'game_icons.g.dart';

/// A one-colour icon on a 24 by 24 grid, as SVG path data.
@immutable
final class GameIconData {
  const GameIconData({
    this.stroke,
    this.fill,
    this.width = 2.2,
    this.round = true,
  });

  final String? stroke;
  final String? fill;

  /// Of the stroke, on the grid.
  final double width;

  /// Whether lines end round.
  final bool round;
}

/// Draws one of [GameIcons] in the colour and size of the `IconTheme`, so
/// buttons and rows style it as they would any icon.
class GameIcon extends StatelessWidget {
  const GameIcon(
    this.icon, {
    this.size,
    this.color,
    this.flips = false,
    super.key,
  });

  final GameIconData icon;
  final double? size;
  final Color? color;

  /// Points the other way in Urdu, like an arrow.
  final bool flips;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final painted = CustomPaint(
      size: Size.square(size ?? theme.size ?? 24),
      painter: _IconPainter(
        icon,
        color ?? theme.color ?? DefaultTextStyle.of(context).style.color!,
      ),
    );
    return flips && Directionality.of(context) == TextDirection.rtl
        ? Transform.flip(flipX: true, child: painted)
        : painted;
  }
}

final _paths = <String, Path>{};

/// SVG path data as a path. Each drawing is read once.
Path svgPath(String data) => _paths[data] ??= () {
  final path = _PathSink(Path());
  writeSvgPathDataToPath(data, path);
  return path.path;
}();

class _IconPainter extends CustomPainter {
  const _IconPainter(this.icon, this.color);

  final GameIconData icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final paint = Paint()..color = color;
    if (icon.fill case final data?) canvas.drawPath(svgPath(data), paint);
    if (icon.stroke case final data?) {
      canvas.drawPath(
        svgPath(data),
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = icon.width
          ..strokeCap = icon.round ? StrokeCap.round : StrokeCap.butt
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon || old.color != color;
}

final class _PathSink extends PathProxy {
  _PathSink(this.path);

  final Path path;

  @override
  void close() => path.close();

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);
}
