import 'package:flutter/rendering.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/glow.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The shapes a widget on the phone's home screen comes in. They are drawn at
/// [size] or a little longer one way, and scaled to what the phone gives them.
enum PhoneWidgetSize {
  small(Size(170, 170)),
  wide(Size(364, 170)),
  big(Size(364, 382));

  const PhoneWidgetSize(this.size);

  final Size size;
}

/// What a widget lies on.
enum PhoneWidgetGround { felt, card, wood }

/// The ground of a widget on the phone's home screen, with [child] on it.
///
/// These are drawn into pictures, off the screen: nothing in them moves, and
/// the phone itself opens what a [PhoneWidgetLink] names.
class PhoneWidgetFrame extends StatelessWidget {
  const PhoneWidgetFrame({
    required this.ground,
    required this.child,
    this.isRounded = true,
    super.key,
  });

  final PhoneWidgetGround ground;
  final Widget child;

  /// An iPhone cuts the corners itself.
  final bool isRounded;

  static const double radius = 26;
  static const double padding = 15;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final corners = isRounded
        ? BorderRadius.circular(radius)
        : BorderRadius.zero;
    final ink = ground == PhoneWidgetGround.card ? c.ink : GameColors.onFelt;
    // It is as large as its place on the home screen, and so are its words.
    return MediaQuery.withNoTextScaling(
      child: ClipRRect(
        borderRadius: corners,
        child: CustomPaint(
          painter: _GroundPainter(ground, c, isRounded: isRounded),
          child: DefaultTextStyle(
            style: TextStyle(color: ink),
            child: IconTheme(
              data: IconThemeData(color: ink),
              child: Padding(
                padding: const EdgeInsets.all(padding),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GroundPainter extends CustomPainter {
  const _GroundPainter(this.ground, this.c, {required this.isRounded});

  final PhoneWidgetGround ground;
  final GameColors c;
  final bool isRounded;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    switch (ground) {
      case PhoneWidgetGround.card:
        canvas.drawRect(box, Paint()..color = c.card);
      case PhoneWidgetGround.felt:
        canvas.drawRect(box, Paint()..color = c.felt);
        paintGlow(
          canvas,
          size,
          center: const Offset(.5, .1),
          radius: const Size(.8, .9),
          color: c.felt2,
          reach: .9,
        );
      case PhoneWidgetGround.wood:
        canvas.drawRect(
          box,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [c.trophyHi, c.trophy],
            ).createShader(box),
        );
        if (!isRounded) return;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            box.deflate(1),
            const Radius.circular(PhoneWidgetFrame.radius - 1),
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = Space.x2
            ..color = GameColors.goldEdge,
        );
    }
  }

  @override
  bool shouldRepaint(_GroundPainter old) =>
      old.ground != ground || old.c != c || old.isRounded != isRounded;
}

/// A part of a widget that opens [location] in the app. The phone needs to
/// know where it is: see [PhoneWidgetSpots].
class PhoneWidgetLink extends SingleChildRenderObjectWidget {
  const PhoneWidgetLink(this.location, {super.child, super.key});

  final String location;

  @override
  RenderPhoneWidgetSpot createRenderObject(BuildContext context) =>
      RenderPhoneWidgetSpot(location: location);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPhoneWidgetSpot renderObject,
  ) => renderObject.location = location;
}

/// Room for a clock that counts down to [until]. A picture can't, so the phone
/// puts its own there.
class PhoneWidgetClock extends SingleChildRenderObjectWidget {
  const PhoneWidgetClock(this.until, {super.child, super.key});

  final DateTime until;

  @override
  RenderPhoneWidgetSpot createRenderObject(BuildContext context) =>
      RenderPhoneWidgetSpot(until: until);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPhoneWidgetSpot renderObject,
  ) => renderObject.until = until;
}

/// A place in the picture where the phone does something by itself.
class RenderPhoneWidgetSpot extends RenderProxyBox {
  RenderPhoneWidgetSpot({this.location, this.until});

  String? location;
  DateTime? until;
}

/// Finds the spots of a laid out widget.
abstract final class PhoneWidgetSpots {
  /// Each with its place in [root], as shares of its size.
  static List<(RenderPhoneWidgetSpot, Rect)> of(RenderBox root) {
    final found = <(RenderPhoneWidgetSpot, Rect)>[];
    void look(RenderObject object) {
      if (object is RenderPhoneWidgetSpot) {
        final box = MatrixUtils.transformRect(
          object.getTransformTo(root),
          Offset.zero & object.size,
        );
        found.add((
          object,
          Rect.fromLTWH(
            box.left / root.size.width,
            box.top / root.size.height,
            box.width / root.size.width,
            box.height / root.size.height,
          ),
        ));
      }
      object.visitChildren(look);
    }

    look(root);
    return found;
  }
}
