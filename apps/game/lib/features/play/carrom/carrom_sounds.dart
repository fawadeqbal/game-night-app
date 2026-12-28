import 'package:game_night/app/cues.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Lets the player hear and feel a shot while it runs over the board.
final class CarromSounds {
  static const _betweenKnocks = Duration(milliseconds: 35);

  /// Nobody hears a piece that is barely touched.
  static const _softest = .06;

  int _heard = 0;
  Duration _lastKnock = -_betweenKnocks;

  /// For the next shot.
  void reset() {
    _heard = 0;
    _lastKnock = -_betweenKnocks;
  }

  /// Everything up to [now] that wasn't heard yet.
  void hear(CarromFilm film, Duration now, GiveCue give) {
    final moments = film.moments;
    while (_heard < moments.length && moments[_heard].$1 <= now) {
      switch (moments[_heard++].$2) {
        case CarromPocketed(id: null):
          give(Cue.loss);
        case CarromPocketed():
          give(Cue.pocket);
        case CarromKnock(:final force):
          _knock(now, force, give);
      }
    }
  }

  /// A break is dozens of knocks at once: only those that can be told apart.
  void _knock(Duration now, double force, GiveCue give) {
    if (force < _softest || now - _lastKnock < _betweenKnocks) return;
    _lastKnock = now;
    give(Cue.knock, volume: force.clamp(.15, 1));
  }
}
