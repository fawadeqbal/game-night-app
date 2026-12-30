import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/frame_metrics.dart';
import 'package:gn_design_system/src/game/turn_clock.dart';
import 'package:gn_design_system/src/game/turn_color.dart';
import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/inset_highlight.dart';
import 'package:gn_design_system/src/widgets/moving_paint.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// The bottom bar's wide gold Roll button (`.gs.gf .dctl .rollb`), with a
/// breathing halo while it waits for you. Off when it isn't your turn.
class RollButton extends StatefulWidget {
  const RollButton({required this.onPressed, this.label = 'Roll', super.key});

  final VoidCallback? onPressed;
  final String label;

  static const edge = Color(0xFFA8761F);
  static const light = Color(0xFFFFE7A3);
  static const deep = Color(0xFFE9A520);
  static const gloss = Color(0x99FFFFFF);
  static const double radius = 19;

  /// How far its edge is under its box.
  static const double foot = 5;

  @override
  State<RollButton> createState() => _RollButtonState();
}

class _RollButtonState extends State<RollButton>
    with SingleTickerProviderStateMixin {
  late final _halo = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _halo.duration = Motion.of(context).rollHalo;
    _sync();
  }

  @override
  void didUpdateWidget(RollButton old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.onPressed != null && _halo.duration != Duration.zero) {
      if (!_halo.isAnimating) _halo.repeat();
    } else {
      _halo
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _halo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final m = FrameMetrics.of(context);
    final narrow = size.width <= Breakpoints.small;
    final enabled = widget.onPressed != null;
    final room = ClockRoom.of(context);
    final hasClock = room != EdgeInsets.zero;
    final height = hasClock ? m.timedRoll : m.roll.height;
    final halo = TurnTint.of(context)?.light ?? GameColors.gold;
    return Pressable(
      label: widget.label,
      onTap: widget.onPressed,
      builder: (context, {required pressed}) {
        final down = pressed && enabled;
        final button = AnimatedSlide(
          duration: Motion.of(context).press,
          offset: Offset(0, down ? 4 / height : 0),
          child: Container(
            width: narrow ? 148 : m.roll.width,
            height: height,
            padding: narrow ? const EdgeInsets.only(left: 20) : null,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(RollButton.radius),
              // radial-gradient(circle at 35% 30%, #ffe7a3, #ffc94d 45%,
              // #e9a520), reaching the farthest corner.
              gradient: RadialGradient(
                center: const Alignment(-.3, -.4),
                radius: _farthestCorner(narrow ? 148 : m.roll.width, height),
                colors: const [
                  RollButton.light,
                  GameColors.gold,
                  RollButton.deep,
                ],
                stops: const [0, .45, 1],
              ),
              boxShadow: down
                  ? [cssShadow(0, 1, 0, RollButton.edge)]
                  : [
                      cssShadow(0, 10, 20, const Color(0x59000000)),
                      cssShadow(0, RollButton.foot, 0, RollButton.edge),
                    ],
            ),
            foregroundDecoration: const InsetShine(
              radius: RollButton.radius,
              color: RollButton.gloss,
              depth: 3,
            ),
            child: Row(
              mainAxisAlignment: narrow
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              spacing: 10,
              children: [
                DiceIcon(size: m.rollIcon, color: GameColors.goldInk),
                // Already the biggest text on the screen, so with larger
                // text it grows only as far as the button goes.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.label,
                      style: GameType.display(
                        m.rollFont,
                        letterSpacing: .03,
                      ).copyWith(color: GameColors.goldInk),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        final look = MovingPaint(
          animation: _halo,
          child: button,
          painter: () {
            final v = _halo.value;
            final t = Curves.easeInOut.transform(v < .5 ? v * 2 : 2 - v * 2);
            // ::after: `0 0 0 8px rgba(255,201,77,.2)` on an 18 px box.
            // The time that runs round it says it as well.
            return t == 0 || hasClock
                ? null
                : OutsideShadows(
                    radius: 18,
                    shadows: [
                      cssShadow(
                        0,
                        0,
                        0,
                        halo.withValues(alpha: .2 * t),
                        spread: 8,
                      ),
                    ],
                  );
          },
        );
        final whole = Padding(padding: room, child: look);
        if (enabled) return whole;
        // `opacity: .62; filter: saturate(.6) brightness(.9)`
        return Opacity(
          opacity: DisabledLook.opacity,
          child: ColorFiltered(
            colorFilter: ColorFilter.matrix([
              for (final (i, v) in DisabledLook.saturate(.6).indexed)
                i < 15 && i % 5 < 3 ? v * .9 : v,
            ]),
            child: whole,
          ),
        );
      },
    );
  }

  /// CSS `circle farthest-corner` from (35%, 30%), as a fraction of the
  /// shorter side, which is how Flutter sizes a [RadialGradient].
  static double _farthestCorner(double w, double h) {
    final dx = w * .65;
    final dy = h * .7;
    return Offset(dx, dy).distance / (w < h ? w : h);
  }
}

/// The dice icon on the Roll button: a rounded square with three pips.
class DiceIcon extends StatelessWidget {
  const DiceIcon({required this.size, required this.color, super.key});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _DicePainter(color));
}

class _DicePainter extends CustomPainter {
  const _DicePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 24;
    canvas.scale(k);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(3.5, 3.5, 17, 17),
        const Radius.circular(4.5),
      ),
      stroke,
    );
    final fill = Paint()..color = color;
    for (final c in const [
      Offset(8.5, 8.5),
      Offset(12, 12),
      Offset(15.5, 15.5),
    ]) {
      canvas
        ..drawCircle(c, 1.4, fill)
        ..drawCircle(c, 1.4, stroke);
    }
  }

  @override
  bool shouldRepaint(_DicePainter old) => old.color != color;
}
