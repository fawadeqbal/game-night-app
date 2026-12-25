import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/game/die_face.dart';
import 'package:gn_design_system/src/looks/dice_skin.dart';

/// The six faces of a die as one picture.
///
/// A face is a dozen soft shadows. A die in the air shows three of them, turned
/// another way in every frame, which is too much work for most phones. So each
/// is painted once, and the picture is what turns.
final class DieSheet {
  DieSheet._(this._image, this._side);

  /// Kept: both players' dice, plain and shining, square and round, in two
  /// sizes.
  static const _most = 16;
  static final _kept = <(DiceSkin, bool, bool, double, int, bool?), DieSheet>{};

  /// Clear space round a face, so that its edge stays smooth when it is turned.
  static const _margin = 2.0;

  final ui.Image _image;

  /// Of one face, in pixels.
  final int _side;

  /// For a die of [size] on a screen with [sharpness] pixels to the point.
  static DieSheet of(
    DiceSkin skin, {
    required bool lucky,
    required bool isSquare,
    required double size,
    required double sharpness,
  }) {
    final side = (size * sharpness).ceil();
    final key = (skin, lucky, isSquare, size, side, skin.art?.isLoaded);
    // Taken out and put back: the one that wasn't used for longest is first.
    final sheet =
        _kept.remove(key) ??
        _paint(skin, size, side, lucky: lucky, isSquare: isSquare);
    _kept[key] = sheet;
    if (_kept.length > _most) {
      _kept.remove(_kept.keys.first)!._image.dispose();
    }
    return sheet;
  }

  static DieSheet _paint(
    DiceSkin skin,
    double size,
    int side, {
    required bool lucky,
    required bool isSquare,
  }) {
    final cell = side + 2 * _margin;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..translate(_margin, _margin);
    for (var value = 1; value <= 6; value++) {
      canvas
        ..save()
        ..scale(side / size);
      DieFacePainter(
        value: value,
        lucky: lucky,
        isSquare: isSquare,
        skin: skin,
      ).paint(canvas, Size.square(size));
      canvas
        ..restore()
        ..translate(cell, 0);
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync((cell * 6).ceil(), cell.ceil());
    picture.dispose();
    return DieSheet._(image, side);
  }

  /// Draws the face with [value] pips from the origin, [size] wide. With a
  /// [share] under 1 what is there shows through.
  void draw(Canvas canvas, int value, double size, {double share = 1}) {
    final cell = _side + 2 * _margin;
    final edge = _margin * size / _side;
    canvas.drawImageRect(
      _image,
      Rect.fromLTWH((value - 1) * cell, 0, cell, cell),
      Rect.fromLTRB(-edge, -edge, size + edge, size + edge),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.from(alpha: share, red: 0, green: 0, blue: 0),
    );
  }
}
