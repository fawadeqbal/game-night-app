import 'package:gn_design_system/src/color/board_palette.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The table background: the felt glow every board shares, plus the star
/// field on Galaxy and the neon grid on Arcade (css/app.css `.felt`). The
/// board and colours come from the theme's [GameColors].
class Felt extends StatelessWidget {
  const Felt({this.child, super.key});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    return CustomPaint(
      painter: FeltPainter(
        board: colors.board,
        felt: colors.felt,
        felt2: colors.felt2,
      ),
      child: child,
    );
  }
}

/// Paints [Felt]. Public so board previews and goldens can use it directly.
class FeltPainter extends CustomPainter {
  const FeltPainter({
    required this.board,
    required this.felt,
    required this.felt2,
  });

  final Board board;
  final Color felt;
  final Color felt2;

  /// Arcade grid: 1 px cyan lines every 28 px.
  static const gridStep = 28.0;
  static const gridLine = Color(0x143FF6FF);

  /// Galaxy stars: (x, y) as a fraction of the size, radius in px, colour.
  static const stars = [
    (0.20, 0.30, 1.5, Color(0xFFFFFFFF)),
    (0.70, 0.60, 1.0, Color(0xFFFFFFFF)),
    (0.40, 0.80, 1.2, Color(0xFFCFC4FF)),
    (0.85, 0.20, 1.0, Color(0xFFFFFFFF)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    _glow(canvas, size);
    switch (board) {
      case Board.galaxy:
        _stars(canvas, size);
      case Board.arcade:
        _grid(canvas, size);
      default:
    }
  }

  /// `radial-gradient(ellipse 70% 60% at 50% 45%, felt2, felt 80%)`.
  void _glow(Canvas canvas, Size size) {
    final rx = size.width * .7;
    final ry = size.height * .6;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(size.width * .5, size.height * .45)
      ..scale(rx, ry);
    final reach = (size.width + size.height) / (rx < ry ? rx : ry);
    canvas
      ..drawRect(
        Rect.fromCircle(center: Offset.zero, radius: reach),
        Paint()
          ..shader = RadialGradient(
            colors: [felt2, felt],
            stops: const [0, .8],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)),
      )
      ..restore();
  }

  void _stars(Canvas canvas, Size size) {
    for (final (x, y, r, color) in stars) {
      final c = Offset(size.width * x, size.height * y);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color, color.withAlpha(0)],
            stops: const [0, .5, .51],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }
  }

  void _grid(Canvas canvas, Size size) {
    final paint = Paint()..color = gridLine;
    for (var y = 0.0; y < size.height; y += gridStep) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), paint);
    }
    for (var x = 0.0; x < size.width; x += gridStep) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 1, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(FeltPainter old) =>
      old.board != board || old.felt != felt || old.felt2 != felt2;
}
