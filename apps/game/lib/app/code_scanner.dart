import 'package:gn_core/gn_core.dart';

/// Reads a QR code with the phone's camera.
// ignore: one_member_abstracts, a phone has one and a test has another
abstract interface class CodeScanner {
  /// What the code says, or null when the player went back. [cancel] is the
  /// word on the button for that. A failure is why there is no camera.
  Future<Result<String?>> scan({required String cancel});
}
