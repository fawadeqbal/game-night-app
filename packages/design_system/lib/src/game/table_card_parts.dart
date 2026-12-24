import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/table_card.dart';
import 'package:gn_design_system/src/looks/look_art.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.tslock`: a dark round lock badge.
class TableLock extends StatelessWidget {
  const TableLock({super.key});

  static const fill = Color(0xB80A080E);
  static const ring = Color(0x59FFFFFF);

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: fill,
      shape: BoxShape.circle,
      boxShadow: [
        cssShadow(0, 6, 14, const Color(0x66000000)),
        cssShadow(0, 0, 0, ring, spread: 2),
      ],
    ),
    child: const CustomPaint(painter: _LockPainter()),
  );
}

class _LockPainter extends CustomPainter {
  const _LockPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // ECO_IC.lock, 18 px in a 38 px badge.
    canvas
      ..translate(10, 10)
      ..scale(18 / 24);
    final p = Paint()
      ..color = GameColors.onFelt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(5, 10.5, 14, 10),
          const Radius.circular(2.2),
        ),
        p,
      )
      ..drawPath(
        Path()
          ..moveTo(8.5, 10.5)
          ..lineTo(8.5, 8)
          ..arcToPoint(
            const Offset(15.5, 8),
            radius: const Radius.circular(3.5),
          )
          ..lineTo(15.5, 10.5),
        p,
      );
  }

  @override
  bool shouldRepaint(_LockPainter old) => false;
}

/// `.tspop`: a gold band across the top right corner.
class TableRibbon extends StatelessWidget {
  const TableRibbon(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Positioned(
    top: 12,
    right: -30,
    child: Transform.rotate(
      angle: 38 * 3.141592653589793 / 180,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 3),
        decoration: BoxDecoration(
          color: GameColors.gold,
          boxShadow: [cssShadow(0, 2, 6, const Color(0x4D000000))],
        ),
        child: Text(
          label.toUpperCase(),
          style: GameType.body(
            10,
            weight: GameFonts.black,
          ).copyWith(letterSpacing: .6, color: GameColors.goldInk),
        ),
      ),
    ),
  );
}

/// The picture of a card with round corners, or its colours until that is read.
class ScenePainter extends CustomPainter {
  ScenePainter(
    this.art, {
    required this.light,
    required this.dark,
    required this.isDimmed,
  }) : super(repaint: art);

  final LookArt art;
  final Color light;
  final Color dark;

  /// Over a table that isn't open yet.
  final bool isDimmed;

  static const _dim = Color(0x80080610);

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(
      box,
      const Radius.circular(TableCard.radius),
    );
    final image = art.image;
    // The picture fills the shape, which costs less than a clip.
    final fill = image == null
        ? LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [light, dark],
          ).createShader(box)
        : ImageShader(
            image,
            TileMode.clamp,
            TileMode.clamp,
            Matrix4.diagonal3Values(
              size.width / image.width,
              size.height / image.height,
              1,
            ).storage,
            filterQuality: FilterQuality.medium,
          );
    canvas.drawRRect(shape, Paint()..shader = fill);
    if (isDimmed) canvas.drawRRect(shape, Paint()..color = _dim);
  }

  @override
  bool shouldRepaint(ScenePainter old) =>
      old.art != art ||
      old.light != light ||
      old.dark != dark ||
      old.isDimmed != isDimmed;
}

/// The line just inside a card's edge.
class CardRim extends CustomPainter {
  const CardRim(this.color, this.width);

  final Color color;
  final double width;

  static const plain = Color(0x40FFFFFF);

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(width / 2),
      Radius.circular(TableCard.radius - width / 2),
    ),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width,
  );

  @override
  bool shouldRepaint(CardRim old) => old.color != color || old.width != width;
}

/// A shadow without a blur, which would be drawn anew with every step of a
/// swipe.
const _shade = Shadow(offset: Offset(0, 2), color: Color(0x80000000));

/// The name of a card and the line under it.
class CardName extends StatelessWidget {
  const CardName(this.name, {this.tagline, super.key});

  final String name;
  final String? tagline;

  @override
  Widget build(BuildContext context) => Column(
    spacing: TallScript.gap(context, 2),
    children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          name,
          style: GameType.display(FontSizes.h1L, letterSpacing: 0).copyWith(
            height: 1.1,
            color: GameColors.onFelt,
            shadows: const [_shade],
          ),
        ),
      ),
      if (tagline case final tagline?)
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            tagline,
            style: GameType.body(
              FontSizes.body,
              weight: GameFonts.extraBold,
              height: 1.15,
            ).copyWith(color: GameColors.onFelt),
          ),
        ),
    ],
  );
}

/// What a table is played for, large on the table.
class CardPrize extends StatelessWidget {
  const CardPrize(this.prize, {super.key});

  final TableNumber prize;

  static const _label = Color(0xFFFFE7A3);
  static const _depth = Shadow(offset: Offset(0, 4), color: Color(0x99000000));
  static const double _size = 72;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        prize.label.toUpperCase(),
        maxLines: 1,
        style: GameType.body(
          FontSizes.body,
          weight: GameFonts.black,
          height: 1.1,
        ).copyWith(letterSpacing: 2.4, color: _label, shadows: const [_shade]),
      ),
      Flexible(
        child: FittedBox(
          child: DefaultTextStyle.merge(
            style: GameType.display(_size, letterSpacing: 0).copyWith(
              height: 1.05,
              color: GameColors.onFelt,
              shadows: const [_depth],
            ),
            child: prize.value,
          ),
        ),
      ),
    ],
  );
}

/// One or two facts side by side in a dark pill.
class CardFacts extends StatelessWidget {
  const CardFacts(this.facts, {super.key});

  final List<TableNumber> facts;

  static const _fill = Color(0xFF15101F);
  static const _edge = Color(0x59FFE7A3);
  static const _quiet = Color(0xD9FFFFFF);
  static const _line = Color(0x4DFFFFFF);

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
      decoration: BoxDecoration(
        color: _fill,
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: _edge, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          for (final (i, fact) in facts.indexed) ...[
            if (i > 0)
              Container(
                width: 1.5,
                height: 20,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                color: _line,
              ),
            Text(
              fact.label,
              style: GameType.body(
                FontSizes.bodyL,
                weight: GameFonts.extraBold,
                height: 1.1,
              ).copyWith(color: _quiet),
            ),
            DefaultTextStyle.merge(
              style: GameType.display(
                FontSizes.h2,
                letterSpacing: 0,
              ).copyWith(height: 1.1, color: GameColors.onFelt),
              child: fact.value,
            ),
          ],
        ],
      ),
    ),
  );
}
