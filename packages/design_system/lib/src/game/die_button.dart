import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/die.dart';
import 'package:gn_design_system/src/game/turn_clock.dart';
import 'package:gn_design_system/src/game/turn_color.dart';
import 'package:gn_design_system/src/looks/dice_skin.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/widgets/looping.dart';
import 'package:gn_design_system/src/widgets/moving_paint.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';

/// `.skdie`: the die itself is the button. It glows while it waits for a tap.
/// The die is as solid when it doesn't: one that fades looks like glass.
class DieButton extends StatelessWidget {
  const DieButton({
    required this.label,
    required this.value,
    required this.size,
    this.throwId,
    this.isRolling = false,
    this.skin = DiceSkin.classic,
    this.onPressed,
    super.key,
  });

  /// Read out.
  final String label;
  final int value;
  final double size;

  /// Which throw [value] is from.
  final Object? throwId;
  final bool isRolling;

  /// Of the player who throws.
  final DiceSkin skin;

  final VoidCallback? onPressed;

  static const _breath = Duration(milliseconds: 1800);
  static const _edge = Color(0x33FFDCAA);
  static const _quietEdge = Color(0x1FFFFFFF);
  static const _plate = Color(0xB3000000);
  static const _fill = [Color(0x38FFEBBE), Color(0x59000000)];

  @override
  Widget build(BuildContext context) {
    final isLive = onPressed != null;
    final turn = TurnTint.of(context);
    final glow = turn?.light ?? GameColors.gold;
    final room = ClockRoom.of(context);
    final hasClock = room != EdgeInsets.zero;
    final around = Radius.circular(size * .28 + room.left);
    final well = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .28),
        gradient: const RadialGradient(
          center: Alignment(0, -.24),
          radius: .8,
          colors: _fill,
        ),
        border: Border.all(
          // Beside the clock it would be a second line in the same colour.
          color: hasClock
              ? _quietEdge
              : turn?.light.withValues(alpha: .6) ?? _edge,
          width: 2,
        ),
      ),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: Die(
            value: value,
            size: size * .74,
            throwId: throwId,
            rolling: isRolling,
            isLit: false,
            shadow: const (10, 8),
            skin: skin,
            tint: turn?.color,
          ),
        ),
      ),
    );
    // The glow is apart from the die, which keeps rolling as it comes and goes.
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: !isLive
                ? const SizedBox.shrink()
                : Looping(
                    isExtra: true,
                    period: _breath,
                    builder: (context, turn) => MovingPaint(
                      animation: turn,
                      painter: () {
                        final t = turn.value < .5
                            ? turn.value * 2
                            : 2 - turn.value * 2;
                        return OutsideShadows(
                          radius: around.x,
                          shadows: [
                            cssShadow(
                              0,
                              0,
                              18 + 10 * t,
                              glow.withValues(alpha: .35 + .3 * t),
                              spread: 4 * t,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
          ),
          if (hasClock)
            // The edge of the bar it stands out of would go across the time.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(around),
                  color: Color.alphaBlend(_plate, GameColors.of(context).felt2),
                ),
              ),
            ),
          Padding(padding: room, child: well),
        ],
      ),
    );
  }
}
