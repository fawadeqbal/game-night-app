import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/game/die_body.dart';
import 'package:gn_design_system/src/game/die_face.dart';
import 'package:gn_design_system/src/game/die_sheet.dart';

/// The surface of a die: six faces that are flat in the middle and bend round
/// to meet the next one, over the edges and over the corners. So nothing is
/// open between them.
///
/// The more a face lies flat toward the player, the further round it reaches.
/// Quite flat it covers all there is to see, as the picture of the face does.
abstract final class DieSolid {
  /// Steps over the bend of a face.
  static const _bend = 8;

  /// Toward the light, on the screen: from above, a bit from the left.
  static const _light = (-.32, -.62, .716);

  /// How dark the round parts get that look away from the light.
  static const _shade = .3;

  /// How bright they are where they shine.
  static const _gleam = .45;

  /// How little of a face looks at the player when its picture fades.
  static const _past = .22;

  static const _round = DieFacePainter.round;
  static const _flat = .5 - _round;

  /// The rows and columns of points over a face, from its middle.
  static final _steps = [
    for (var at = -_bend; at < 0; at++) -_flat + at / _bend * _round,
    -_flat,
    _flat,
    for (var at = 1; at <= _bend; at++) _flat + at / _bend * _round,
  ];

  /// Draws a die of [s] round the middle that [view] gives it. [sides] are its
  /// faces and how each is turned. [body] shows where a face is thinner than a
  /// pixel.
  static void paint(
    Canvas canvas,
    Matrix4 view,
    double s, {
    required List<(int, Matrix4)> sides,
    required DieSheet sheet,
    required Color body,
  }) {
    final outline = dieBody(view, s);
    canvas
      // The triangles have hard edges. The outline's are smooth.
      ..drawPath(outline, Paint()..color = body)
      ..save()
      ..clipPath(outline);
    final paint = Paint()..shader = sheet.shader;
    // The one that lies flattest reaches over the others.
    final ordered = [...sides]
      ..sort((a, b) => a.$2.storage[10].compareTo(b.$2.storage[10]));
    final calm = 1 - flatnessOf(ordered.last.$2);
    for (final (value, turn) in ordered) {
      // Not even its edge can be seen.
      if (turn.storage[10] < -math.sqrt1_2) continue;
      final (skin, gleam) = _face(value, turn, s, sheet, calm);
      canvas
        ..drawVertices(skin, BlendMode.modulate, paint)
        ..drawVertices(gleam, BlendMode.dst, Paint());
      skin.dispose();
      gleam.dispose();
    }
    canvas.restore();
  }

  /// The picture on it, and the light over that. [calm] is how much of the
  /// light there is: none on a die that lies flat.
  static (ui.Vertices, ui.Vertices) _face(
    int value,
    Matrix4 turn,
    double s,
    DieSheet sheet,
    double calm,
  ) {
    final e = turn.storage;
    final wide = _steps.length;
    final count = wide * wide;
    final places = Float32List(count * 2);
    final pictures = Float32List(count * 2);
    final shades = Int32List(count);
    final gleams = Int32List(count);
    final reach = flatnessOf(turn);
    final (lightX, lightY, lightZ) = _light;
    var at = 0;
    for (final y in _steps) {
      for (final x in _steps) {
        final (inX, inY) = (x.clamp(-_flat, _flat), y.clamp(-_flat, _flat));
        final (nx, ny, nz) = _lookOf(x - inX, y - inY, reach);
        final (px, py) = (inX + nx * _round, inY + ny * _round);
        final pz = _flat + nz * _round;
        places[at * 2] = (e[0] * px + e[4] * py + e[8] * pz) * s + e[12];
        places[at * 2 + 1] = (e[1] * px + e[5] * py + e[9] * pz) * s + e[13];
        final picture = sheet.placeOf(value, Offset(x + .5, y + .5));
        pictures[at * 2] = picture.dx;
        pictures[at * 2 + 1] = picture.dy;
        final lookX = e[0] * nx + e[4] * ny + e[8] * nz;
        final lookY = e[1] * nx + e[5] * ny + e[9] * nz;
        final lookZ = e[2] * nx + e[6] * ny + e[10] * nz;
        final lit = math.max(
          0,
          lookX * lightX + lookY * lightY + lookZ * lightZ,
        );
        final bent = calm * ((1 - nz) / (1 - math.sqrt1_2)).clamp(0, 1);
        final grey = (255 * (1 - _shade * bent * (1 - lit))).round();
        // What looks past the player is squeezed to less than a pixel, and a
        // fine line on it would come out as dots.
        final clear = (255 * (lookZ / _past).clamp(0, 1)).round();
        shades[at] = clear << 24 | grey << 16 | grey << 8 | grey;
        gleams[at] =
            (255 * _gleam * bent * math.pow(lit, 9)).round() << 24 | 0xFFFFFF;
        at++;
      }
    }
    final corners = <int>[];
    // Only what looks toward the player.
    void add(int a, int b, int c) {
      final (x, y) = (places[a * 2], places[a * 2 + 1]);
      final area =
          (places[b * 2] - x) * (places[c * 2 + 1] - y) -
          (places[b * 2 + 1] - y) * (places[c * 2] - x);
      if (area > 0) corners.addAll([a, b, c]);
    }

    for (var row = 0; row < wide - 1; row++) {
      for (var column = 0; column < wide - 1; column++) {
        final here = row * wide + column;
        add(here, here + 1, here + wide);
        add(here + 1, here + wide + 1, here + wide);
      }
    }
    final indices = Uint16List.fromList(corners);
    return (
      ui.Vertices.raw(
        VertexMode.triangles,
        places,
        textureCoordinates: pictures,
        colors: shades,
        indices: indices,
      ),
      ui.Vertices.raw(
        VertexMode.triangles,
        places,
        colors: gleams,
        indices: indices,
      ),
    );
  }

  /// Which way the surface looks [x] and [y] beyond the flat part of a face. A
  /// face meets the next one halfway round the bend. With all its [reach] it
  /// goes on to the far side of it.
  static (double, double, double) _lookOf(double x, double y, double reach) {
    final half = math.sqrt(x * x + y * y + _round * _round);
    final out = math.sqrt(x * x + y * y);
    // The corner of the picture is outside the round corner of the face.
    final whole = math.max(out, _round);
    final nx = x * ((1 - reach) / half + reach / whole);
    final ny = y * ((1 - reach) / half + reach / whole);
    return (nx, ny, math.sqrt(math.max(0, 1 - nx * nx - ny * ny)));
  }
}
