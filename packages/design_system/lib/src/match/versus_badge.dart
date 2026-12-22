import 'dart:async';
import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/looping.dart';
import 'package:material_ui/material_ui.dart';

/// `.vsx` and `.mmx`: the gold disc between two sides. Only for the eye.
class VersusBadge extends StatelessWidget {
  const VersusBadge({this.size = 40, this.beats = false, super.key});

  final double size;

  /// It grows and shrinks while something is awaited.
  final bool beats;

  static const _light = Color(0xFFFFD977);
  static const _dark = Color(0xFFE0A92C);

  @override
  Widget build(BuildContext context) {
    final disc = Transform.rotate(
      angle: -.14,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_light, _dark],
          ),
          boxShadow: [cssShadow(0, 4, 0, GameColors.goldEdge)],
        ),
        child: Text(
          'VS',
          textScaler: TextScaler.noScaling,
          style: GameType.display(
            size * .425,
            letterSpacing: 0,
          ).copyWith(color: GameColors.goldInk),
        ),
      ),
    );
    return ExcludeSemantics(
      child: beats
          ? Looping(
              isExtra: true,
              period: Motion.of(context).momentBeat,
              builder: (context, turn) => AnimatedBuilder(
                animation: turn,
                builder: (context, child) => Transform.scale(
                  scale: 1 + .05 * (1 - math.cos(turn.value * 2 * math.pi)),
                  child: child,
                ),
                child: disc,
              ),
            )
          : disc,
    );
  }
}

/// Comes in from its own side, from big, or from small: how the parts of a
/// match step onto the screen. Stands still with reduced motion.
class StepIn extends StatefulWidget {
  const StepIn({
    required this.child,
    this.from = Offset.zero,
    this.scale = 1,
    this.turn = 0,
    super.key,
  });

  final Widget child;

  /// How far away it starts.
  final Offset from;

  /// How big it starts, and how far turned.
  final double scale;
  final double turn;

  @override
  State<StepIn> createState() => _StepInState();
}

class _StepInState extends State<StepIn> with SingleTickerProviderStateMixin {
  late final _shown = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_shown.duration != null) return;
    final motion = Motion.of(context);
    _shown.duration = motion.stepIn;
    motion.isReduced ? _shown.value = 1 : unawaited(_shown.forward());
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shown,
    builder: (context, child) {
      final at = Motion.of(context).momentCurve.transform(_shown.value);
      final left = 1 - at;
      return Opacity(
        opacity: _shown.value,
        child: Transform.translate(
          offset: widget.from * left,
          child: Transform.rotate(
            angle: widget.turn * left,
            child: Transform.scale(
              scale: 1 + (widget.scale - 1) * left,
              child: child,
            ),
          ),
        ),
      );
    },
    child: widget.child,
  );
}
