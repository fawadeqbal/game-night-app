import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/archery/archery_camera.dart';
import 'package:gn_game_render/src/archery/arrow_paint.dart';

/// The target on its stand, with its shadow on the lawn and a small flag that
/// shows the wind.
abstract final class TargetPaint {
  /// What its picture holds, in metres, as `tools/art/archery/target.py`
  /// makes it.
  static const wide = 1.8;
  static const low = -.06;
  static const high = 2.19;
  static const _half = .665;
  static const _middle = 1.3;

  static const _across = 6;
  static const _tall = 8;
  static final _corners = Uint16List.fromList([
    for (var j = 0; j < _tall; j++)
      for (var i = 0; i < _across; i++)
        for (final k in const [0, 1, 2, 2, 1, 3])
          j * (_across + 1) + i + (k & 1) + (k >> 1) * (_across + 1),
  ]);
  static final _still = Float64List.fromList([
    for (var i = 0; i < 16; i++) i % 5 == 0 ? 1 : 0,
  ]);

  static void paint(
    Canvas canvas,
    ArcheryCamera camera,
    Image picture,
    double far,
  ) {
    if (camera.depth((0, far, _middle)) < .4) return;
    _paintShadow(canvas, camera, far);
    final places = Float32List((_across + 1) * (_tall + 1) * 2);
    final inPicture = Float32List(places.length);
    for (var j = 0; j <= _tall; j++) {
      for (var i = 0; i <= _across; i++) {
        final n = (j * (_across + 1) + i) * 2;
        final there = camera.show((
          (i / _across - .5) * wide,
          far,
          high + (low - high) * j / _tall,
        ));
        places[n] = there.dx;
        places[n + 1] = there.dy;
        inPicture[n] = i / _across * picture.width;
        inPicture[n + 1] = j / _tall * picture.height;
      }
    }
    final vertices = Vertices.raw(
      VertexMode.triangles,
      places,
      textureCoordinates: inPicture,
      indices: _corners,
    );
    canvas.drawVertices(
      vertices,
      BlendMode.srcOver,
      Paint()
        ..shader = ImageShader(
          picture,
          TileMode.decal,
          TileMode.decal,
          _still,
          filterQuality: FilterQuality.medium,
        ),
    );
    vertices.dispose();
  }

  // The shadow is a net of points that are darker or lighter, so that its soft
  // edge costs nothing. They lie closer together where that edge is.
  static const _shadowX = [
    -.76, -.70, -.63, -.565, -.50, 0.0, .50, .565, .63, .70, .76, //
  ];
  static const _shadowZ = [
    0.0, .30, .58, .63, .68, .74, 1.3, 1.86, 1.94, 2.0, 2.06, //
  ];
  static const _shadowRow = 11;

  static final _shadowSpots = () {
    final out = Float32List(_shadowRow * _shadowRow * 3);
    const sun = ArrowPaint.sun;
    var n = 0;
    for (final z in _shadowZ) {
      for (final x in _shadowX) {
        final long = z / sun.$3;
        out[n++] = x - sun.$1 * long;
        out[n++] = .1 - sun.$2 * long;
        out[n++] = .02;
      }
    }
    return out;
  }();

  static final _shadowColors = Int32List.fromList([
    for (final z in _shadowZ)
      for (final x in _shadowX)
        (_dark(x.abs(), z) * 128).round() << 24 |
            (ArcheryColors.shadow.toARGB32() & 0xFFFFFF),
  ]);

  /// How dark it is under [x] and [z] of the target, 0 to 1.
  static double _dark(double x, double z) {
    double edge(double inside, double soft) =>
        ((inside / soft + 1) / 2).clamp(0.0, 1.0);
    final board =
        edge(_half - x, .05 + z * .02) *
        edge(z - (_middle - _half), .06) *
        edge(_middle + _half - z, .08);
    final legs = z > .7 ? 0.0 : edge(.045 - (x - .6).abs(), .05);
    return math.max(board, legs);
  }

