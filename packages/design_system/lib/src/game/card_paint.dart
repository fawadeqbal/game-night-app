import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/card_colors.dart';
import 'package:gn_design_system/src/game/art_canvas.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// The four suits as they are drawn.
enum CardSign {
  spade(
    'M12 2C13.5 6 22 10 22 15C22 18 19.8 19.6 17.5 19.6C15.6 19.6 14 18.6 '
    '13.2 17.2C13.3 19.4 14 21 15.6 22.4H8.4C10 21 10.7 19.4 10.8 17.2C10 '
    '18.6 8.4 19.6 6.5 19.6C4.2 19.6 2 18 2 15C2 10 10.5 6 12 2Z',
  ),
  heart(
    'M12 21.4C5 15.8 2 12.2 2 8.2C2 5.2 4.3 3 7 3C9.2 3 11 4.2 12 6.2C13 4.2 '
    '14.8 3 17 3C19.7 3 22 5.2 22 8.2C22 12.2 19 15.8 12 21.4Z',
    isRed: true,
  ),
  club(
    'M12 2.2A4.7 4.7 0 0 1 15.9 9.6A4.7 4.7 0 1 1 13.2 16.6C13.4 19 14.1 21 '
    '15.6 22.4H8.4C9.9 21 10.6 19 10.8 16.6A4.7 4.7 0 1 1 8.1 9.6A4.7 4.7 0 0 '
    '1 12 2.2Z',
  ),
  diamond(
    'M12 1.8C14 5.6 17 9.2 20.2 12C17 14.8 14 18.4 12 22.2C10 18.4 7 14.8 3.8 '
    '12C7 9.2 10 5.6 12 1.8Z',
    isRed: true,
  );

  const CardSign(this._path, {this.isRed = false});

  final String _path;
  final bool isRed;

  Color get color => isRed ? CardColors.red : CardColors.black;

  static const _units = 24.0;

  void paint(Canvas canvas, Offset at, double size, {Color? color}) =>
      canvas.placed(
        at: at - Offset(size / 2, size / 2),
        size: size / _units,
        () => canvas.drawPath(
          svgPath(_path),
          Paint()..color = color ?? this.color,
        ),
      );
}

/// Every card is drawn on a sheet of this size.
const cardUnits = Size(60, 84);
const _radius = Radius.circular(6);

