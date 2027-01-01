import 'package:flutter/animation.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// How far everything is, each from 0 to 1: cards on their way to the pile,
/// the last ones turning over, and the pile on its way to who takes it.
typedef PileFrame = ({double fly, double flip, double sweep});

/// What happened in a game of Bluff, as the table shows it.
final class PileFilm {
  const PileFilm(this.event);

  static const _fly = Duration(milliseconds: 420);
  static const _rest = Duration(milliseconds: 80);
  static const _said = Duration(milliseconds: 520);

  /// Everyone looks at the one who called.
  static const _hush = Duration(milliseconds: 500);
  static const _flip = Duration(milliseconds: 420);

  /// Time to see what they were.
  static const _look = Duration(milliseconds: 2300);
  static const _sweep = Duration(milliseconds: 480);

  /// Time to read who won.
  static const _last = Duration(milliseconds: 1800);

  final BluffEvent event;

  /// From when everything it did can be seen.
  Duration get landing => switch (event) {
    BluffPlayed() => _fly,
    BluffPassed() => Duration.zero,
    BluffCalled() => _hush + _flip,
  };

  /// From when who won may be said.
  Duration get end => switch (event) {
    BluffPlayed() => _fly + _rest,
    BluffPassed(isCleared: true) => _said + _sweep,
    BluffPassed() => _said,
    BluffCalled() => _hush + _flip + _look + _sweep,
  };

  Duration get total => end + (event.winner == null ? Duration.zero : _last);

  PileFrame at(Duration time) => switch (event) {
    BluffPlayed() => (
      fly: Curves.easeOutCubic.transform(_share(time, _fly)),
      flip: 0,
      sweep: 0,
    ),
    BluffPassed(:final isCleared) => (
      fly: 1,
      flip: 0,
      sweep: isCleared
          ? Curves.easeIn.transform(_share(time - _said, _sweep))
          : 0,
    ),
    BluffCalled() => (
      fly: 1,
      flip: Curves.easeInOut.transform(_share(time - _hush, _flip)),
      sweep: Curves.easeInCubic.transform(
        _share(time - _hush - _flip - _look, _sweep),
      ),
    ),
  };

  static double _share(Duration part, Duration whole) =>
      (part.inMicroseconds / whole.inMicroseconds).clamp(0, 1);
}
