import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/game/art_canvas.dart';
import 'package:gn_design_system/src/game/card_paint.dart';

/// What the cards of a picture turn round, below it.
const cardsAt = Offset(75, 118);

/// How far each is turned, in degrees.
List<double> cardTurns({required bool isFour}) =>
    isFour ? const [-30, -10, 10, 30] : const [-25, 0, 25];

void _card(Canvas canvas, double turn, void Function(Size size) paint) =>
    canvas.placed(turn: turn, around: cardsAt, () {
      canvas.placed(
        at: const Offset(49, 16),
        size: 52 / cardUnits.width,
        () => paint(cardUnits),
      );
    });

/// The ace, king and queen of spades: the suit that was called.
void paintRungArt(Canvas canvas, {required Color ground}) => _fan(
  canvas,
  ground,
  const [('Q', CardSign.spade), ('A', CardSign.spade), ('K', CardSign.spade)],
);

/// A spade that breaks a run of hearts.
void paintCallBreakArt(Canvas canvas, {required Color ground}) =>
    _fan(canvas, ground, const [
      ('9', CardSign.heart),
      ('J', CardSign.heart),
      ('K', CardSign.heart),
      ('2', CardSign.spade),
    ]);

/// Cards face down, and the one that isn't what they said.
void paintBluffArt(Canvas canvas, {required Color ground}) =>
    _fan(canvas, ground, const [null, null, ('J', CardSign.diamond)]);

/// Null is a card face down.
void _fan(Canvas canvas, Color ground, List<(String, CardSign)?> cards) {
  canvas.oval(75, 101, 62, 7, ground);
  final turns = cardTurns(isFour: cards.length == 4);
  for (final (at, card) in cards.indexed) {
    _card(
      canvas,
      turns[at],
      (size) => switch (card) {
        null => paintCardBack(canvas, size),
        (final rank, final sign) => paintCardFace(
          canvas,
          size,
          rank: rank,
          sign: sign,
        ),
      },
    );
  }
}