/// A card face up: [rank] as it is printed, such as "10" or "K". The corner
/// that shows when cards lie over each other says it all.
void paintCardFace(
  Canvas canvas,
  Size size, {
  required String rank,
  required CardSign sign,
}) {
  canvas
    ..save()
    ..scale(size.width / cardUnits.width);
  _sheet(canvas, const [CardColors.paper, CardColors.paperEnd]);
  switch (rank) {
    case 'J' || 'Q' || 'K':
      _court(canvas, rank, sign);
    case 'A':
      sign.paint(canvas, const Offset(35, 51), 38);
    default:
      sign.paint(canvas, const Offset(40, 61), 28);
  }
  final isWide = rank.length > 1;
  final text = TextPainter(
    text: TextSpan(
      text: rank,
      style: GameType.display(
        isWide ? 23 : 26,
        letterSpacing: isWide ? -.06 : 0,
      ).copyWith(color: sign.color, height: 1),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  const middle = 13.5;
  text.paint(canvas, Offset(middle - text.width / 2, 3));
  text.dispose();
  sign.paint(canvas, const Offset(middle, 38), 16);
  canvas.restore();
}

/// A card face down: a window of stars, as in an old brick screen.
void paintCardBack(Canvas canvas, Size size) {
  canvas
    ..save()
    ..scale(size.width / cardUnits.width);
  _sheet(canvas, const [CardColors.backRim, CardColors.backRim]);
  final inner = RRect.fromRectAndRadius(
    (Offset.zero & cardUnits).deflate(3.4),
    const Radius.circular(3.6),
  );
  final line = Paint()
    ..color = CardColors.backLine
    ..style = PaintingStyle.stroke
    ..strokeWidth = .9;
  canvas
    ..drawRRect(
      inner,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [CardColors.back, CardColors.backEnd],
        ).createShader(inner.outerRect),
    )
    ..save()
    ..clipRRect(inner.deflate(2.6));
  const step = 11.8;
  for (var row = 0; row < 8; row++) {
    for (var column = 0; column < 6; column++) {
      _star(canvas, Offset(.5 + column * step, .7 + row * step), line);
    }
  }
  canvas
    ..restore()
    ..drawRRect(inner.deflate(2.6), line)
    ..restore();
}

/// Two squares over each other, one turned.
void _star(Canvas canvas, Offset at, Paint line) {
  const reach = 4.4;
  const far = reach * 1.38;
  canvas
    ..drawRect(Rect.fromCircle(center: at, radius: reach), line)
    ..drawPath(
      Path()
        ..moveTo(at.dx, at.dy - far)
        ..lineTo(at.dx + far, at.dy)
        ..lineTo(at.dx, at.dy + far)
        ..lineTo(at.dx - far, at.dy)
        ..close(),
      line,
    );
}

void _sheet(Canvas canvas, List<Color> colors) {
  final box = Offset.zero & cardUnits;
  final sheet = RRect.fromRectAndRadius(box, _radius);
  canvas
    ..drawRRect(
      sheet,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(box),
    )
    ..drawRRect(
      sheet.deflate(.4),
      Paint()
        ..color = CardColors.edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = .8,
    );
}

/// The jack, queen and king: a page in a cap, a lady with a shawl, and a king
/// with his turban, in the colour of the suit.
void _court(Canvas canvas, String rank, CardSign sign) {
  final isRed = sign.isRed;
  final robe = isRed ? CardColors.redRobe : CardColors.blackRobe;
  final robeEnd = isRed ? CardColors.redRobeEnd : CardColors.blackRobeEnd;
  const panel = Rect.fromLTWH(24, 6, 31, 72);
  final frame = RRect.fromRectAndRadius(panel, const Radius.circular(4));
  canvas
    ..drawRRect(
      frame,
      Paint()..color = isRed ? CardColors.redPanel : CardColors.blackPanel,
    )
    ..save()
    ..clipRRect(frame);
  canvas.placed(at: const Offset(39.5, 0), () {
    switch (rank) {
      case 'K':
        _king(canvas, robe, robeEnd);
      case 'Q':
        _queen(canvas, robe, robeEnd);
      default:
        _jack(canvas, robe, robeEnd);
    }
    sign.paint(canvas, const Offset(0, 66), 12, color: CardColors.gold);
  });
  canvas
    ..restore()
    ..drawRRect(
      frame,
      Paint()
        ..color = CardColors.goldShade
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
}

void _face(Canvas canvas) => canvas
  ..box(-3.2, 38, 6.4, 9, CardColors.skinShade)
  ..oval(0, 33, 7.4, 9, CardColors.skin)
  ..disc(-2.9, 32, .9, CardColors.hair)
  ..disc(2.9, 32, .9, CardColors.hair)
  ..stroke('M-4.6 29.6H-1.6M1.6 29.6H4.6', CardColors.hair, .9)
  ..stroke('M0 32.4V35.4', CardColors.skinShade, 1);

void _robe(Canvas canvas, Color robe, Color end) => canvas
  ..area('M-18 80V60C-18 50 -9 46 0 46C9 46 18 50 18 60V80Z', robe)
  ..area('M-5 45L0 58L5 45L8 47L2 80H-2L-8 47Z', end)
  ..stroke('M-8 47L-2 80M8 47L2 80', CardColors.gold, 1.4);

void _king(Canvas canvas, Color robe, Color end) {
  _robe(canvas, robe, end);
  _face(canvas);
  canvas
    ..area(
      'M-7.4 34C-7.4 44 -3 48 0 48C3 48 7.4 44 7.4 34C5 37.6 3 36.4 0 36.4C-3 '
      '36.4 -5 37.6 -7.4 34Z',
      CardColors.hair,
    )
    ..stroke('M-2 39.4H2', CardColors.skinShade, 1)
    ..area('M-10.5 27C-12 17 -6 12 0 12C6 12 12 17 10.5 27Z', robe)
    ..stroke(
      'M-10.4 25C-4 23 2 18 4 12.6M-10 20C-5 18 -2 15 -1 12M10.4 26C6 22 2 20 '
      '-2 20.6',
      end,
      1.2,
    )
    ..box(-10.6, 24.4, 21.2, 3.4, CardColors.gold, radius: 1.4)
    ..stroke('M0 24V13', CardColors.goldShade, 1.4)
    ..area('M0 9C4 11 3 16 0 19C-3 16 -4 11 0 9Z', CardColors.gold)
    ..disc(0, 15, 1.4, CardColors.red);
}

void _queen(Canvas canvas, Color robe, Color end) {
  canvas
    ..area(
      'M-12 50C-15 34 -11 15 0 15C11 15 15 34 12 50L18 62V80H-18V62Z',
      robe,
    )
    ..area('M-8.4 46C-11 32 -8 20 0 20C8 20 11 32 8.4 46Z', CardColors.hair);
  _robe(canvas, robe, end);
  _face(canvas);
  canvas
    ..area(
      'M-7.6 30C-7 22 -3 21 0 21C3 21 7 22 7.6 30C4 25 2 24 0 24C-2 24 -4 '
      '25 -7.6 30Z',
      CardColors.hair,
    )
    ..stroke(
      'M-12 48C-14.6 34 -11 15.6 0 15.6C11 15.6 14.6 34 12 48',
      CardColors.gold,
      1.4,
    )
    ..stroke('M0 15.6V24', CardColors.gold, 1.2)
    ..disc(0, 25.4, 1.7, CardColors.gold)
    ..oval(0, 37.8, 2, 1, CardColors.red)
    ..disc(-7.4, 38.4, 1.4, CardColors.gold)
    ..disc(7.4, 38.4, 1.4, CardColors.gold)
    ..stroke('M-5 47C-3 51 3 51 5 47', CardColors.gold, 1.5);
}

void _jack(Canvas canvas, Color robe, Color end) {
  _robe(canvas, robe, end);
  canvas.area(
    'M-8.6 38C-9.6 28 -7 22 0 22C7 22 9.6 28 8.6 38Z',
    CardColors.hair,
  );
  _face(canvas);
  canvas
    ..stroke(
      'M-4 37C-2 35.8 -1 36.2 0 36.8C1 36.2 2 35.8 4 37',
      CardColors.hair,
      1.3,
    )
    ..area('M-10 27C-10 18 -4 16 2 16C8 16 11 20 10 27Z', robe)
    ..box(-10.4, 24.6, 20.8, 3.4, end, radius: 1.5)
    ..stroke('M7 25C13 20 12 12 6 9', CardColors.gold, 2, cap: StrokeCap.round)
    ..disc(7, 25.6, 1.7, CardColors.gold);
}
