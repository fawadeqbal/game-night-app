import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/cards/card_spots.dart';
import 'package:gn_game_render/src/cards/card_view.dart';
import 'package:gn_game_render/src/cards/pile_film.dart';

/// What is happening to the pile now. [from] is the place of who did it, and
/// [to] of who takes the pile. Without one it is put away.
typedef PileShowing = ({
  PileFilm film,
  Animation<double> time,
  int from,
  int? to,
});

/// The pile of a game of Bluff: cards face down, the last ones on top of it.
class PileTableView extends StatelessWidget {
  const PileTableView({
    required this.spots,
    required this.pile,
    required this.last,
    this.claimed,
    this.showing,
    super.key,
  });

  final CardSpots spots;

  /// How many cards lie there, and how many of them came last.
  final int pile;
  final int last;

  /// The rank they are said to have.
  final int? claimed;
  final PileShowing? showing;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: spots.size,
      painter: _PilePainter(spots, pile, last, claimed, showing),
    ),
  );
}

class _PilePainter extends CustomPainter {
  _PilePainter(this.spots, this.pile, this.last, this.claimed, this.showing)
    : super(repaint: showing?.time);

  final CardSpots spots;
  final int pile;
  final int last;
  final int? claimed;
  final PileShowing? showing;

  /// More than these look the same.
  static const _most = 16;

  /// How far apart the last cards lie.
  static const _spread = .5;

  double get _width => spots.card * .9;
  Offset get _middle => spots.center;

  /// Card number [index] lies a little askew, always in the same way.
  (Offset, double) _inPile(int index) => (
    _middle +
        Offset(
          ((index * 37) % 17 - 8) * _width * .022,
          ((index * 29) % 13 - 6) * _width * .022,
        ),
    ((index * 53) % 41 - 20) * math.pi / 180,
  );

  /// Card number [index] of the [count] that came last.
  (Offset, double) _inFan(int index, int count, {double wide = _spread}) {
    final away = index - (count - 1) / 2;
    return (
      _middle +
          Offset(away * _width * wide, away.abs() * _width * .05 - _width * .1),
      away * .09,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final showing = this.showing;
    final event = showing?.film.event;
    final frame = showing == null
        ? const (fly: 1.0, flip: 0.0, sweep: 0.0)
        : showing.film.at(showing.film.total * showing.time.value);
    if (frame.sweep >= 1) return;
    final goal = switch (showing?.to) {
      null => Offset(_middle.dx, -_width),
      final place => spots.seatAt(place),
    };
    void card(Offset at, double turn, {PlayingCard? face, double lift = 0}) =>
        paintCard(
          canvas,
          at: Offset.lerp(at, goal, frame.sweep)!,
          width: _width * (1 - .4 * frame.sweep),
          turn: turn,
          card: face,
          flip: face == null ? 1 : frame.flip,
          lift: lift,
          alpha: 1 - frame.sweep * .7,
          edge: face != null && frame.flip >= 1
              ? (event! as BluffCalled).isLie && face.rank != claimed
                    ? CardColors.red
                    : CardColors.chosen
              : null,
        );

    // While new cards come, the ones before them lie in the pile already.
    final isComing = event is BluffPlayed;
    final under = isComing ? pile : pile - last;
    for (var at = math.max(0, under - _most); at < under; at++) {
      final (spot, turn) = _inPile(at);
      card(spot, turn);
    }
    final coming = isComing ? event.count : last;
    final shown = event is BluffCalled ? event.shown : null;
    for (var at = 0; at < coming; at++) {
      final wide = _spread + (shown == null ? 0 : .35 * frame.flip);
      final (spot, turn) = _inFan(at, coming, wide: wide);
      if (isComing) {
        final from = spots.seatAt(showing!.from);
        card(
          Offset.lerp(from, spot, frame.fly)!,
          turn * frame.fly,
          lift: frame.fly < 1 ? 1 : 0,
        );
      } else {
        card(spot, turn, face: shown?.elementAtOrNull(at));
      }
    }
  }

  @override
  bool shouldRepaint(_PilePainter old) =>
      old.pile != pile ||
      old.last != last ||
      old.claimed != claimed ||
      old.showing != showing ||
      old.spots.size != spots.size;
}
