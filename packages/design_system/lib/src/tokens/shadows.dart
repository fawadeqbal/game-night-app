import 'package:flutter/foundation.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/kept_paths.dart';
import 'package:material_ui/material_ui.dart';

/// A CSS `box-shadow` as a Flutter [BoxShadow] that draws the same blur.
///
/// CSS blurs with a Gaussian of sigma = blur / 2, while Flutter turns
/// `blurRadius` r into sigma = 0.57735 r + 0.5. Passing CSS numbers straight
/// through makes every shadow visibly too soft, so convert here.
BoxShadow cssShadow(
  double x,
  double y,
  double blur,
  Color color, {
  double spread = 0,
}) => BoxShadow(
  offset: Offset(x, y),
  blurRadius: blur <= 1 ? 0 : (blur / 2 - .5) / .57735,
  spreadRadius: spread,
  color: color,
);

/// The same for a `text-shadow` straight down.
Shadow cssTextShadow(double y, double blur, Color color) {
  final box = cssShadow(0, y, blur, color);
  return Shadow(offset: box.offset, blurRadius: box.blurRadius, color: color);
}

/// The Gaussian sigma of a CSS blur radius, for painters that blur by hand
/// (inset shadows, glows).
double cssBlurSigma(double blur) => blur / 2;

/// Paints a CSS inset shadow (`inset x y blur color`) inside [shape]:
/// everything outside the shifted shape, blurred, clipped to the shape.
///
/// The colour goes over the whole shape and the blurred shape is taken out of
/// it. That looks the same, and phones blur a rounded box at once where any
/// other outline takes them several rounds.
void paintInsetShadow(
  Canvas canvas,
  RRect shape,
  Offset offset,
  double blur,
  Color color,
) {
  canvas
    ..save()
    ..clipRRect(shape)
    ..saveLayer(shape.outerRect, Paint())
    ..drawRect(shape.outerRect, Paint()..color = color)
    ..drawRRect(
      shape.shift(offset),
      Paint()
        ..blendMode = BlendMode.dstOut
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, cssBlurSigma(blur)),
    )
    ..restore()
    ..restore();
}

/// The shadows in use on the web (DESIGN_TOKENS.md §4).
abstract final class Shadows {
  /// `0 18px 36px rgba(0,0,0,.28)`.
  static final card = [cssShadow(0, 18, 36, const Color(0x47000000))];

  /// `0 20px 50px rgba(0,0,0,.4)`.
  static final sheet = [cssShadow(0, 20, 50, const Color(0x66000000))];

  /// `0 6px 14px rgba(0,0,0,.2)`.
  static final soft = [cssShadow(0, 6, 14, const Color(0x33000000))];

  /// `0 10px 24px rgba(0,0,0,.22)`.
  static final raised = [cssShadow(0, 10, 24, const Color(0x38000000))];

  /// Gold button at rest: `0 5px 0 gold-edge`.
  static final gold = [cssShadow(0, 5, 0, GameColors.goldEdge)];

  /// Gold button pressed: it moves down 3 px and the edge shrinks to 2 px.
  static final goldPressed = [cssShadow(0, 2, 0, GameColors.goldEdge)];
  static const double goldPressDepth = 3;

  /// The same under a button that is paid with gems.
  static final gem = [cssShadow(0, 5, 0, GameColors.gemEdge)];
  static final gemPressed = [cssShadow(0, 2, 0, GameColors.gemEdge)];

  /// `inset 0 0 0 2px accent`, the selected ring. Flutter has no inset
  /// shadow, so it is a 2 px border drawn inside the box.
  static Border selected(Color accent) => Border.all(
    color: accent,
    width: 2,
    strokeAlign: BorderSide.strokeAlignInside,
  );
}

/// Paints CSS box shadows for a rounded box: only outside the box, as CSS
/// does. Flutter's [BoxDecoration.boxShadow] also fills under the box, which
/// shows through a see-through fill.
class OutsideShadows extends CustomPainter {
  const OutsideShadows({required this.shadows, required this.radius});

  /// Bottom-most first.
  final List<BoxShadow> shadows;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas
      ..save()
      ..clipPath(
        KeptPaths.of(
          (OutsideShadows, box),
          // One path with a hole. Browsers fill the hole of a path that was
          // cut out of another when it is used as a clip.
          () => Path()
            ..fillType = PathFillType.evenOdd
            ..addRect((Offset.zero & size).inflate(200))
            ..addRRect(box),
        ),
      );
    for (final s in shadows) {
      canvas.drawRRect(
        box.shift(s.offset).inflate(s.spreadRadius),
        s.toPaint(),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(OutsideShadows old) =>
      old.radius != radius || !listEquals(old.shadows, shadows);
}
