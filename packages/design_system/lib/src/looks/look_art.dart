import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:gn_design_system/src/looks/read_picture.dart';

/// A picture that is drawn from a file: a part of a premium look, such as the
/// dice of Royal Onyx, or the scene on a card. Made by `tools/art`.
///
/// It is read when something first wants to draw it, and kept. A painter that
/// repaints with it shows it as soon as it is there.
final class LookArt extends ChangeNotifier {
  LookArt._(this._file);

  /// The [part] of [look], such as `dice` of `onyx`.
  factory LookArt.of(String look, String part) =>
      LookArt._at('looks/${look}_$part');

  /// The round table and what is behind it on a card, such as `skyline`.
  factory LookArt.scene(String name) => LookArt._at('tables/$name');

  factory LookArt._at(String file) =>
      _all.putIfAbsent(file, () => LookArt._(file));

  static final _all = <String, LookArt>{};

  final String _file;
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
    try {
      _image = await readPicture(
        'packages/gn_design_system/assets/$_file.webp',
      );
    } on Object {
      // Whoever wants to draw it next starts it again.
      _loading = null;
      rethrow;
    }
    notifyListeners();
  }
}

/// All of [image], as the source of a `drawImageRect`.
ui.Rect wholeOf(ui.Image image) =>
    ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
