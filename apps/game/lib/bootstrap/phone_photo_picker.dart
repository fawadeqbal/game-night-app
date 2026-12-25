import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:game_night/app/photo_picker.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

/// A screenshot of a phone is still easy to read at this height.
const double _largestWhole = 1600;

/// The phone's own photo picker.
final class PhonePhotoPicker implements PhotoPicker {
  PhonePhotoPicker();

  /// More than enough to make a small square from, and quick to read.
  static const double _forSquare = 1280;

  final _picker = ImagePicker();

  @override
  Future<Uint8List?> pick() => _pick(squarePhoto, _forSquare);

  @override
  Future<Uint8List?> pickWhole() => _pick(wholePhoto, _largestWhole);

  Future<Uint8List?> _pick(
    Uint8List Function(Uint8List picture) make,
    double largest,
  ) async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: largest,
      maxHeight: largest,
      requestFullMetadata: false,
    );
    if (picked == null) return null;
    final bytes = await picked.readAsBytes();
    return compute(make, bytes);
  }
}

/// The middle of a [picture], the right way up, as small as an avatar needs.
Uint8List squarePhoto(Uint8List picture) {
  const size = 320;
  const quality = 88;
  final square = img.copyResizeCropSquare(
    _read(picture),
    size: size,
    interpolation: img.Interpolation.average,
  );
  // JPEG has no see-through, which would turn black.
  final photo = img.Image(width: size, height: size)
    ..clear(img.ColorRgb8(255, 255, 255));
  return img.encodeJpg(img.compositeImage(photo, square), quality: quality);
}

/// All of a [picture], the right way up, for someone to look at closely.
Uint8List wholePhoto(Uint8List picture) {
  const quality = 82;
  final read = _read(picture);
  final longest = max(read.width, read.height);
  const largest = _largestWhole;
  final image = longest <= largest
      ? read
      : img.copyResize(
          read,
          width: (read.width * largest / longest).round(),
          height: (read.height * largest / longest).round(),
          interpolation: img.Interpolation.average,
        );
  final photo = img.Image(width: image.width, height: image.height)
    ..clear(img.ColorRgb8(255, 255, 255));
  return img.encodeJpg(img.compositeImage(photo, image), quality: quality);
}

img.Image _read(Uint8List picture) {
  final img.Image? image;
  try {
    image = img.decodeImage(picture);
  } on Object {
    throw const FormatException('Not a picture');
  }
  if (image == null) throw const FormatException('Not a picture');
  return img.bakeOrientation(image);
}
