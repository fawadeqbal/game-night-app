import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// How wide a control at the board's side is, and what of it a finger can
/// touch.
const double carromControl = 30;
const double carromTouch = 48;

LinearGradient carromSheen(List<Color> colors) =>
    LinearGradient(colors: colors, stops: const [0, .5, 1]);

/// The white knob of the power bar and of the rail.
class CarromKnob extends StatelessWidget {
  const CarromKnob({
    super.key,
    required this.size,
    required this.ring,
    this.child,
  });

  final double size;

  /// How thick the accent round it is. 0 for none.
  final double ring;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const RadialGradient(
        center: Alignment(-.24, -.36),
        radius: .85,
        colors: CarromColors.striker,
        stops: [0, .6, 1],
      ),
      border: ring == 0
          ? null
          : Border.all(color: GameColors.of(context).accent, width: ring),
      boxShadow: [cssShadow(0, 3, 6, CarromColors.knobDrop)],
    ),
    child: child,
  );
}

/// The groove a control lies in.
RRect paintCarromGroove(Canvas canvas, Size size, List<Color> colors) {
  final box = Offset.zero & size;
  final shape = RRect.fromRectAndRadius(box, const Radius.circular(15));
  canvas
    ..drawRRect(
      shape.shift(const Offset(0, 4)),
      Paint()
        ..color = CarromColors.grooveDrop
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, cssBlurSigma(10)),
    )
    ..drawRRect(shape.inflate(2), Paint()..color = CarromColors.grooveLine)
    ..drawRRect(shape, Paint()..shader = carromSheen(colors).createShader(box));
  return shape;
}
