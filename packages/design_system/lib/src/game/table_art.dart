import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/game/art_canvas.dart';
import 'package:gn_design_system/src/game/game_art.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';

const _clear = Color(0x00000000);
const _black = Color(0xFF000000);

/// A shader across [box] as SVG measures it: [center] and [radius] are shares
/// of its width and height.
Shader _glow(
  Rect box,
  Offset center,
  double radius,
  List<Color> colors,
  List<double> stops,
) => ui.Gradient.radial(
  center,
  radius,
  colors,
  stops,
  TileMode.clamp,
  (Matrix4.translationValues(
    box.left,
    box.top,
    0,
  )..multiply(Matrix4.diagonal3Values(box.width, box.height, 1))).storage,
);

Shader _down(Rect box, List<Color> colors, [List<double>? stops]) =>
    LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: colors,
      stops: stops,
    ).createShader(box);

/// A wooden table with a game on it, under a lamp (`gameScene`).
class GameScene extends StatelessWidget {
  const GameScene(this.look, {super.key});

  final GameLook look;

  static const _aspect = 240 / 150;
  static const _perspective = 420.0;
  static const _tilt = 34.0;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: _aspect,
    child: LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final height = box.maxHeight;
        final art = GameArt(
          look,
          shadow: const Shadow(
            offset: Offset(0, 8),
            blurRadius: 6,
            color: Color(0x80000000),
          ),
        );
        return RepaintBoundary(
          child: CustomPaint(
            painter: _WoodTablePainter(look.light, look.dark),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: width * .21,
                  width: width * .58,
                  top: height * (look.isFlat ? .04 : -.02),
                  child: look.isFlat
                      ? Transform(
                          alignment: const Alignment(0, .6),
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, -1 / _perspective)
                            ..rotateX(_tilt * math.pi / 180),
                          child: art,
                        )
                      : art,
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _WoodTablePainter extends CustomPainter {
  const _WoodTablePainter(this.light, this.dark);

  final Color light;
  final Color dark;

  static const _wood = [
    Color(0xFFD9A066),
    Color(0xFF8E5527),
    Color(0xFF4A250F),
  ];
  static const _edge = [Color(0xFF6B3815), Color(0xFF2C1408)];
  static const _lamp = Color(0xFFFFF6D8);

  @override
  void paint(Canvas canvas, Size size) {
    void lit(String path, Shader Function(Rect box) shader) {
      final shape = svgPath(path);
      canvas.drawPath(shape, Paint()..shader = shader(shape.getBounds()));
    }

    const felt = 'M50 37H190L220 110H20Z';
    const light = Rect.fromLTRB(28, 38, 212, 106);
    canvas
      ..save()
      ..scale(size.width / 240)
      ..oval(120, 140, 116, 9, const Color(0x66000000))
      ..stroke('M30 128v10M210 128v10', _edge.last, 7, cap: StrokeCap.round);
    lit('M40 30H200L236 116H4Z', (b) => _down(b, _wood, const [0, .55, 1]));
    lit('M4 116H236V128H4Z', (b) => _down(b, _edge));
    canvas.stroke('M4 116H236', const Color(0x80F2C58E), 1.2);
    lit(
      felt,
      (b) => _glow(
        b,
        const Offset(.5, .3),
        .8,
        [this.light, dark, _black.withValues(alpha: .6)],
        const [0, .7, 1],
      ),
    );
    canvas
      ..stroke(felt, const Color(0x73000000), 2)
      ..drawPath(
        dashed(svgPath('M57 42H183L210 105H30Z'), 3, 4),
        Paint()
          ..color = const Color(0x24FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      )
      ..drawOval(
        light,
        Paint()
          ..shader = _glow(
            light,
            const Offset(.5, .45),
            .5,
            [_lamp.withValues(alpha: .34), _lamp.withValues(alpha: 0)],
            const [0, 1],
          ),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_WoodTablePainter old) =>
      old.light != light || old.dark != dark;
}

/// A round table with chairs, in the colours of one coin table (`tableArt`).
/// The higher its [tier], the finer the rim and the more coins on it.
class CoinTableArt extends StatelessWidget {
  const CoinTableArt({
    required this.light,
    required this.dark,
    this.tier,
    this.game,
    this.isSmall = false,
    super.key,
  });

  final Color light;
  final Color dark;

  /// From 0 to [topTier]. Null for a table without coins.
  final int? tier;

  /// The game on it.
  final GameLook? game;

  /// The table alone, for a row.
  final bool isSmall;

  static const topTier = 12;

  /// From here on the tables are the grandest.
  static const grandTier = 11;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 240 / (isSmall ? 120 : 150),
    child: LayoutBuilder(
      builder: (context, box) => RepaintBoundary(
        child: CustomPaint(
          painter: _RoundTablePainter(light, dark, tier, isSmall: isSmall),
          child: Stack(
            children: [
              if (game case final game?)
                Positioned(
                  left: box.maxWidth * .28,
                  width: box.maxWidth * .36,
                  top: box.maxHeight * .23,
                  child: GameArt(
                    game,
                    shadow: const Shadow(
                      offset: Offset(0, 5),
                      blurRadius: 4,
                      color: Color(0x73000000),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _RoundTablePainter extends CustomPainter {
  const _RoundTablePainter(
    this.light,
    this.dark,
    this.tier, {
    required this.isSmall,
  });

  final Color light;
  final Color dark;
  final int? tier;
  final bool isSmall;

  static const _gold = [
    Color(0xFFFFE7A3),
    Color(0xFFD9A432),
    Color(0xFF7D5210),
  ];
  static const _mahogany = [
    Color(0xFFB2654A),
    Color(0xFF6E2B1B),
    Color(0xFF33120A),
  ];
  static const _wood = [
    Color(0xFFD39A62),
    Color(0xFF8E5527),
    Color(0xFF4A250F),
  ];

  /// Where the piles stand, and how high the lowest table's are.
  static const _piles = [
    (176.0, 88.0, 3), (190.0, 80.0, 2), (162.0, 80.0, 2), //
    (186.0, 96.0, 4), (200.0, 89.0, 3), (170.0, 98.0, 5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final tier = this.tier ?? 0;
    final rim = tier >= 8
        ? _gold
        : tier >= 4
        ? _mahogany
        : _wood;
    canvas
      ..save()
      ..scale(size.width / 240);
    if (!isSmall) {
      canvas.oval(120, 132, 112, 13, const Color(0x61000000));
      _chair(canvas, const Offset(52, 50), 1, -14);
      _chair(canvas, const Offset(188, 50), 1, 14);
    }
    canvas.placed(at: Offset(0, isSmall ? -18 : 0), () => _table(canvas, rim));
    if (!isSmall) {
      _chair(canvas, const Offset(14, 104), .9, -70);
      _chair(canvas, const Offset(226, 104), .9, 70);
    }
    canvas.restore();
  }

  void _table(Canvas canvas, List<Color> rim) {
    const top = Rect.fromLTRB(12, 42, 228, 134);
    const felt = Rect.fromLTRB(28, 50, 212, 122);
    canvas
      ..oval(120, 96, 108, 46, rim.last)
      ..drawOval(top, Paint()..shader = _down(top, rim, const [0, .5, 1]))
      ..drawOval(
        felt,
        Paint()
          ..shader = _glow(
            felt,
            const Offset(.5, .38),
            .7,
            [light, dark, _black.withValues(alpha: .55)],
            const [0, .75, 1],
          ),
      )
      ..oval(120, 86, 92, 36, _clear, edge: const Color(0x73000000), width: 2.5)
      ..drawPath(
        dashed(Path()..addOval(const Rect.fromLTRB(35, 55, 205, 117)), 3, 4),
        Paint()
          ..color = const Color(0x24FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      )
      ..oval(112, 74, 58, 14, const Color(0x17FFFFFF));
    if (tier case final tier?) {
      for (final (x, y, high) in _piles.take(1 + tier ~/ 2)) {
        for (var i = 0; i < high + tier ~/ 4; i++) {
          _coin(canvas, x, y - i * 3.2);
        }
      }
    }
  }

  void _coin(Canvas canvas, double x, double y) => canvas
    ..oval(x, y + 1.6, 7.5, 3, const Color(0xFF8A5A12))
    ..oval(
      x,
      y,
      7.5,
      3,
      const Color(0xFFFFD25E),
      edge: const Color(0xFFB8862A),
    );

  void _chair(Canvas canvas, Offset at, double size, double turn) {
    const back = Rect.fromLTWH(-17, -24, 34, 30);
    canvas.save();
    canvas
      ..translate(at.dx, at.dy)
      ..scale(size)
      ..rotate(turn * math.pi / 180)
      ..drawRRect(
        RRect.fromRectAndRadius(back, const Radius.circular(9)),
        Paint()..shader = _down(back, [dark, const Color(0xFF0D0A12)]),
      )
      ..box(-14, -21, 28, 7, const Color(0x1FFFFFFF), radius: 3.5)
      ..restore();
  }

  @override
  bool shouldRepaint(_RoundTablePainter old) =>
      old.light != light || old.dark != dark || old.tier != tier;
}
