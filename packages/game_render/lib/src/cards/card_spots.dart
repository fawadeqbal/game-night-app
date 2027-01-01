import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_game_render/src/cards/card_view.dart';

/// Where everyone sits round a card table. Place 0 is this player, at the foot
/// with their cards below it. The others follow in the order of the game, with
/// the next one on the right, because cards go round that way.
@immutable
final class CardSpots {
  const CardSpots(this.size, {required this.players, required this.seat});

  final Size size;
  final int players;

  /// How big a seat is.
  final Size seat;

  double get _right => size.width - seat.width / 2;
  double get _left => seat.width / 2;
  double get _top => seat.height / 2;
  double get _middle => size.width / 2;

  /// The middle of a seat.
  Offset seatAt(int place) {
    final low = math.max(_top, size.height - seat.height / 2);
    final half = (_top + low) / 2;
    final side = seat.width / 2 + 5;
    final others = switch (players) {
      <= 2 => [Offset(_middle, _top)],
      3 => [Offset(_right, half * .8), Offset(_left, half * .8)],
      4 => [Offset(_right, half), Offset(_middle, _top), Offset(_left, half)],
      5 => [
        Offset(_right, (half + low) / 2),
        Offset(_middle + side, _top),
        Offset(_middle - side, _top),
        Offset(_left, (half + low) / 2),
      ],
      _ => [
        Offset(_right, low),
        Offset(_right, math.min(low - seat.height - 4, _top + 10)),
        Offset(_middle, _top),
        Offset(_left, math.min(low - seat.height - 4, _top + 10)),
        Offset(_left, low),
      ],
    };
    return place == 0
        ? Offset(_middle, size.height + seat.height / 2)
        : others[math.min(place, others.length) - 1];
  }

  /// Whether someone sits over the middle.
  bool get _hasTop => players != 3;

  /// The middle of what the seats leave free.
  Offset get center => Offset(
    _middle,
    _hasTop ? (seat.height + size.height) / 2 : size.height / 2,
  );

  double get _free => size.height - (_hasTop ? seat.height : 0);

  static const _step = .32;

  /// How wide a card in the middle is.
  double get card {
    final byHeight = (_free - 10) / (cardHeight * (1 + _step * 1.5));
    final byWidth = (size.width - 2 * seat.width - 12) / 2.3;
    return math.min(byHeight, byWidth).clamp(36, 92).floorToDouble();
  }

  /// Where the card of [place] lies in a trick of four, and how it is turned.
  (Offset, double) cardAt(int place) {
    final wide = card * .66;
    final high = card * cardHeight * _step * .75;
    final (x, y, turn) = switch (place) {
      0 => (0.0, high, .03),
      1 => (wide, -2.0, .09),
      2 => (0.0, -high, -.03),
      _ => (-wide, 2.0, -.09),
    };
    return (center + Offset(x, y), turn);
  }
}
