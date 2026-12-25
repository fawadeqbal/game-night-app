import 'dart:typed_data';

/// Asking the phone for a picture. The phone shows its own picker, so the app
/// never sees the other ones and needs no permission.
abstract interface class PhotoPicker {
  /// The middle of the chosen picture as a small square JPEG, or null when
  /// none was chosen. Throws a [FormatException] for a file that isn't one.
  Future<Uint8List?> pick();

  /// The whole picture as a JPEG that is still easy to read, such as a
  /// screenshot for support. Without what the camera wrote into it, such as
  /// where it was taken.
  Future<Uint8List?> pickWhole();
}
