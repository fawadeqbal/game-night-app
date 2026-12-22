import 'dart:typed_data';

import 'package:flutter/widgets.dart';

/// Handing text to the phone: its clipboard, its share sheet and WhatsApp.
abstract interface class Sharing {
  Future<void> copy(String text);

  /// Opens the phone's share sheet, with a [picture] (PNG) if there is one.
  /// [from] is where it points at on a tablet.
  Future<void> share(
    String text, {
    String? title,
    Uint8List? picture,
    Rect? from,
  });

  /// Opens WhatsApp with [text], to pick who gets it. False when it can't.
  Future<bool> whatsApp(String text);

  /// Opens a web page in the browser. False when it can't.
  Future<bool> page(Uri address);
}

/// Where the button with [context] is, for [Sharing.share].
Rect? placeOf(BuildContext context) => switch (context.findRenderObject()) {
  final RenderBox box when box.hasSize =>
    box.localToGlobal(Offset.zero) & box.size,
  _ => null,
};
