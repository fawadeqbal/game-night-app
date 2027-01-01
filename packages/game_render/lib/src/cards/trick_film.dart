import 'package:flutter/animation.dart';

/// How far everything is: the card on its way to the table, and the trick on
/// its way to who took it. Both go from 0 to 1.
typedef TrickFrame = ({double fly, double sweep});

/// A card that is played, as the table shows it. The last one of a trick lies
/// there for a moment, and then the trick goes to who took it.
final class TrickFilm {
  const TrickFilm({
    this.isCard = true,
    this.isFull = false,
    this.isHandOver = false,
    this.isOver = false,
  });

  static const _fly = Duration(milliseconds: 300);
  static const _rest = Duration(milliseconds: 60);

  /// Time to see who took the trick.
  static const _look = Duration(milliseconds: 800);
  static const _sweep = Duration(milliseconds: 360);

  /// Something said, such as the suit that was called.
  static const _said = Duration(milliseconds: 900);

  /// Time to read how the hand ended.
  static const _read = Duration(milliseconds: 4400);

  /// The same for the game. The results say the rest.
  static const _last = Duration(milliseconds: 1500);

  /// False for something that was said.
  final bool isCard;
  final bool isFull;
  final bool isHandOver;
  final bool isOver;

  /// From when everything it did can be seen.
  Duration get landing => isCard ? _fly : Duration.zero;

  /// From when the table is empty and says how the hand ended.
  Duration get end => _fly + _look + _sweep;

  Duration get total => !isCard
      ? _said
      : isFull
      ? end +
            (isOver
                ? _last
                : isHandOver
                ? _read
                : Duration.zero)
      : _fly + _rest;

  TrickFrame at(Duration time) => (
    fly: Curves.easeOutCubic.transform(_share(time, _fly)),
    sweep: isFull
        ? Curves.easeInCubic.transform(_share(time - _fly - _look, _sweep))
        : 0,
  );

  static double _share(Duration part, Duration whole) =>
      (part.inMicroseconds / whole.inMicroseconds).clamp(0, 1);
}
