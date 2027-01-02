import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:gn_game_render/src/archery/archery_camera.dart';
import 'package:gn_game_render/src/archery/archery_film.dart';
import 'package:gn_game_render/src/archery/archery_pictures.dart';
import 'package:gn_game_render/src/archery/archery_scene.dart';

/// Keeps the range, the target and the arrows in it for as long as the eye
/// stays where it is, soon as flat images. Only what moves in front of them is
/// then drawn for every picture.
///
/// While the eye goes to the target from the line, nothing but the size of
/// things changes. So what is kept for one view is also drawn larger for the
/// next ones, with [_through] a narrow one for the second half of the way.
final class ArcheryStill {
  static const _through = ArcheryPaint.narrowAt;

  final _kept = <double, _Kept>{};
  ArcheryScene? _of;
  ArcheryPictures? _from;
  Size _size = Size.zero;
  double _middle = 0;
  int _rested = 0;
  int _shown = 0;

  /// Draws a few of the [pictures] as small as can be, and the next ones the
  /// next time. A phone takes a picture to its screen chip when it is first
  /// drawn, and would stand still for that in the middle of a shot.
  void warm(Canvas canvas, ArcheryPictures pictures) {
    final all = pictures.every;
    for (var n = 0; n < _atOnce && _shown < all.length; n++) {
      final one = all[_shown++];
      canvas.drawImageRect(
        one,
        Offset.zero & Size(one.width.toDouble(), one.height.toDouble()),
        Offset.zero & const Size.square(1),
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
  }

  static const _atOnce = 2;

  /// Draws what is behind everything in [scene], and false when nothing that
  /// is kept is of use for it. [sharp] is how many dots of the screen there
  /// are to a pixel.
  bool paint(
    Canvas canvas,
    Size size,
    ArcheryScene scene,
    ArcheryPictures pictures,
    double middle, {
    double sharp = 1,
  }) {
    final isSame =
        _of != null &&
        scene.hasStillOf(_of!) &&
        identical(pictures, _from) &&
        size == _size &&
        middle == _middle;
    if (!scene.isStill && (!isSame || !scene.isAtLine)) return false;
    if (!isSame) {
      letGo();
      _of = scene;
      _from = pictures;
      _size = size;
      _middle = middle;
    }
    ArcheryCamera eye(double view) =>
        ArcheryPaint.cameraOf(size, scene.behind(view), middle);
    final now = eye(scene.view);
    final double of;
    if (scene.isStill) {
      of = scene.view;
    } else if (now.view <= ArcheryPaint.narrowAt) {
      of = _through;
    } else if (now.view >= ArcheryPaint.wideAt && _widest != null) {
      of = _widest!;
    } else {
      return false;
    }
    _Kept at(double view) => _kept[view] ??= _Kept(() {
      final recorder = PictureRecorder();
      ArcheryPaint.paintBehind(
        Canvas(recorder),
        eye(view),
        scene.behind(view),
        pictures,
      );
      return recorder.endRecording();
    });
    final larger = now.scale / eye(of).scale;
    canvas
      ..save()
      ..translate(now.middle.dx, now.middle.dy)
      ..scale(larger)
      ..translate(-now.middle.dx, -now.middle.dy);
    at(of).paint(canvas, size, sharp);
    canvas.restore();
    // While the archer rests there is time to get the way in and its end ready.
    if (scene.isStill && scene.isAtLine) {
      _rested++;
      if (_rested == _enough * 2) at(_through).flatten(size, sharp);
      if (_rested == _enough * 3) {
        at(ArcheryStand.holdView).flatten(size, sharp);
      }
    }
    return true;
  }

  /// The widest view that is kept.
  double? get _widest {
    double? most;
    for (final view in _kept.keys) {
      if (view > ArcheryPaint.wideAt && (most == null || view > most)) {
        most = view;
      }
    }
    return most;
  }

  /// An eye that only rests for a moment isn't worth an image.
  static const _enough = 4;

  /// The next pictures are new to the screen.
  void startOver() {
    letGo();
    _shown = 0;
  }

  void letGo() {
    for (final one in _kept.values) {
      one.dispose();
    }
    _kept.clear();
    _rested = 0;
    _of = null;
  }
}

/// What is behind everything through one glass: how to draw it, and after a few
/// times a flat image of it.
final class _Kept {
  _Kept(Picture Function() make) : _picture = make();

  Picture? _picture;
  Image? _image;
  int _times = 0;

  /// In Safari the app draws on the page's own thread, and there an image takes
  /// over a second to make. The picture is quicker to draw again.
  static const _canBeFlat = !kIsWeb || kIsWasm;

  void paint(Canvas canvas, Size size, double sharp) {
    if (++_times >= ArcheryStill._enough) flatten(size, sharp);
    if (_image case final image?) {
      canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Offset.zero & size,
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else {
      canvas.drawPicture(_picture!);
    }
  }

  void flatten(Size size, double sharp) {
    final kept = _picture;
    if (!_canBeFlat || kept == null) return;
    final wide = (size.width * sharp).ceil();
    final high = (size.height * sharp).ceil();
    final recorder = PictureRecorder();
    Canvas(recorder)
      ..scale(wide / size.width, high / size.height)
      ..drawPicture(kept);
    final picture = recorder.endRecording();
    _image = picture.toImageSync(wide, high);
    picture.dispose();
    kept.dispose();
    _picture = null;
  }

  void dispose() {
    _picture?.dispose();
    _image?.dispose();
  }
}
