import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:gn_game_render/src/archery/archery_pictures.dart';
import 'package:gn_game_render/src/archery/archery_scene.dart';

/// Keeps the range, the target and the arrows in it for as long as the eye
/// stays where it is, soon as one flat image. Only what moves in front of them
/// is then drawn for every picture.
final class ArcheryStill {
  Picture? _kept;
  Image? _image;
  int _times = 0;
  ArcheryScene? _of;
  ArcheryPictures? _from;
  Size _size = Size.zero;
  double _middle = 0;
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

  void paint(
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
    if (!isSame) {
      letGo();
      final recorder = PictureRecorder();
      ArcheryPaint.paintBehind(
        Canvas(recorder),
        ArcheryPaint.cameraOf(size, scene, middle),
        scene,
        pictures,
      );
      _kept = recorder.endRecording();
      _of = scene;
      _from = pictures;
      _size = size;
      _middle = middle;
    }
    final kept = _kept;
    if (_canBeFlat && kept != null && ++_times >= _enough) {
      _kept = null;
      _image = _flat(kept, size, sharp);
      kept.dispose();
    }
    if (_image case final image?) {
      canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Offset.zero & size,
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else {
      canvas.drawPicture(_kept!);
    }
  }

  /// In Safari the app draws on the page's own thread, and there an image takes
  /// over a second to make. The picture is quicker to draw again.
  static const _canBeFlat = !kIsWeb || kIsWasm;

  /// An eye that only rests for a moment isn't worth an image.
  static const _enough = 4;

  /// [sharp] is how many dots of the screen there are to a pixel.
  static Image _flat(Picture kept, Size size, double sharp) {
    final wide = (size.width * sharp).ceil();
    final high = (size.height * sharp).ceil();
    final recorder = PictureRecorder();
    Canvas(recorder)
      ..scale(wide / size.width, high / size.height)
      ..drawPicture(kept);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(wide, high);
    picture.dispose();
    return image;
  }

  /// The next pictures are new to the screen.
  void startOver() {
    letGo();
    _shown = 0;
  }

  void letGo() {
    _kept?.dispose();
    _kept = null;
    _image?.dispose();
    _image = null;
    _times = 0;
    _of = null;
  }
}
