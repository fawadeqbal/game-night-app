import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/glow.dart';
import 'package:gn_design_system/src/game/archery_art.dart';
import 'package:gn_design_system/src/game/art_canvas.dart';
import 'package:gn_design_system/src/game/card_art.dart';
import 'package:gn_design_system/src/game/card_paint.dart';
import 'package:gn_design_system/src/game/ludo_art.dart';
import 'package:gn_design_system/src/game/tic_tac_toe_art.dart';
import 'package:gn_design_system/src/looks/dice_skin.dart';
import 'package:gn_design_system/src/looks/worn_dice.dart';

/// How each game looks wherever it is named: its picture and its two colours.
enum GameLook {
  doubleSix(Color(0xFFE0564B), Color(0xFF5C1119)),
  snakes(Color(0xFF5CBF74), Color(0xFF164A2A), isFlat: true),
  carrom(Color(0xFFE2AD62), Color(0xFF6A3A12), isFlat: true),
  kat(Color(0xFF6F9BE0), Color(0xFF1B2C63), isFlat: true),
  ludo(Color(0xFFF08A3C), Color(0xFF7A2A12), isFlat: true),
  ticTacToe(Color(0xFFB98AF0), Color(0xFF43206F), isFlat: true),
  rung(Color(0xFF45BBA8), Color(0xFF0F4A48)),
  callBreak(Color(0xFFEE6F9F), Color(0xFF6B1743)),
  bluff(Color(0xFFB9CC52), Color(0xFF485512)),
  archery(Color(0xFF5FB6E8), Color(0xFF12435F), isFlat: true);

  const GameLook(this.light, this.dark, {this.isFlat = false});

  final Color light;
  final Color dark;

  /// A board, which lies down on a table.
  final bool isFlat;
}

/// The small picture of a game (`g.art`), as wide as it is given.
class GameArt extends StatelessWidget {
  const GameArt(this.look, {this.width, this.shadow, super.key});

  final GameLook look;
  final double? width;

  /// A soft shadow under what stands on the table.
  final Shadow? shadow;

  static const size = Size(150, 110);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: AspectRatio(
      aspectRatio: size.aspectRatio,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ArtPainter(look, shadow, WornDice.of(context)),
        ),
      ),
    ),
  );
}

/// `.game .art`: a game's picture on the player's own table, with its rim.
class GameBanner extends StatelessWidget {
  const GameBanner(this.look, {super.key});

  final GameLook look;

  static const double _height = 150;
  static const double _rim = 6;
  static const double _radius = 16;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: CustomPaint(
          painter: _BannerPainter(c.felt, c.felt2, c.rim),
          child: Container(
            height: _height,
            padding: const EdgeInsets.only(bottom: _rim),
            alignment: Alignment.center,
            child: GameArt(look, width: GameArt.size.width),
          ),
        ),
      ),
    );
  }
}

class _BannerPainter extends CustomPainter {
  const _BannerPainter(this.felt, this.felt2, this.rim);

  final Color felt;
  final Color felt2;
  final Color rim;

  @override
  void paint(Canvas canvas, Size size) {
    final table = Size(size.width, size.height - GameBanner._rim);
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = rim)
      ..drawRect(Offset.zero & table, Paint()..color = felt)
      ..save()
      ..clipRect(Offset.zero & table);
    paintGlow(
      canvas,
      table,
      center: const Offset(.5, .4),
      radius: const Size(.707, .849),
      color: felt2,
      reach: .8,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BannerPainter old) =>
      old.felt != felt || old.felt2 != felt2 || old.rim != rim;
}

class _ArtPainter extends CustomPainter {
  const _ArtPainter(this.look, this.shadow, this.dice);

  final GameLook look;
  final Shadow? shadow;
  final DiceSkin dice;

