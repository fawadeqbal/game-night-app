import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// What a phone does over again for every frame that a page moves: [layers]
/// drawn aside and put back, and [blurs].
typedef DrawingWork = ({int layers, int blurs});

/// The work of everything on the screen now.
DrawingWork drawingWork(WidgetTester tester) {
  final canvas = TestRecordingCanvas();
  final context = _Counting(canvas);
  tester
      .renderObject(find.byType(MaterialApp).first)
      .paint(context, Offset.zero);
  var layers = context.layers;
  var blurs = 0;
  for (final RecordedInvocation(:invocation) in canvas.invocations) {
    if (invocation.memberName == #saveLayer) layers++;
    for (final paint in invocation.positionalArguments.whereType<Paint>()) {
      if (paint.maskFilter != null) blurs++;
    }
  }
  return (layers: layers, blurs: blurs);
}

class _Counting extends TestRecordingPaintingContext {
  _Counting(super.canvas);

  int layers = 0;

  @override
  OpacityLayer pushOpacity(
    Offset offset,
    int alpha,
    PaintingContextCallback painter, {
    OpacityLayer? oldLayer,
  }) {
    if (alpha < 255) layers++;
    painter(this, offset);
    return OpacityLayer();
  }

  @override
  ColorFilterLayer pushColorFilter(
    Offset offset,
    ColorFilter colorFilter,
    PaintingContextCallback painter, {
    ColorFilterLayer? oldLayer,
  }) {
    layers++;
    painter(this, offset);
    return ColorFilterLayer();
  }

  @override
  void pushLayer(
    Layer childLayer,
    PaintingContextCallback painter,
    Offset offset, {
    Rect? childPaintBounds,
  }) {
    if (childLayer is BackdropFilterLayer ||
        childLayer is ShaderMaskLayer ||
        childLayer is ImageFilterLayer) {
      layers++;
    }
    painter(this, offset);
  }
}
