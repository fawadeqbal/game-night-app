import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/looks/look_art.dart';
import 'package:gn_design_system/src/looks/table_look.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';

/// Paints a whole dice table of a [look], rim and all, at any size.
class TableLookPainter extends CustomPainter {
  TableLookPainter(
    this.look, {
    required this.radius,
    this.isDark = false,
    this.scale = 1,
    this.isPreview = false,
  }) : _loaded = look.tableArt.where((art) => art.isLoaded).length;

  final TableLook look;
  final double radius;
  final bool isDark;

  /// Smaller than 1 for a picture of the table.
  final double scale;

  /// Leaves out what goes with the dice of a game.
  final bool isPreview;

  /// How many pictures there were when this was made, so that one more is a
  /// reason to paint again.
  final int _loaded;

  /// The rows above and below the dice in a game.
  static const _above = 62.0;
  static const _below = 142.0;

  /// The room the dice take above their middle, and below it with their shadow.
  static const _diceUp = 72.0;
  static const _diceDown = 92.0;
  static const _middle = 340.0;
  static const _dim = Color(0x33000000);
  static const _shade = Color(0x8C000000);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(scale);
    final table = Offset.zero & size / scale;
    canvas.clipRRect(
      RRect.fromRectAndRadius(table, Radius.circular(radius / scale)),
    );
    _cloth(canvas, table);
    if (!isPreview) _decorate(canvas, table);
    paintInsetShadow(
      canvas,
      RRect.fromRectAndRadius(
        table.deflate(TableLook.rimWidth),
        const Radius.circular(6),
      ),
      Offset.zero,
      60,
      _shade,
    );
    _rim(canvas, table);
    if (isDark) canvas.drawRect(table, Paint()..color = _dim);
    canvas.restore();
  }

  static Paint get _smooth => Paint()..filterQuality = FilterQuality.medium;

  void _cloth(Canvas canvas, Rect table) {
    canvas.drawRect(table, Paint()..color = look.rim);
    final art = look.hasCloth ? look.clothArt.image : null;
    final tile = look.clothTile;
    if (art != null && tile == null) {
      paintImage(canvas: canvas, rect: table, image: art, fit: BoxFit.cover);
    }
    final glow = Paint()
      ..shader = RadialGradient(
        colors: look.cloth,
        stops: const [0, .5, 1],
        radius: .5 * table.longestSide / table.shortestSide * 1.24,
      ).createShader(table);
    canvas.drawRect(table, glow);
    if (art != null && tile != null) {
      final share = tile / art.width;
      canvas.drawRect(
        table,
        Paint()
          ..shader = ImageShader(
            art,
            TileMode.repeated,
            TileMode.repeated,
            (Matrix4.translationValues(
              table.center.dx - tile / 2,
              table.center.dy - tile / 2,
              0,
            )..scaleByDouble(share, share, 1, 1)).storage,
            filterQuality: FilterQuality.medium,
          ),
      );
    }
  }

  void _decorate(Canvas canvas, Rect table) {
    final center = Offset(
      table.center.dx,
      (_above + table.height - _below) / 2,
    );
    if (look.hasMiddle) {
      if (look.middleArt.image case final art?) {
        final side = math.min(
          _middle * 1.6,
          math.min(table.width - 2 * TableLook.rimWidth, table.height * .7),
        );
        canvas.drawImageRect(
          art,
          wholeOf(art),
          Rect.fromCenter(center: center, width: side, height: side),
          _smooth,
        );
      }
    }
    if (look.motif case (:final size, :final isAbove)) {
      final room = center.dy - _above - (isAbove ? _diceUp : _diceDown);
      final share = [
        1.2,
        room / size.height,
        (table.width - 60) / size.width,
      ].reduce(math.min);
      // Too small to make out.
      if (share < .6) return;
      final box = size * share;
      final art = look.motifArt.image;
      if (art == null) return;
      canvas.drawImageRect(
        art,
        wholeOf(art),
        Offset(
              center.dx - box.width / 2,
              isAbove
                  ? center.dy - _diceUp - box.height
                  : center.dy + _diceDown,
            ) &
            box,
        _smooth,
      );
    }
  }

  /// Each side is the top one, turned over.
  void _rim(Canvas canvas, Rect table) {
    final corner = look.cornerArt.image;
    final edge = look.edgeArt.image;
    if (corner == null || edge == null) return;
    final Size(:width, :height) = table.size;
    for (final (length, matrix) in [
      (width, Matrix4.identity()),
      (width, Matrix4(1, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 0, height, 0, 1)),
      (height, Matrix4(0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)),
      (height, Matrix4(0, 1, 0, 0, -1, 0, 0, 0, 0, 0, 1, 0, width, 0, 0, 1)),
    ]) {
      canvas
        ..save()
        ..transform(matrix.storage);
      _edge(canvas, edge, length - 2 * TableLook.corner);
      canvas.restore();
    }
    for (final (x, y) in const [
      (1.0, 1.0),
      (-1.0, 1.0),
      (1.0, -1.0),
      (-1.0, -1.0),
    ]) {
      canvas
        ..save()
        ..translate(x < 0 ? width : 0, y < 0 ? height : 0)
        ..scale(x, y)
        ..drawImageRect(
          corner,
          wholeOf(corner),
          const Rect.fromLTWH(0, 0, TableLook.corner, TableLook.corner),
          _smooth,
        )
        ..restore();
    }
  }

  void _edge(Canvas canvas, ui.Image edge, double length) {
    if (length <= 0) return;
    final half = look.isHalfOver ? .5 : 0;
    // A whole number of pieces, each a little longer or shorter.
    final count = switch (look.repeat) {
      final repeat? => math.max(
        1 - half,
        (length / repeat - half).round() + half,
      ),
      null => 1,
    };
    final step = length / count;
    for (var at = 0; at < count; at++) {
      final part = math.min(1, count - at).toDouble();
      canvas.drawImageRect(
        edge,
        Rect.fromLTWH(0, 0, edge.width * part, edge.height.toDouble()),
        Rect.fromLTWH(
          TableLook.corner + at * step,
          0,
          step * part,
          TableLook.corner,
        ),
        // Soft ends would let the cloth through between two pieces.
        _smooth..isAntiAlias = false,
      );
    }
  }

  @override
  bool shouldRepaint(TableLookPainter old) =>
      old.look != look ||
      old.isDark != isDark ||
      old.scale != scale ||
      old.radius != radius ||
      old.isPreview != isPreview ||
      old._loaded != _loaded;
}
