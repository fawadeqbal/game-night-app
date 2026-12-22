import 'dart:math' as math;

import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/results/count_up.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:gn_design_system/src/widgets/looping.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `pwpop`: in from small and low, a little too far, and back.
class MomentPop extends StatelessWidget {
  const MomentPop(
    this.entrance, {
    super.key,
    required this.from,
    required this.child,
  });

  final Animation<double> entrance;

  /// The part of the entrance to wait.
  final double from;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final at = entrance.drive(
      CurveTween(
        curve: Interval(
          from,
          math.min(1, from + .86),
          curve: Motion.of(context).momentCurve,
        ),
      ),
    );
    return AnimatedBuilder(
      animation: at,
      builder: (context, child) => Opacity(
        opacity: at.value.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, 30 * (1 - at.value)),
          child: Transform.scale(scale: .4 + .6 * at.value, child: child),
        ),
      ),
      child: child,
    );
  }
}

/// The button asks to be tapped (`pwpulse`).
class MomentBeat extends StatelessWidget {
  const MomentBeat({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Looping(
    isExtra: true,
    period: Motion.of(context).momentBeat,
    builder: (context, turn) => AnimatedBuilder(
      animation: turn,
      builder: (context, child) => Transform.scale(
        scale: 1 + .03 * (1 - math.cos(turn.value * 2 * math.pi)),
        child: child,
      ),
      child: child,
    ),
  );
}

class MomentLink extends StatelessWidget {
  const MomentLink(this.label, {super.key, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onTap: onTap,
    builder: (context, {required pressed}) => Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: Space.x18),
      alignment: Alignment.center,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: GameType.body(FontSizes.base, weight: GameFonts.black).copyWith(
          color: GameColors.onFelt,
          decoration: TextDecoration.underline,
          decorationColor: GameColors.onFelt,
        ),
      ),
    ),
  );
}

/// The player's coins in the corner (`.pwbal`).
class MomentBalance extends StatelessWidget {
  const MomentBalance(this.coins, {super.key, required this.runs});

  final int coins;

  /// A new number runs up. Else it is shown as it is.
  final bool runs;

  static const _fill = Color(0x73000000);
  static const _ring = Color(0x80FFD666);

  static TextStyle get _style =>
      GameType.display(20, letterSpacing: 0).copyWith(color: GameColors.onFelt);

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _fill,
      borderRadius: BorderRadius.circular(Radii.pill),
      border: Border.all(color: _ring, width: 2),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 14, 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x6,
        children: [
          const CoinIcon(size: 28),
          if (runs)
            CountUp(coins, from: coins, style: _style)
          else
            Text(formatShort(coins), style: _style),
        ],
      ),
    ),
  );
}
