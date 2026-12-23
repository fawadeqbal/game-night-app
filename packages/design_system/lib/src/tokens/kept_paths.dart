import 'package:flutter/widgets.dart';

/// Shapes that are the same on every button of a size. Cutting one out of
/// another is slow, so the last ones are kept.
final class KeptPaths {
  KeptPaths._();

  static const _most = 96;

  /// In the order they were last used.
  static final _paths = <Object, Path>{};

  /// The shape called [id], from [make] the first time.
  static Path of(Object id, Path Function() make) {
    final path = _paths.remove(id) ?? make();
    if (_paths.length >= _most) _paths.remove(_paths.keys.first);
    return _paths[id] = path;
  }
}
