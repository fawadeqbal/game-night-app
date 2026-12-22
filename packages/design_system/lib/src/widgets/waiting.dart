import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/looping.dart';
import 'package:material_ui/material_ui.dart';

/// `.waiting`: what the game waits for, with dots that come and go. Read out
/// when it changes.
class WaitingStrip extends StatelessWidget {
  const WaitingStrip(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(Space.x14),
        decoration: BoxDecoration(
          color: c.soft,
          borderRadius: BorderRadius.circular(Radii.button),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: Space.x10,
          children: [
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: GameType.body(
                  FontSizes.base,
                  weight: GameFonts.extraBold,
                ).copyWith(color: c.ink),
              ),
            ),
            const WaitingDots(),
          ],
        ),
      ),
    );
  }
}

/// `.dots`: three dots, one after the other.
class WaitingDots extends StatelessWidget {
  const WaitingDots({super.key});

  static const _size = Size(36, 8);

  @override
  Widget build(BuildContext context) => Looping(
    period: const Duration(milliseconds: 1200),
    builder: (context, turn) => CustomPaint(
      size: _size,
      painter: _DotsPainter(GameColors.of(context).accent, turn),
    ),
  );
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color, this.turn) : super(repaint: turn);

  final Color color;
  final Animation<double> turn;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height / 2;
    for (var i = 0; i < 3; i++) {
      // Full, faint half way, and full again (`@keyframes blink`).
      final t = (turn.value - i / 6) % 1;
      final shown = turn.value == 0 ? 1.0 : .2 + .8 * (2 * t - 1).abs();
      canvas.drawCircle(
        Offset(size.width / 2 + (i - 1) * 12.0, r),
        r,
        Paint()..color = color.withValues(alpha: shown),
      );
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.color != color;
}

/// `.loading`: two dice hop while a screen opens, with a line about it.
class LoadingDice extends StatelessWidget {
  const LoadingDice(this.text, {super.key});

  final String text;

  static const double _height = 44;
  static const double _ink = .9;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x14,
      children: [
        Looping(
          period: const Duration(milliseconds: 1100),
          builder: (context, turn) => CustomPaint(
            size: const Size(_DicePainter.die * 2 + Space.x10, _height),
            painter: _DicePainter(turn),
          ),
        ),
        Text(
          text,
          textAlign: TextAlign.center,
          style: GameType.body(
            FontSizes.base,
            weight: GameFonts.bold,
          ).copyWith(color: Colors.white.withValues(alpha: _ink)),
        ),
      ],
    ),
  );
}

class _DicePainter extends CustomPainter {
  _DicePainter(this.turn) : super(repaint: turn);

  final Animation<double> turn;

  static const double die = 30;
  static const double _hop = 9;
  static const _pips = [
    [Offset.zero, Offset(-8, -8), Offset(8, 8)],
    [Offset.zero, Offset(-8, -8), Offset(8, 8), Offset(-8, 8), Offset(8, -8)],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (i, pips) in _pips.indexed) {
      final t = (turn.value - i * .16) % 1;
      final up = turn.value == 0 ? 0.0 : math.max(0, math.sin(t * 2 * math.pi));
      final box = Rect.fromLTWH(
        i * (die + Space.x10),
        (size.height - die) / 2 - up * _hop,
        die,
        die,
      );
      final round = RRect.fromRectAndRadius(box, const Radius.circular(8));
      final shadow = cssShadow(0, 4, 8, const Color(0x40000000));
      canvas
        ..drawRRect(round.shift(shadow.offset), shadow.toPaint())
        ..drawRRect(round, Paint()..color = GameColors.die);
      for (final pip in pips) {
        canvas.drawCircle(
          box.center + pip,
          3.5,
          Paint()..color = GameColors.pip,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DicePainter old) => false;
}
