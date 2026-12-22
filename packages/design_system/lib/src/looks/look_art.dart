import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// One picture of a premium look, such as the dice of Royal Onyx. Made by
/// `tools/art/premium_looks`.
///
/// It is read when something first wants to draw it, and kept. A painter that
/// repaints with it shows it as soon as it is there.
final class LookArt extends ChangeNotifier {
  LookArt._(this._name);

  /// The [part] of [look], such as `dice` of `onyx`.
  factory LookArt.of(String look, String part) =>
      _all.putIfAbsent('${look}_$part', () => LookArt._('${look}_$part'));

  static final _all = <String, LookArt>{};

  final String _name;
  ui.Image? _image;
  Future<void>? _loading;

  bool get isLoaded => _image != null;

  /// Null until it is read, which asking for it starts.
  ui.Image? get image {
    if (_image == null) unawaited(load());
    return _image;
  }

  Future<void> load() => _loading ??= _read();

  Future<void> _read() async {
    final buffer = await rootBundle.loadBuffer(
      'packages/gn_design_system/assets/looks/$_name.webp',
    );
    final codec = await ui.instantiateImageCodecFromBuffer(buffer);
    _image = (await codec.getNextFrame()).image;
    codec.dispose();
    notifyListeners();
  }
}

/// All of [image], as the source of a `drawImageRect`.
Rect wholeOf(ui.Image image) =>
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
