import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// Reads the picture [asset] once.
Future<ui.Image> decodePicture(String asset) async {
  final buffer = await rootBundle.loadBuffer(asset);
  final codec = await ui.instantiateImageCodecFromBuffer(buffer);
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  return image;
}
