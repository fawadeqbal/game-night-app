import 'dart:isolate';
import 'dart:typed_data';

import 'package:game_night/app/photo_picker.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

/// The phone's own photo picker.
final class PhonePhotoPicker implements PhotoPicker {
  PhonePhotoPicker();

  /// More than enough to make a small square from, and quick to read.
  static const double _largest = 1280;

  final _picker = ImagePicker();

  @override
  Future<Uint8List?> pick() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _largest,
      maxHeight: _largest,
      requestFullMetadata: false,
    );
    if (picked == null) return null;
    final bytes = await picked.readAsBytes();
    return Isolate.run(() => squarePhoto(bytes));
  }
}

/// The middle of a [picture], the right way up, as small as an avatar needs.
Uint8List squarePhoto(Uint8List picture) {
  const size = 320;
  const quality = 88;
  final img.Image? image;
  try {
    image = img.decodeImage(picture);
  } on Object {
    throw const FormatException('Not a picture');
  }
  if (image == null) throw const FormatException('Not a picture');
  final square = img.copyResizeCropSquare(
    img.bakeOrientation(image),
    size: size,
    interpolation: img.Interpolation.average,
  );
  // JPEG has no see-through, which would turn black.
  final photo = img.Image(width: size, height: size)
    ..clear(img.ColorRgb8(255, 255, 255));
  return img.encodeJpg(img.compositeImage(photo, square), quality: quality);
}
