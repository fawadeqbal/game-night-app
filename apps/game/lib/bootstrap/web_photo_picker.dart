import 'dart:async';
import 'dart:js_interop';
import 'dart:math';
import 'dart:typed_data';

import 'package:game_night/app/photo_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:web/web.dart' as web;

/// The browser's own photo picker. The browser also makes the picture small,
/// which is faster than doing it here and keeps the app's download smaller.
final class WebPhotoPicker implements PhotoPicker {
  WebPhotoPicker();

  final _picker = ImagePicker();

  @override
  Future<Uint8List?> pick() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    );
    return picked == null ? null : _square(await picked.readAsBytes());
  }

  /// The same as `squarePhoto` on a phone. The browser turns it the right way
  /// up when it opens it.
  static Future<Uint8List> _square(Uint8List picture) async {
    const size = 320;
    const quality = 0.88;
    final web.ImageBitmap image;
    try {
      image = await web.window
          .createImageBitmap(web.Blob([picture.toJS].toJS))
          .toDart;
    } on Object {
      throw const FormatException('Not a picture');
    }
    final canvas = web.HTMLCanvasElement()
      ..width = size
      ..height = size;
    final side = min(image.width, image.height);
    (canvas.getContext('2d')! as web.CanvasRenderingContext2D)
      // JPEG has no see-through, which would turn black.
      ..fillStyle = 'white'.toJS
      ..fillRect(0, 0, size, size)
      ..imageSmoothingQuality = 'high'
      ..drawImage(
        image,
        (image.width - side) / 2,
        (image.height - side) / 2,
        side,
        side,
        0,
        0,
        size,
        size,
      );
    image.close();
    final made = Completer<web.Blob?>();
    void onMade(web.Blob? photo) => made.complete(photo);
    canvas.toBlob(onMade.toJS, 'image/jpeg', quality.toJS);
    final photo = await made.future;
    if (photo == null) throw const FormatException('Not a picture');
    return (await photo.arrayBuffer().toDart).toDart.asUint8List();
  }
}