  static final _shadowCorners = Uint16List.fromList([
    for (var j = 0; j < _shadowRow - 1; j++)
      for (var i = 0; i < _shadowRow - 1; i++)
        for (final k in const [0, 1, 2, 2, 1, 3])
          j * _shadowRow + i + (k & 1) + (k >> 1) * _shadowRow,
  ]);

  static void _paintShadow(Canvas canvas, ArcheryCamera camera, double far) {
    final spots = Float32List.fromList(_shadowSpots);
    for (var n = 1; n < spots.length; n += 3) {
      spots[n] += far;
    }
    final places = Float32List(_shadowRow * _shadowRow * 2);
    camera.showAll(spots, places);
    final vertices = Vertices.raw(
      VertexMode.triangles,
      places,
      colors: _shadowColors,
      indices: _shadowCorners,
    );
    canvas.drawVertices(vertices, BlendMode.dst, Paint());
    vertices.dispose();
  }

  static const _strips = 28;
  static const _flagLong = .46;
  static const _flagTall = .27;

  /// The flag at the top of the pole. [across] is the wind to the right in
  /// metres a second, [time] in seconds.
  static void paintFlag(
    Canvas canvas,
    ArcheryCamera camera,
    double far,
    double across,
    double time,
  ) {
    final top = (0.0, far + .04, high + .01);
    if (camera.depth(top) < .4) return;
    final force = (across.abs() / 4.5).clamp(0.0, 1.0);
    final way = across < 0 ? -1.0 : 1.0;
    // It hangs in still air and stands out in a strong wind.
    final hang = (1 - force) * (1 - force) * 1.25 + .06;
    final quick = 3 + force * 9;
    (Spot, Spot, double) at(int i) {
      final s = i / _strips;
      final wave =
          math.sin(s * 7 - time * quick) * .5 +
          math.sin(s * 12 - time * quick * 1.7 + 1) * .25;
      final beat = wave * (.035 + .05 * force) * s;
      final droop = hang + math.sin(time * 1.3 + s * 2) * .06 * (1 - force);
      final x = way * s * _flagLong * math.cos(droop) + beat * .25;
      final z = -s * _flagLong * math.sin(droop) + beat * .5;
      final tall = _flagTall * (1 - s * .86);
      final lean = (1 - force) * s * .05;
      final bend =
          math.cos(s * 7 - time * quick) * .6 +
          math.cos(s * 12 - time * quick * 1.7 + 1) * .35;
      return (
        (top.$1 + x, top.$2 + beat, top.$3 + z - .01),
        (top.$1 + x - way * lean, top.$2 + beat, top.$3 + z - .01 - tall),
        bend,
      );
    }

    final places = Float32List((_strips + 1) * 4);
    final colors = Int32List((_strips + 1) * 2);
    final edge = <Offset>[];
    for (var i = 0; i <= _strips; i++) {
      final (upper, lower, bend) = at(i);
      final a = camera.show(upper);
      final b = camera.show(lower);
      places.setAll(i * 4, [a.dx, a.dy, b.dx, b.dy]);
      final shade = (.34 + bend * way * .52).clamp(0.0, 1.0);
      // A little darker toward its foot, which hangs away from the sun.
      for (final (k, more) in const [(0, 0.0), (1, .16)]) {
        colors[i * 2 + k] = Color.lerp(
          ArcheryColors.flag,
          ArcheryColors.flagShade,
          (shade + more).clamp(0.0, 1.0),
        )!.toARGB32();
      }
      edge
        ..insert(0, a)
        ..add(b);
    }
    final vertices = Vertices.raw(
      VertexMode.triangleStrip,
      places,
      colors: colors,
    );
    // The smooth edge comes from the plain shape under it.
    canvas
      ..drawPath(
        Path()..addPolygon(edge, true),
        Paint()
          ..color = Color.lerp(
            ArcheryColors.flag,
            ArcheryColors.flagShade,
            .45,
          )!,
      )
      ..drawVertices(vertices, BlendMode.dst, Paint());
    vertices.dispose();
  }
}
