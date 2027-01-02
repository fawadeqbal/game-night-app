import 'dart:ui';

import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/archery/archery_film.dart';
import 'package:gn_game_render/src/archery/archery_pictures.dart';
import 'package:gn_game_render/src/archery/archery_scene.dart';

/// Shows a browser everything that there is to draw in an arrow's way, behind a
/// veil and before the game. A browser gets ready for each kind of drawing when
/// it first meets it, and would stand still for that in the middle of a shot.
final class ArcheryRehearsal {
  ArcheryRehearsal(double distance) : _scenes = _scenesAt(distance.round());

  static const _pulls = 18;

  final List<ArcheryScene Function(Size size)> _scenes;
  int _next = 0;

  bool get isOver => _next >= _scenes.length;

  /// Draws the next moment and hides it again.
  void paint(
    Canvas canvas,
    Size size,
    ArcheryPictures pictures,
    double middle,
  ) {
    if (!isOver) {
      final scene = _scenes[_next++](size);
      ArcheryPaint.paint(canvas, size, scene, pictures, middle: middle);
    }
    // In two halves: what lies under one sheet over everything isn't drawn.
    final half = Size(size.width, size.height / 2);
    final veil = Paint()..color = ArcheryColors.veil;
    canvas
      ..drawRect(Offset.zero & half, veil)
      ..drawRect(Offset(0, half.height) & half, veil);
  }

  static List<ArcheryScene Function(Size size)> _scenesAt(int distance) {
    final stand = ArcheryStand(
      ArcheryTarget.at(distance),
      wind: 2,
      stuck: const [StuckArrow(x: .1, z: .1, way: (.01, 1, -.05), seat: 0)],
    );
    final flight = ArcheryFlight.of(
      const ArcheryShot(x: 0, y: 0, held: 0),
      target: stand.target,
      wind: const ArcheryWind(0),
      seed: 1,
    );
    final film = ArcheryFilm(
      stand: stand,
      flight: flight,
      seat: 0,
      fromX: 0,
      fromY: 0,
      fromPull: 1,
    );
    return [
      for (final near in const [0.0, .5, .9])
        (_) => stand.aiming(x: 0, y: 0, pull: 0, time: 0, near: near),
      // Every picture of the bow, as each is new to the screen too.
      for (var n = 0; n <= _pulls; n++)
        (_) => stand.aiming(
          x: 0,
          y: 0,
          pull: n / _pulls,
          time: 0,
          tired: n / _pulls / 2,
          drift: const Offset(4000, 0),
        ),
      for (final part in const [.02, .1, .2, .35, .5, .65, .78, .86, .93, .98])
        (size) => film.at(film.airTime * part, size, time: part),
      for (final after in const [.03, .2, .4, 1.3])
        (size) => film.at(film.airTime + after, size, time: after),
    ];
  }
}
