import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// How wide a control beside the board is, and what of it a finger can touch.
/// That reaches over the board's frame, never over the bed.
const double carromControl = 24;
const double carromTouch = 48;

/// What a control keeps free to the board, and to the edge of the screen.
const double carromControlGap = 6;
const double _toEdge = 4;

/// What the board leaves free at either side for its controls.
const double carromBeside = _toEdge + carromControl + carromControlGap;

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
          : Border.all(
              color:
                  TurnTint.of(context)?.color ?? GameColors.of(context).accent,
              width: ring,
            ),
      boxShadow: [cssShadow(0, 3, 6, CarromColors.knobDrop)],
    ),
    child: child,
  );
}

/// The case of a control: wood as the board's frame, with a brass line round
/// the slot in it. Returns the slot.
RRect paintCarromCase(Canvas canvas, Size size) {
  final box = Offset.zero & size;
  final shape = RRect.fromRectAndRadius(box, Radius.circular(size.width / 2));
  final slot = shape.deflate(3.5);
  canvas
    ..drawRRect(
      shape.shift(const Offset(0, 4)),
      Paint()
        ..color = CarromColors.caseDrop
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, cssBlurSigma(10)),
    )
    ..drawRRect(
      shape,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: CarromColors.caseWood,
          stops: [0, .5, 1],
        ).createShader(box),
    )
    ..drawRRect(
      shape.deflate(.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = CarromColors.railEdge,
    )
    ..drawRRect(slot.inflate(1), Paint()..color = CarromColors.inlay)
    ..drawRRect(
      slot,
      Paint()
        ..shader = const LinearGradient(
          colors: CarromColors.slot,
          stops: [0, .5, 1],
        ).createShader(box),
    );
  return slot;
}
