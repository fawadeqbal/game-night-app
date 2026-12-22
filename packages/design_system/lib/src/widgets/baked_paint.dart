import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Draws a heavy picture once and shows that as an image from then on, so a
/// phone doesn't work through it again for every frame of what moves over it.
/// Until the image is there the painter draws straight to the screen.
class BakedPaint extends StatefulWidget {
  const BakedPaint(this.painter, {super.key});

  final CustomPainter painter;

  @override
  State<BakedPaint> createState() => _BakedPaintState();
}

class _BakedPaintState extends State<BakedPaint> {
  ui.Image? _image;

  /// What [_image] is, or will be, a picture of.
  Size _size = Size.zero;
  double _sharp = 1;
  int _turn = 0;

  @override
  void didUpdateWidget(BakedPaint old) {
    super.didUpdateWidget(old);
    if (widget.painter.shouldRepaint(old.painter)) _bake();
  }

  void _bake() {
    _image?.dispose();
    _image = null;
    if (_size.isEmpty) return;
    unawaited(_draw(++_turn));
  }

  Future<void> _draw(int turn) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(_sharp);
    widget.painter.paint(canvas, _size);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (_size.width * _sharp).ceil(),
      (_size.height * _sharp).ceil(),
    );
    picture.dispose();
    if (!mounted || turn != _turn) return image.dispose();
    setState(() => _image = image);
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sharp = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        if (size != _size || sharp != _sharp) {
          _size = size;
          _sharp = sharp;
          _bake();
        }
        final image = _image;
        return RepaintBoundary(
          child: SizedBox.expand(
            child: image == null
                ? CustomPaint(painter: widget.painter)
                : RawImage(image: image, fit: BoxFit.fill),
          ),
        );
      },
    );
  }
}
