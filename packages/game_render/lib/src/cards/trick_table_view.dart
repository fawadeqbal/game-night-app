import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/cards/card_spots.dart';
import 'package:gn_game_render/src/cards/card_view.dart';
import 'package:gn_game_render/src/cards/trick_film.dart';

/// A card on the table, and the place of who played it.
typedef PlacedCard = ({PlayingCard card, int place});

/// A card that is being played now. [from] is where it was in the hand, when
/// that can be seen. [winner] is the place of who takes the trick with it.
typedef TrickShowing = ({
  TrickFilm film,
  Animation<double> time,
  PlacedCard? played,
  Offset? from,
  int? winner,
});

/// A trick in the middle of a table of four.
class TrickTableView extends StatelessWidget {
  const TrickTableView({
    required this.spots,
    required this.trick,
    this.best,
    this.showing,
    super.key,
  });

  final CardSpots spots;

  /// What lies there already, in order.
  final List<PlacedCard> trick;

  /// The place of the best card so far.
  final int? best;
  final TrickShowing? showing;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: spots.size,
      painter: _TrickPainter(spots, trick, best, showing),
    ),
  );
}

class _TrickPainter extends CustomPainter {
  _TrickPainter(this.spots, this.trick, this.best, this.showing)
    : super(repaint: showing?.time);

  final CardSpots spots;
  final List<PlacedCard> trick;
  final int? best;
  final TrickShowing? showing;

  @override
  void paint(Canvas canvas, Size size) {
    final width = spots.card;
    final showing = this.showing;
    final frame = showing == null
        ? const (fly: 1.0, sweep: 0.0)
        : showing.film.at(showing.film.total * showing.time.value);
    if (frame.sweep >= 1) return;
    final winner = showing?.winner;
    final hasLanded = frame.fly >= 1;
    void card(PlacedCard one, {double fly = 1}) {
      final (at, turn) = spots.cardAt(one.place);
      final from = one.place == 0
          ? showing?.from ?? spots.seatAt(0)
          : spots.seatAt(one.place);
      final there = Offset.lerp(from, at, fly)!;
      final to = winner == null ? there : spots.seatAt(winner);
      final leads = hasLanded && winner != null
          ? one.place == winner
          : trick.length + (showing?.played == null ? 0 : 1) > 1 &&
                one.place == best;
      paintCard(
        canvas,
        at: Offset.lerp(there, to, frame.sweep)!,
        width: width * (1 - .5 * frame.sweep),
        card: one.card,
        turn: turn * fly,
        lift: fly < 1 ? 1 : 0,
        alpha: 1 - frame.sweep * .6,
        edge: leads ? CardColors.chosen : null,
      );
    }

    trick.forEach(card);
    if (showing?.played case final played?) card(played, fly: frame.fly);
  }

  @override
  bool shouldRepaint(_TrickPainter old) =>
      old.trick != trick ||
      old.best != best ||
      old.showing != showing ||
      old.spots.size != spots.size;
}
