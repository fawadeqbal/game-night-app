import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:material_ui/material_ui.dart';

/// The lucky boxes, with their colours on the web (`BOX_COL`, `.bxo`).
enum GiftBoxKind {
  lucky(
    [Color(0xFF34D399), Color(0xFF059669)],
    Color(0xFFFDE047),
    card: [Color(0xFF1A7A50), Color(0xFF0D5C3D)],
  ),
  gold(
    [Color(0xFFFCD34D), Color(0xFFD97706)],
    Color(0xFFEF4444),
    card: [Color(0xFF9E5F05), Color(0xFF7A3D04)],
  ),
  diamond(
    [Color(0xFF7DD3FC), Color(0xFF7C3AED)],
    Color(0xFFF9A8D4),
    card: [Color(0xFF6D3BD6), Color(0xFF2B1A6E)],
  );

  const GiftBoxKind(this.colors, this.ribbon, {required this.card});

  final List<Color> colors;
  final Color ribbon;

  /// Behind the box where it is sold, dark enough for white words.
  final List<Color> card;
}

/// `boxSvg`: a present in the colours of its [kind].
class GiftBox extends StatelessWidget {
  const GiftBox({
    required this.size,
    this.kind = GiftBoxKind.gold,
    this.opened = 0,
    super.key,
  });

  final double size;
  final GiftBoxKind kind;

  /// From 0, closed, to 1, when the lid is gone.
  final double opened;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _GiftPainter(kind, opened));
}

class _GiftPainter extends CustomPainter {
  const _GiftPainter(this.kind, this.opened);

  final GiftBoxKind kind;
  final double opened;

  static final _bow = svgPath(
    'M32 20c-4-9-15-9-13-2 1 3 8 3 13 2zM32 20c4-9 15-9 13-2-1 3-8 3-13 2z',
  );
  static final _gem = svgPath('M18 40l4-4 4 4-4 6z');

  /// How far the lid flies, and how much it turns.
  static const double _lift = 23;
  static const double _turn = -math.pi / 10;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    void part(Rect box, double radius, {Color? edge}) {
      final shape = RRect.fromRectAndRadius(box, Radius.circular(radius));
      canvas.drawRRect(
        shape,
        Paint()
          ..shader = ui.Gradient.linear(
            box.topCenter,
            box.bottomCenter,
            kind.colors,
          ),
      );
      if (edge != null) canvas.drawRRect(shape, _line(edge));
    }

    final ribbon = Paint()..color = kind.ribbon;
    part(const Rect.fromLTWH(10, 28, 44, 30), 4);
    canvas.drawRect(const Rect.fromLTWH(29, 28, 6, 30), ribbon);
    if (kind == GiftBoxKind.diamond) {
      canvas.drawPath(_gem, Paint()..color = const Color(0xB3FFFFFF));
    }
    if (opened >= 1) return;
    if (opened > 0) {
      canvas
        ..translate(32, 31 - _lift * opened)
        ..rotate(_turn * opened)
        ..translate(-32, -31)
        ..saveLayer(
          const Rect.fromLTWH(0, 0, 64, 40),
          Paint()..color = Color.fromRGBO(0, 0, 0, 1 - opened),
        );
    }
    part(const Rect.fromLTWH(7, 20, 50, 11), 3, edge: const Color(0x1F000000));
    canvas
      ..drawRect(const Rect.fromLTWH(29, 20, 6, 11), ribbon)
      ..drawPath(_bow, ribbon)
      ..drawPath(_bow, _line(const Color(0x26000000)));
    if (opened > 0) canvas.restore();
  }

  static Paint _line(Color color) => Paint()
    ..style = PaintingStyle.stroke
    ..color = color;

  @override
  bool shouldRepaint(_GiftPainter old) =>
      old.kind != kind || old.opened != opened;
}

/// `.bxstage`: a box to open. It grows in and floats, then the lid lifts off
/// and light comes out.
class BoxStage extends StatefulWidget {
  const BoxStage({required this.kind, required this.isOpen, super.key});

  final GiftBoxKind kind;
  final bool isOpen;

  @override
  State<BoxStage> createState() => _BoxStageState();
}

class _BoxStageState extends State<BoxStage> with TickerProviderStateMixin {
  static const double _height = 170;
  static const double _box = 130;
  static const double _glow = 150;
  static const _opening = Duration(milliseconds: 500);
  static const _floating = Duration(milliseconds: 1600);

  late final _lid = AnimationController(
    vsync: this,
    duration: _opening,
    value: widget.isOpen ? 1 : 0,
  );
  late final _float = AnimationController(vsync: this, duration: _floating);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _move();
  }

  @override
  void didUpdateWidget(BoxStage old) {
    super.didUpdateWidget(old);
    if (old.isOpen != widget.isOpen) _move();
  }

  void _move() {
    final isStill = Motion.of(context).isReduced;
    if (widget.isOpen) {
      _float.stop();
      if (isStill) {
        _lid.value = 1;
      } else {
        _lid.forward();
      }
    } else {
      _lid.value = 0;
      if (!Motion.of(context).hasExtras) {
        _float.stop();
      } else if (!_float.isAnimating) {
        _float.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _lid.dispose();
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: _height,
      child: AnimatedBuilder(
        animation: Listenable.merge([_lid, _float]),
        builder: (context, _) {
          final opened = Curves.easeOut.transform(_lid.value);
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: 1 + opened * .5,
                child: Opacity(
                  opacity: .35 + .65 * opened,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [Color(0xCCFFDC78), Color(0x00FFDC78)],
                        stops: [0, .65],
                      ),
                    ),
                    child: SizedBox.square(dimension: _glow),
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(
                  0,
                  16 * opened -
                      6 *
                          Curves.easeInOut.transform(_float.value) *
                          (1 - opened),
                ),
                child: GiftBox(
                  size: _box * (1 - .1 * opened),
                  kind: widget.kind,
                  opened: opened,
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
