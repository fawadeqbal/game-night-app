import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/rolling_die.dart';
import 'package:material_ui/material_ui.dart';

/// A small picture in a chat or a form. A tap opens it, or takes it out where
/// it [isPicked] but not sent yet.
class PictureThumb extends StatelessWidget {
  const PictureThumb({
    required this.image,
    required this.label,
    required this.onPressed,
    this.isPicked = false,
    this.isBroken = false,
    super.key,
  });

  /// Null while it is on its way.
  final ImageProvider? image;

  /// Read out, with what a tap does.
  final String label;
  final VoidCallback? onPressed;
  final bool isPicked;

  /// It couldn't be loaded. A tap tries again.
  final bool isBroken;

  static const double sent = 132;
  static const double picked = 60;
  static const double _cross = 22;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final size = isPicked ? picked : sent;
    final image = this.image;
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => Opacity(
        opacity: pressed ? .7 : 1,
        child: Container(
          width: size,
          height: size,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: c.line,
            borderRadius: BorderRadius.circular(Radii.chip),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (image != null)
                Image(image: image, fit: BoxFit.cover)
              else
                Center(
                  child: isBroken
                      ? GameIcon(GameIcons.resultAgain, color: c.muted)
                      : const RollingDie(size: RollingDie.small),
                ),
              if (isPicked)
                PositionedDirectional(
                  top: Space.x2,
                  end: Space.x2,
                  child: Container(
                    width: _cross,
                    height: _cross,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.shade,
                      shape: BoxShape.circle,
                    ),
                    child: const GameIcon(
                      _x,
                      size: 14,
                      color: GameColors.onFelt,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static const _x = GameIconData(stroke: 'M6 6l12 12M18 6L6 18', width: 3);
}

/// Who answers in a chat with the team: a face of its own, so that nobody
/// takes it for a player.
class TeamFace extends StatelessWidget {
  const TeamFace({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: GameColors.gold,
      shape: BoxShape.circle,
    ),
    child: GameIcon(
      GameIcons.chat,
      size: size * .6,
      color: GameColors.goldInk,
    ),
  );
}
