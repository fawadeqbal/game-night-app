import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

extension CardLook on PlayingCard {
  CardSign get sign => suit.sign;

  /// The rank as it is printed, in every language.
  String get print => printOf(rank);

  static String printOf(int rank) =>
      rank == 10 ? '10' : PlayingCard.ranks[rank - PlayingCard.lowest];
}

extension SuitLook on CardSuit {
  CardSign get sign => switch (this) {
    CardSuit.spades => CardSign.spade,
    CardSuit.hearts => CardSign.heart,
    CardSuit.clubs => CardSign.club,
    CardSuit.diamonds => CardSign.diamond,
  };
}

/// How high a card is for its width.
final cardHeight = cardUnits.height / cardUnits.width;

/// Paints a card round [at]. Without a [card] it lies face down. [flip] goes
/// from 0, face down, to 1. [edge] is a line round it.
void paintCard(
  Canvas canvas, {
  required Offset at,
  required double width,
  PlayingCard? card,
  double turn = 0,
  double flip = 1,
  double alpha = 1,
  double lift = 0,
  Color? edge,
  bool isVeiled = false,
}) {
  final size = Size(width, width * cardHeight);
  final box = Offset.zero & size;
  final round = Radius.circular(width * .1);
  final sheet = RRect.fromRectAndRadius(box, round);
  final isFaceUp = card != null && flip > .5;
  final side = card == null ? 1.0 : math.cos(flip * math.pi).abs();
  final isFaint = alpha < 1;
  if (alpha <= 0) return;
  canvas.save();
  if (isFaint) {
    canvas.saveLayer(
      Rect.fromCircle(center: at, radius: size.longestSide),
      Paint()..color = CardColors.paper.withValues(alpha: alpha),
    );
  }
  canvas
    ..translate(at.dx, at.dy)
    ..rotate(turn)
    ..scale(math.max(side, .02), 1)
    ..translate(-size.width / 2, -size.height / 2)
    ..drawRRect(
      sheet.shift(Offset(0, width * (.05 + .16 * lift))),
      Paint()..color = lift > 0 ? CardColors.near : CardColors.drop,
    );
  if (isFaceUp) {
    paintCardFace(canvas, size, rank: card.print, sign: card.sign);
  } else {
    paintCardBack(canvas, size);
  }
  if (isVeiled) canvas.drawRRect(sheet, Paint()..color = CardColors.veil);
  if (edge != null) {
    canvas.drawRRect(
      sheet.inflate(width * .012),
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * .06,
    );
  }
  if (isFaint) canvas.restore();
  canvas.restore();
}

/// A card on its own. Null is one face down.
class CardView extends StatelessWidget {
  const CardView(
    this.card, {
    required this.width,
    this.isVeiled = false,
    this.edge,
    super.key,
  });

  final PlayingCard? card;
  final double width;

  /// It can't be played now.
  final bool isVeiled;
  final Color? edge;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width * cardHeight),
    painter: _CardPainter(card, edge, isVeiled: isVeiled),
  );
}

class _CardPainter extends CustomPainter {
  const _CardPainter(this.card, this.edge, {required this.isVeiled});

  final PlayingCard? card;
  final Color? edge;
  final bool isVeiled;

  @override
  void paint(Canvas canvas, Size size) => paintCard(
    canvas,
    at: size.center(Offset.zero),
    width: size.width,
    card: card,
    edge: edge,
    isVeiled: isVeiled,
  );

  @override
  bool shouldRepaint(_CardPainter old) =>
      old.card != card || old.edge != edge || old.isVeiled != isVeiled;
}

/// A suit on a small piece of paper, for where there is no whole card.
class SuitSign extends StatelessWidget {
  const SuitSign(this.suit, {this.size = 20, this.isBare = false, super.key});

  final CardSuit suit;
  final double size;

  /// Without the paper, where it already lies on some.
  final bool isBare;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _SuitPainter(suit, isBare: isBare),
  );
}

class _SuitPainter extends CustomPainter {
  const _SuitPainter(this.suit, {required this.isBare});

  final CardSuit suit;
  final bool isBare;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    if (!isBare) {
      canvas
        ..drawCircle(middle, size.width / 2, Paint()..color = CardColors.paper)
        ..drawCircle(
          middle,
          size.width / 2 - size.width * .03,
          Paint()
            ..color = CardColors.goldShade
            ..style = PaintingStyle.stroke
            ..strokeWidth = size.width * .06,
        );
    }
    suit.sign.paint(canvas, middle, size.width * (isBare ? .94 : .66));
  }

  @override
  bool shouldRepaint(_SuitPainter old) =>
      old.suit != suit || old.isBare != isBare;
}

/// A few cards in a fan, for the rules. Null is a card face down.
class CardsPicture extends StatelessWidget {
  const CardsPicture(this.cards, {this.chosen, super.key});

  final List<PlayingCard?> cards;

  /// The one that matters, from 0.
  final int? chosen;

  static const double _size = 54;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(_size),
    painter: _FanPainter(cards, chosen),
  );
}

class _FanPainter extends CustomPainter {
  const _FanPainter(this.cards, this.chosen);

  final List<PlayingCard?> cards;
  final int? chosen;

  static const _turn = .2;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width * (cards.length < 3 ? .56 : .48);
    final middle = (cards.length - 1) / 2;
    final step = cards.length == 1
        ? 0.0
        : (size.width - width) / (cards.length - 1);
    for (final (at, card) in cards.indexed) {
      final away = at - middle;
      paintCard(
        canvas,
        at: Offset(
          size.width / 2 + away * step,
          size.height / 2 + away.abs() * size.width * .05,
        ),
        width: width,
        card: card,
        turn: away * _turn * 2 / math.max(1, cards.length - 1),
        edge: at == chosen ? CardColors.chosen : null,
      );
    }
  }

  @override
  bool shouldRepaint(_FanPainter old) =>
      old.cards != cards || old.chosen != chosen;
}
