import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/looks/look_art.dart';

/// Draws a small picture full of soft shadows once, and shows the same image
/// wherever it is needed again. Phones draw a page anew for every frame it
/// moves, and a die alone has a dozen blurs.
///
/// For pictures many places share. A big one of its own is a `BakedPaint`.
class KeptPaint extends StatelessWidget {
  const KeptPaint({
    required this.id,
    required this.painter,
    this.size = Size.zero,
    this.reach = 0,
    this.art,
    this.child,
    super.key,
  });

  /// Everything the picture depends on, such as a record of a kind and its
  /// colours. Two with the same id and size are the same picture.
  final Object id;
  final CustomPainter painter;
  final Size size;

  /// How far it draws outside of its box.
  final double reach;

  /// What the picture is drawn from. It is drawn again once that is read.
  final LookArt? art;

  /// On top of it. The picture is as big as this.
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: size,
    painter: _KeptPainter(
      id,
      painter,
      reach: reach,
      art: art,
      sharpness: MediaQuery.devicePixelRatioOf(context),
    ),
    child: child,
  );
}

class _KeptPainter extends CustomPainter {
  _KeptPainter(
    this.id,
    this.painter, {
    required this.reach,
    required this.sharpness,
    this.art,
  }) : super(repaint: art);

  final Object id;
  final CustomPainter painter;
  final double reach;
  final LookArt? art;

  /// Pixels to the point.
  final double sharpness;

  /// About two lockers full.
  static const _most = 96;
  static final _kept = <Object, ui.Image>{};

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final key = (id, size, reach, sharpness, art?.isLoaded);
    // Taken out and put back: the one that wasn't used for longest is first.
    final image = _kept.remove(key) ?? _draw(size);
    _kept[key] = image;
    if (_kept.length > _most) _kept.remove(_kept.keys.first)!.dispose();
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Offset(-reach, -reach) &
          Size(image.width.toDouble(), image.height.toDouble()) / sharpness,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  ui.Image _draw(Size size) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(sharpness)
      ..translate(reach, reach);
    painter.paint(canvas, size);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      ((size.width + 2 * reach) * sharpness).ceil(),
      ((size.height + 2 * reach) * sharpness).ceil(),
    );
    picture.dispose();
    return image;
  }

  @override
  bool shouldRepaint(_KeptPainter old) =>
      old.id != id || old.reach != reach || old.sharpness != sharpness;
}
