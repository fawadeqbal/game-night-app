import 'dart:ui' as ui;

import 'package:gn_design_system/src/looks/picture_codec.dart'
    if (dart.library.js_interop) 'package:gn_design_system/src/looks/picture_codec_web.dart';

/// Reads the picture [asset].
///
/// In a browser it comes over the internet, so it can fail. Then it tries again
/// a few times, each time after a longer wait, before it gives up.
Future<ui.Image> readPicture(String asset) async {
  const waits = [Duration(seconds: 1), Duration(seconds: 4)];
  for (var attempt = 0; ; attempt++) {
    try {
      return await decodePicture(asset);
    } on Object {
      if (attempt == waits.length) rethrow;
    }
    await Future<void>.delayed(waits[attempt]);
  }
}
