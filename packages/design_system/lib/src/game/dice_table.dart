import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/board_shell.dart';
import 'package:gn_design_system/src/game/die.dart';
import 'package:gn_design_system/src/game/turn_color.dart';
import 'package:gn_design_system/src/looks/dice_skin.dart';
import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// Bad news on the felt, light enough to read on every board.
const _badNews = Color(0xFFFFC9C1);

/// How the table reacts to what just happened on it.
enum FeltMood { calm, shake, flash }

/// Lets the table shake (`.shake`) or light up (`.flash`) for a moment. A new
/// [id] does it again.
class FeltReaction extends StatefulWidget {
  const FeltReaction({
    required this.id,
    required this.mood,
    required this.child,
    super.key,
  });

  final Object? id;
  final FeltMood mood;
  final Widget child;

  @override
  State<FeltReaction> createState() => _FeltReactionState();
}

class _FeltReactionState extends State<FeltReaction>
    with SingleTickerProviderStateMixin {
  static const _time = Duration(milliseconds: 550);

  late final _move = AnimationController(
    vsync: this,
    duration: _time,
    value: 1,
  );

  @override
  void didUpdateWidget(FeltReaction old) {
    super.didUpdateWidget(old);
    final isNew = old.id != widget.id || old.mood != widget.mood;
    if (isNew && widget.mood != FeltMood.calm) {
      unawaited(_move.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isReduced = Motion.of(context).isReduced;
    return AnimatedBuilder(
      animation: _move,
      child: widget.child,
      builder: (context, child) {
        final t = isReduced ? 1.0 : _move.value;
        final isShaking = widget.mood == FeltMood.shake && t < 1;
        final glow = widget.mood == FeltMood.flash
            ? (t < .4 ? t / .4 : (1 - t) / .6)
            : 0.0;
        return Transform.translate(
          offset: Offset(
            isShaking ? -8 * math.sin(t * 5 * math.pi) * (1 - t * .4) : 0,
            0,
          ),
          child: CustomPaint(
            foregroundPainter: _FlashPainter(glow),
            child: child,
          ),
        );
      },
    );
  }
}

class _FlashPainter extends CustomPainter {
  const _FlashPainter(this.glow);

  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    if (glow <= 0) return;
    final edge = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(BoardShellKind.felt.radius),
    );
    paintInsetShadow(
      canvas,
      edge.deflate(BoardShellKind.felt.rim),
      Offset.zero,
      120,
      GameColors.gold.withValues(alpha: .6 * glow),
    );
    canvas.drawRRect(
      edge.inflate(4 * glow),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8 * glow
        ..color = GameColors.gold.withValues(alpha: glow),
    );
  }

  @override
  bool shouldRepaint(_FlashPainter old) => old.glow != glow;
}

/// `.stage`: the dice in the middle of the table, as big as the room allows.
/// Tapping them rolls.
class DiceStage extends StatelessWidget {
  const DiceStage({
    required this.faces,
    required this.throwId,
    this.isRolling = false,
    this.isLit = false,
    this.skin = DiceSkin.classic,
    this.onTap,
    super.key,
  });

  final List<int> faces;

  /// Which throw [faces] are from.
  final Object? throwId;

  /// In the air, until the faces are known.
  final bool isRolling;
  final bool isLit;

  /// Of the player who throws.
  final DiceSkin skin;
  final VoidCallback? onTap;

  static const double _smallest = 44;
  static const double _biggest = 134;

