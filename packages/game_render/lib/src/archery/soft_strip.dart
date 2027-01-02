import 'dart:typed_data';
import 'dart:ui';

/// A line across a [SoftStrip], with the colours of its points.
typedef StripLine = ({List<Offset> at, List<Color> colors});

/// Draws a shape between lines that run beside each other, such as a flag or a
/// feather, with smooth edges along its first and its last line.
///
/// A path would do the same, but a browser works out every path that bulges
/// again for every picture, and a range full of arrows has dozens.
abstract final class SoftStrip {
  /// How far an edge fades out, in pixels.
  static const _fade = .8;

  static void paint(Canvas canvas, List<StripLine> lines) {
    final count = lines.first.at.length;
    final rows = lines.length + 2;
    final places = Float32List(rows * count * 2);
    final colors = Int32List(rows * count);
    void put(int row, int i, Offset at, int color) {
      final n = row * count + i;
      places[n * 2] = at.dx;
      places[n * 2 + 1] = at.dy;
      colors[n] = color;
    }

    for (var i = 0; i < count; i++) {
      for (final (row, line) in lines.indexed) {
        put(row + 1, i, line.at[i], line.colors[i].toARGB32());
      }
      final first = lines.first.at[i];
      final last = lines.last.at[i];
      final across = first - last;
      final long = across.distance;
      final out = long < .01 ? Offset.zero : across * (_fade / long);
      int clear(StripLine line) => line.colors[i].toARGB32() & 0xFFFFFF;
      put(0, i, first + out, clear(lines.first));
      put(rows - 1, i, last - out, clear(lines.last));
    }
    final corners = Uint16List((rows - 1) * (count - 1) * 6);
    var at = 0;
    for (var row = 0; row < rows - 1; row++) {
      for (var i = 0; i < count - 1; i++) {
        final a = row * count + i;
        final b = a + count;
        corners.setAll(at, [a, a + 1, b, b, a + 1, b + 1]);
        at += 6;
      }
    }
    final vertices = Vertices.raw(
      VertexMode.triangles,
      places,
      colors: colors,
      indices: corners,
    );
    canvas.drawVertices(vertices, BlendMode.dst, Paint());
    vertices.dispose();
  }
}
