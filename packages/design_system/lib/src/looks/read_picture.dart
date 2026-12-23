import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// Reads the picture [asset].
///
/// In a browser it comes over the internet, so it can fail. Then it tries again
/// a few times, each time after a longer wait, before it gives up.
Future<ui.Image> readPicture(String asset) async {
  const waits = [Duration(seconds: 1), Duration(seconds: 4)];
  for (var attempt = 0; ; attempt++) {
    try {
      final buffer = await rootBundle.loadBuffer(asset);
      final codec = await ui.instantiateImageCodecFromBuffer(buffer);
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      return image;
    } on Object {
      if (attempt == waits.length) rethrow;
    }
    await Future<void>.delayed(waits[attempt]);
  }
}