  @override
  Widget build(BuildContext context) {
    final Size(:width, :height) = MediaQuery.sizeOf(context);
    final widest = height <= Breakpoints.short
        ? math.min(width * .24, height * .13)
        : width * .3;
    final gap = (width * .06).clamp(24.0, 56.0);
    return LayoutBuilder(
      builder: (context, box) {
        final size = math
            .min(widest, box.maxHeight * .68)
            .clamp(_smallest, _biggest);
        // The buttons below do the same, so a screen reader doesn't need it.
        return GestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: gap,
              children: [
                for (final (at, face) in faces.indexed)
                  Die(
                    value: face,
                    size: size,
                    rolling: isRolling,
                    throwId: throwId,
                    isLit: isLit,
                    skin: skin,
                    tint: TurnTint.of(context)?.color,
                    spins: at.isEven ? (720, 1080) : (1080, 720),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// `.chain`: the throws of one roll, one after the other.
class ThrowChain extends StatelessWidget {
  const ThrowChain({
    required this.throws,
    this.name,
    this.result,
    this.isLost = false,
    super.key,
  });

  /// Each throw as text, such as "6 + 6", and whether it is lit.
  final List<(String, bool)> throws;

  /// Whose roll it was, when it isn't the one on turn.
  final String? name;

  /// What it comes to, such as "= 33".
  final String? result;

  /// It came to nothing.
  final bool isLost;

  static const _chipInk = Color(0xFF1D1416);

  @override
  Widget build(BuildContext context) {
    final isShort = MediaQuery.sizeOf(context).height <= Breakpoints.short;
    TextStyle text(Color color) => GameType.body(
      FontSizes.base,
      weight: GameFonts.black,
      height: 1.5,
    ).copyWith(color: color);
    final soft = GameColors.onFelt.withValues(alpha: .92);
    return SizedBox(
      height: isShort ? 30 : 36,
      child: throws.isEmpty
          ? null
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                spacing: 8,
                children: [
                  if (name != null)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: Text(
                        name!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text(soft),
                      ),
                    ),
                  for (final (at, (dice, isLit)) in throws.indexed) ...[
                    if (at > 0)
                      ExcludeSemantics(
                        child: CustomPaint(
                          size: const Size(12, 10),
                          painter: _ArrowPainter(
                            soft,
                            Directionality.of(context),
                          ),
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isLit
                            ? GameColors.gold
                            : const Color(0xF2FFFFFF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        dice,
                        textDirection: TextDirection.ltr,
                        style: GameType.body(
                          FontSizes.bodyL,
                          weight: GameFonts.black,
                          height: 1.5,
                        ).copyWith(color: _chipInk),
                      ),
                    ),
                  ],
                  if (result != null)
                    Text(result!, style: text(isLost ? _badNews : soft)),
                ],
              ),
            ),
    );
  }
}

/// An arrow in the reading direction. Nunito has no such glyph.
class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.color, this.direction);

  final Color color;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final middle = size.height / 2;
    canvas.drawPath(
      Path()
        ..moveTo(1, middle)
        ..lineTo(size.width - 1, middle)
        ..moveTo(size.width - 5, middle - 4)
        ..lineTo(size.width - 1, middle)
        ..lineTo(size.width - 5, middle + 4),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) =>
      old.color != color || old.direction != direction;
}

enum MessageTone { plain, good, bad }

/// `.msg`: what just happened, in words, with a smaller [note] under it. The
/// room for it is always kept, so the dice never move.
class BoardMessage extends StatelessWidget {
  const BoardMessage(
    this.text, {
    this.note,
    this.tone = MessageTone.plain,
    this.isNoteGood = false,
    super.key,
  });

  final String text;
  final String? note;
  final MessageTone tone;
  final bool isNoteGood;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context);
    final size = (MediaQuery.sizeOf(context).width * .022).clamp(15.0, 19.0);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        height: scale.scale(size) * 1.3 + scale.scale(FontSizes.label) * 1.4,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Text(
                text,
                style:
                    GameType.body(
                      size,
                      weight: GameFonts.extraBold,
                      height: 1.3,
                    ).copyWith(
                      color: switch (tone) {
                        MessageTone.plain => GameColors.onFelt,
                        MessageTone.good => GameColors.gold,
                        MessageTone.bad => _badNews,
                      },
                    ),
              ),
              if (note case final note?)
                Text(
                  note,
                  style:
                      GameType.body(
                        FontSizes.label,
                        weight: isNoteGood ? GameFonts.black : GameFonts.bold,
                        height: 1.4,
                      ).copyWith(
                        color: isNoteGood
                            ? GameColors.gold
                            : GameColors.onFelt.withValues(alpha: .9),
                      ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
