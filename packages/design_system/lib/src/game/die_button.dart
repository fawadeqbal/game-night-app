import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/die.dart';
import 'package:gn_design_system/src/looks/dice_skin.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/widgets/looping.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';

/// `.skdie`: the die itself is the button. It glows while it waits for a tap,
/// and dims when it doesn't answer one.
class DieButton extends StatelessWidget {
  const DieButton({
    required this.label,
    required this.value,
    required this.size,
    this.throwId,
    this.isRolling = false,
    this.isMine = false,
    this.skin = DiceSkin.classic,
    this.picture,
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

  /// It is this player's to roll, now or as soon as the last roll is done.
  final bool isMine;

  /// Of the player who throws.
  final DiceSkin skin;

  /// A die that lies on the table by itself, in place of one in a well.
  final Widget? picture;
  final VoidCallback? onPressed;

  static const _breath = Duration(milliseconds: 1800);
  static const _edge = Color(0x33FFDCAA);
  static const _fill = [Color(0x38FFEBBE), Color(0x59000000)];

  @override
  Widget build(BuildContext context) {
    final isLive = onPressed != null;
    final well =
        picture ??
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * .28),
            gradient: const RadialGradient(
              center: Alignment(0, -.24),
              radius: .8,
              colors: _fill,
            ),
            border: Border.all(color: _edge, width: 2),
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: Opacity(
                opacity: isMine && !isLive ? .88 : 1,
                child: Die(
                  value: value,
                  size: size * .74,
                  throwId: throwId,
                  rolling: isRolling,
                  isLit: false,
                  shadow: const (10, 8),
                  skin: skin,
                ),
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
                    builder: (context, turn) => AnimatedBuilder(
                      animation: turn,
                      builder: (context, _) {
                        final t = turn.value < .5
                            ? turn.value * 2
                            : 2 - turn.value * 2;
                        return CustomPaint(
                          painter: OutsideShadows(
                            radius: size * .28,
                            shadows: [
                              cssShadow(
                                0,
                                0,
                                18 + 10 * t,
                                GameColors.gold.withValues(alpha: .35 + .3 * t),
                                spread: 4 * t,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ),
          well,
        ],
      ),
    );
  }
}
