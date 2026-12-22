import 'dart:typed_data';

/// Asking the phone for a picture. The phone shows its own picker, so the app
/// never sees the other ones and needs no permission.
abstract interface class PhotoPicker {
  /// The middle of the chosen picture as a small square JPEG, or null when
  /// none was chosen. Throws a [FormatException] for a file that isn't one.
  Future<Uint8List?> pick();
}
