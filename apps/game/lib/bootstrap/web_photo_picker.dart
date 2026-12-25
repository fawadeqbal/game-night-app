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
  Future<Uint8List?> pick() => _pick(_square);

  @override
  Future<Uint8List?> pickWhole() => _pick(_whole);

  Future<Uint8List?> _pick(
    Future<Uint8List> Function(web.ImageBitmap image) make,
  ) async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    );
    if (picked == null) return null;
    final picture = await picked.readAsBytes();
    final web.ImageBitmap image;
    try {
      // The browser turns it the right way up when it opens it.
      image = await web.window
          .createImageBitmap(web.Blob([picture.toJS].toJS))
          .toDart;
    } on Object {
      throw const FormatException('Not a picture');
    }
    try {
      return await make(image);
    } finally {
      image.close();
    }
  }

  /// The same as `squarePhoto` on a phone.
  static Future<Uint8List> _square(web.ImageBitmap image) {
    const size = 320;
    final side = min(image.width, image.height);
    return _draw(
      image,
      from: (
        (image.width - side) / 2,
        (image.height - side) / 2,
        side.toDouble(),
        side.toDouble(),
      ),
      to: (size, size),
      quality: .88,
    );
  }

  /// The same as `wholePhoto` on a phone.
  static Future<Uint8List> _whole(web.ImageBitmap image) {
    const largest = 1600;
    final longest = max(image.width, image.height);
    final scale = longest <= largest ? 1.0 : largest / longest;
    return _draw(
      image,
      from: (0, 0, image.width.toDouble(), image.height.toDouble()),
      to: (
        max(1, (image.width * scale).round()),
        max(1, (image.height * scale).round()),
      ),
      quality: .82,
    );
  }

  /// The part [from] (left, top, width and height) of [image] as a JPEG as
  /// large as [to].
  static Future<Uint8List> _draw(
    web.ImageBitmap image, {
    required (double, double, double, double) from,
    required (int, int) to,
    required double quality,
  }) async {
    final (left, top, across, down) = from;
    final (width, height) = to;
    final canvas = web.HTMLCanvasElement()
      ..width = width
      ..height = height;
    (canvas.getContext('2d')! as web.CanvasRenderingContext2D)
      // JPEG has no see-through, which would turn black.
      ..fillStyle = 'white'.toJS
      ..fillRect(0, 0, width, height)
      ..imageSmoothingQuality = 'high'
      ..drawImage(image, left, top, across, down, 0, 0, width, height);
    final made = Completer<web.Blob?>();
    void onMade(web.Blob? photo) => made.complete(photo);
    canvas.toBlob(onMade.toJS, 'image/jpeg', quality.toJS);
    final photo = await made.future;
    if (photo == null) throw const FormatException('Not a picture');
    return (await photo.arrayBuffer().toDart).toDart.asUint8List();
  }
}
