import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:gn_game_render/src/archery/archery_camera.dart';

/// A picture of the range from one place, with how far away everything in it
/// is. So it can be looked at from places near that one too: what is close
/// moves more than what is far.
final class RangePlate {
  RangePlate({
    required this.image,
    required this.along,
    required this.view,
    required this.nearness,
  }) : _paint = Paint()
         ..shader = ImageShader(
           image,
           TileMode.clamp,
           TileMode.clamp,
           _still,
           filterQuality: FilterQuality.medium,
         );

  final Image image;

  /// How far down the range it was taken, in metres.
  final double along;

  /// How much it shows from top to bottom, in radians.
  final double view;

  /// One over how far ahead everything is, [columns] + 1 to a row.
  final Float32List nearness;

  final Paint _paint;

  static const columns = 32;
  static const rows = 60;
  static const eye = 1.62;
  static final _still = Float64List.fromList([
    for (var i = 0; i < 16; i++) i % 5 == 0 ? 1 : 0,
  ]);

  static final _corners = () {
    final out = Uint16List(columns * rows * 6);
    var at = 0;
    for (var j = 0; j < rows; j++) {
      for (var i = 0; i < columns; i++) {
        final a = j * (columns + 1) + i;
        final b = a + columns + 1;
        out.setAll(at, [a, a + 1, b, b, a + 1, b + 1]);
        at += 6;
      }
    }
    return out;
  }();

  late final _inPicture = () {
    final out = Float32List((columns + 1) * (rows + 1) * 2);
    for (var j = 0; j <= rows; j++) {
      for (var i = 0; i <= columns; i++) {
        final at = (j * (columns + 1) + i) * 2;
        out[at] = i / columns * image.width;
        out[at + 1] = j / rows * image.height;
      }
    }
    return out;
  }();

  /// How much of it there is at each corner when it goes over another one. It
  /// fades toward its sides and its foot, or those would show as lines.
  static final _fades = [
    for (var j = 0; j <= rows; j++)
      for (var i = 0; i <= columns; i++)
        _fade(math.min(i, columns - i) / 5) * _fade((rows - j) / 13),
  ];

  static double _fade(double t) {
    final u = t.clamp(0.0, 1.0);
    return u * u * (3 - 2 * u);
  }

  /// Draws it as [camera] sees it, [strength] 0 to 1. With [isOver] there is
  /// another one under it.
  void paint(
    Canvas canvas,
    ArcheryCamera camera, {
    double strength = 1,
    bool isOver = false,
  }) {
    if (strength <= 0) return;
    final up = math.tan(view / 2);
    final right = up * image.width / image.height;
    final places = Float32List((columns + 1) * (rows + 1) * 2);
    for (var j = 0; j <= rows; j++) {
      final z = (1 - 2 * j / rows) * up;
      for (var i = 0; i <= columns; i++) {
        final n = j * (columns + 1) + i;
        final near = math.max(nearness[n], 1 / 4000);
        final x = (2 * i / columns - 1) * right;
        final there = camera.show((x / near, along + 1 / near, eye + z / near));
        places[n * 2] = there.dx;
        places[n * 2 + 1] = there.dy;
      }
    }
    final vertices = Vertices.raw(
      VertexMode.triangles,
      places,
      textureCoordinates: _inPicture,
      indices: _corners,
      colors: isOver
          ? Int32List.fromList([
              for (final fade in _fades)
                ((fade * strength * 255).round() << 24) | 0xFFFFFF,
            ])
          : null,
    );
    canvas.drawVertices(
      vertices,
      isOver ? BlendMode.srcIn : BlendMode.srcOver,
      _paint
        ..color = Color.from(
          alpha: isOver ? 1 : strength,
          red: 0,
          green: 0,
          blue: 0,
        ),
    );
    vertices.dispose();
  }

  void dispose() => image.dispose();
}
