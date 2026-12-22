import 'dart:ui' show Rect;

/// Handing text to the phone: its clipboard, its share sheet and WhatsApp.
abstract interface class Sharing {
  Future<void> copy(String text);

  /// Opens the phone's share sheet. [from] is where it points at on a tablet.
  Future<void> share(String text, {String? title, Rect? from});

  /// Opens WhatsApp with [text], to pick who gets it. False when it can't.
  Future<bool> whatsApp(String text);
}
