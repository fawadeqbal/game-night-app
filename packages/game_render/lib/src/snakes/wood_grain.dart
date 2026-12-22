import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// The grain on wooden tiles. It is read once and kept.
abstract final class WoodGrain {
  static const _asset = 'packages/gn_game_render/assets/wood_grain.webp';

  static ui.Image? _image;
  static Future<void>? _loading;

  /// Null until [load] is done.
  static ui.Image? get image => _image;

  static Future<void> load() => _loading ??= _read();

  static Future<void> _read() async {
    final buffer = await rootBundle.loadBuffer(_asset);
    final codec = await ui.instantiateImageCodecFromBuffer(buffer);
    _image = (await codec.getNextFrame()).image;
    codec.dispose();
  }
}