  static const _ground = Color(0x4D000000);
  static const _white = Color(0xFFFFFAF0);
  static const _gold = Color(0xFFFFC94D);
  static const _pip = Color(0xFF1D1416);
  static const _goldPip = Color(0xFF2A1418);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / GameArt.size.width;
    canvas
      ..save()
      ..scale(unit);
    if (shadow case final shadow?) _shade(canvas, shadow, unit);
    switch (look) {
      case GameLook.doubleSix:
        _dice(canvas);
      case GameLook.snakes:
        _snakes(canvas);
      case GameLook.carrom:
        _carrom(canvas);
      case GameLook.kat:
        _kat(canvas);
      case GameLook.ludo:
        paintLudoArt(canvas, ground: _ground);
      case GameLook.ticTacToe:
        paintTicTacToeArt(canvas, ground: _ground);
      case GameLook.rung:
        paintRungArt(canvas, ground: _ground);
      case GameLook.callBreak:
        paintCallBreakArt(canvas, ground: _ground);
      case GameLook.bluff:
        paintBluffArt(canvas, ground: _ground);
      case GameLook.archery:
        paintArcheryArt(canvas, ground: _ground);
    }
    canvas.restore();
  }

  /// The outline only: a blur of the whole picture costs far more.
  void _shade(Canvas canvas, Shadow shadow, double unit) {
    final paint = Paint()
      ..color = shadow.color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadow.blurRadius);
    void box(double x, double y, double side, double height, double radius) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, side, height),
            Radius.circular(radius),
          ),
          paint,
        );
    canvas.placed(at: shadow.offset / unit, () {
      switch (look) {
        case GameLook.doubleSix:
          canvas
            ..placed(turn: -10, around: _left, () => box(12, 25, 64, 64, 14))
            ..placed(turn: 12, around: _right, () => box(74, 20, 64, 64, 14));
        case GameLook.snakes:
          box(20, 8, 110, 88, 8);
        case GameLook.carrom ||
            GameLook.kat ||
            GameLook.ludo ||
            GameLook.ticTacToe:
          box(29, 6, 92, 92, 9);
        case GameLook.archery:
          box(30, 5, 90, 90, 45);
        case GameLook.rung || GameLook.callBreak || GameLook.bluff:
          for (final turn in cardTurns(isFour: look == GameLook.callBreak)) {
            canvas.placed(
              turn: turn,
              around: cardsAt,
              () => box(49, 16, 52, 52 / cardUnits.aspectRatio, 5),
            );
          }
      }
    });
  }

  static const _left = Offset(45, 58);
  static const _right = Offset(105, 52);

  void _dice(Canvas canvas) {
    // The plain pair is white and gold. A chosen pair is alike.
    final isPlain = dice == DiceSkin.classic;
    void die(double x, double y, Color plain, Color plainPip) {
      final box = Rect.fromLTWH(x, y, 64, 64);
      final pip = isPlain ? plainPip : dice.pip;
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(14)),
        isPlain ? (Paint()..color = plain) : dice.paintFor(box),
      );
      for (final dx in [16.0, 48.0]) {
        for (final dy in [16.0, 32.0, 48.0]) {
          canvas.disc(x + dx, y + dy, 6, pip);
        }
      }
    }

    canvas
      ..oval(75, 98, 60, 8, _ground)
      ..placed(turn: -10, around: _left, () => die(12, 25, _white, _pip))
      ..placed(turn: 12, around: _right, () => die(74, 20, _gold, _goldPip));
  }

  static const _tiles = [
    Color(0xFFB98A5E), Color(0xFF7F9772), Color(0xFFC8A466), //
    Color(0xFF6F8B98), Color(0xFFAE7259),
  ];
  static const _snake = 'M92 18c18 8-14 20 4 32s-16 18 0 30';

  void _snakes(Canvas canvas) {
    const round = StrokeCap.round;
    canvas
      ..oval(75, 100, 62, 7, _ground)
      ..placed(at: const Offset(20, 8), () {
        canvas.box(0, 0, 110, 88, const Color(0xFF5A3820), radius: 8);
        for (var i = 0; i < 30; i++) {
          final (row, column) = (i ~/ 6, i % 6);
          canvas.box(
            5 + column * 16.7,
            5 + row * 15.6,
            16.7,
            15.6,
            _tiles[(row + column * 2) % 5],
          );
        }
        canvas
          ..stroke(
            'M20 80L48 22M32 84L60 26',
            const Color(0xFF4A2A12),
            3.5,
            cap: round,
          )
          ..stroke(
            'M22 76L34 80M27 66L39 70M32 56L44 60M37 46L49 50M42 36L54 40'
            'M46 27L58 31',
            const Color(0xFFC8915A),
            2.5,
            cap: round,
          )
          ..stroke(_snake, const Color(0xFF22340D), 11, cap: round)
          ..stroke(_snake, const Color(0xFF6B9438), 8, cap: round)
          ..oval(
            90,
            16,
            9,
            7,
            const Color(0xFF6B9438),
            edge: const Color(0xFF22340D),
            width: 2,
          )
          ..disc(87, 14, 2, const Color(0xFFF2D34A))
          ..disc(93, 14, 2, const Color(0xFFF2D34A))
          ..stroke('M90 22v5l-2 2M90 27l2 2', const Color(0xFFC4162A), 1.4);
      });
  }

  void _carrom(Canvas canvas) {
    const line = Color(0xFF3A1C0A);
    const dark = Color(0xFF2A2424);
    const light = Color(0xFFF6EAD0);
    const edge = Color(0xFF9A8460);
    canvas
      ..oval(75, 102, 60, 6, _ground)
      ..placed(at: const Offset(29, 6), () {
        canvas
          ..box(0, 0, 92, 92, const Color(0xFF5A2410), radius: 9)
          ..box(7, 7, 78, 78, const Color(0xFFECC98C));
        for (final (x, y) in [(12, 12), (80, 12), (12, 80), (80, 80)]) {
          canvas.disc(x * 1.0, y * 1.0, 5, const Color(0xFF120804));
        }
        canvas
          ..ring(46, 46, 15, line, 1.3)
          ..stroke('M24 70H68M24 74H68M24 18H68M24 22H68', line, 1)
          ..disc(46, 46, 4, const Color(0xFFC81E24));
        for (final (x, y) in [(40, 42), (52, 50), (46, 54)]) {
          canvas.disc(x * 1.0, y * 1.0, 4, light, edge: edge, width: .8);
        }
        for (final (x, y) in [(52, 42), (40, 50), (46, 38)]) {
          canvas.disc(x * 1.0, y * 1.0, 4, dark);
        }
        canvas
          ..disc(
            58,
            72,
            5.5,
            const Color(0xFFE4EEF4),
            edge: const Color(0xFF2EC4B6),
            width: 2,
          )
          ..drawPath(
            dashed(
              Path()
                ..moveTo(58, 72)
                ..lineTo(50, 52),
              1.5,
              3,
            ),
            Paint()
              ..color = const Color(0xFFFFFFFF)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4,
          );
      });
  }

  void _kat(Canvas canvas) {
    const line = Color(0xFF3A2410);
    const edge = Color(0xFF111111);
    canvas
      ..oval(75, 102, 60, 6, _ground)
      ..placed(at: const Offset(29, 6), () {
        canvas
          ..box(0, 0, 92, 92, const Color(0xFF8A5A2B), radius: 9)
          ..box(3, 3, 86, 86, const Color(0xFFC8955A), radius: 7);
        for (final inset in [10.0, 23.0, 36.0]) {
          final side = 92 - 2 * inset;
          canvas.frame(inset, inset, side, side, line, 2.6);
        }
        canvas.stroke(
          'M46 10v26M46 56v26M10 46h26M56 46h26',
          line,
          2.6,
          cap: StrokeCap.round,
        );
        for (final (x, y) in [(10, 10), (46, 10), (82, 10), (36, 56)]) {
          canvas.disc(
            x * 1.0,
            y * 1.0,
            6.5,
            const Color(0xFFF6ECD6),
            edge: edge,
          );
        }
        for (final (x, y) in [(23, 46), (69, 69), (56, 46)]) {
          canvas.disc(
            x * 1.0,
            y * 1.0,
            6.5,
            const Color(0xFF2A2020),
            edge: edge,
          );
        }
        canvas.stroke(
          'M4 10h84',
          const Color(0xD9FFD34D),
          3,
          cap: StrokeCap.round,
        );
      });
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.look != look || old.shadow != shadow || old.dice != dice;
}
