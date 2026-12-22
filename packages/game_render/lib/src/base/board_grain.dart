import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// The grain of a wooden board. Each is read once and kept.
final class BoardGrain {
  BoardGrain._(this._name);

  /// On the tiles of Snakes and Ladders.
  static final tiles = BoardGrain._('wood_grain');

  /// On the frame and the bed of the carrom board. Made by
  /// `tools/art/carrom_grain.js`.
  static final carrom = BoardGrain._('carrom_grain');

  final String _name;
  ui.Image? _image;
  Future<void>? _loading;

  /// Null until [load] is done.
  ui.Image? get image => _image;

  Future<void> load() => _loading ??= _read();

  Future<void> _read() async {
    final buffer = await rootBundle.loadBuffer(
      'packages/gn_game_render/assets/$_name.webp',
    );
    final codec = await ui.instantiateImageCodecFromBuffer(buffer);
    _image = (await codec.getNextFrame()).image;
    codec.dispose();
  }
}
