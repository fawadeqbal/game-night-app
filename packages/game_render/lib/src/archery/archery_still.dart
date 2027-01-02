import 'dart:ui';

import 'package:gn_game_render/src/archery/archery_pictures.dart';
import 'package:gn_game_render/src/archery/archery_scene.dart';

/// Keeps the range, the target and the arrows in it for as long as the eye
/// stays where it is. Only what moves in front of them is then worked out for
/// every picture.
final class ArcheryStill {
  Picture? _kept;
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
    double middle,
  ) {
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
    canvas.drawPicture(_kept!);
  }

  /// The next pictures are new to the screen.
  void startOver() {
    letGo();
    _shown = 0;
  }

  void letGo() {
    _kept?.dispose();
    _kept = null;
    _of = null;
  }
}
