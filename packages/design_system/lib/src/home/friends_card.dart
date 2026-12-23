import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/home/home_metrics.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/big_button.dart';
import 'package:gn_design_system/src/widgets/inset_highlight.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/pulse_dot.dart';
import 'package:material_ui/material_ui.dart';

/// The way to the player's friends on Home, solid like the buttons above it,
/// with who of them is online.
class FriendsCard extends StatelessWidget {
  const FriendsCard({
    required this.title,
    required this.detail,
    required this.onPressed,
    this.isLive = false,
    this.faces = const [],
    this.badge,
    this.isLocked = false,
    super.key,
  });

  final String title;

  /// How many are online, or what to do without any.
  final String detail;
  final VoidCallback onPressed;

  /// With a dot that says it is about now.
  final bool isLive;

  /// The avatars of friends online, each [faceSize] wide. The first few.
  final List<Widget> faces;

  /// Over the icon's corner.
  final Widget? badge;

  /// Shows a small lock: it opens once the player has an account.
  final bool isLocked;

  static const double faceSize = 32;
  static const double _faceEdge = 2;
  static const double _faceStep = 26;

  /// [PulseDot.online], darker for a bright card.
  static const _live = Color(0xFF0E8F45);

  @override
  Widget build(BuildContext context) {
    final look = BigButtonLook.of(BigButtonKind.join, GameColors.of(context));
    final size = HomeMetrics.of(context).button;
    return Pressable(
      label: '$title. $detail',
      onTap: onPressed,
      builder: (context, {required pressed}) => PressShift(
        pressed: pressed,
        depth: BigButton.pressDepth,
        duration: BigButton.pressDuration,
        child: CustomPaint(
          painter: OutsideShadows(
            shadows: pressed ? look.pressedShadows : look.shadows,
            radius: size.radius,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: look.gradient,
              borderRadius: BorderRadius.circular(size.radius),
            ),
            child: CustomPaint(
              foregroundPainter: InsetHighlight(
                radius: size.radius,
                color: look.highlight,
              ),
              child: Stack(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(size.height, HitTarget.button),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.x14,
                        vertical: Space.x4,
                      ),
                      child: Row(
                        spacing: Space.x12,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              GameIcon(
                                GameIcons.friends,
                                size: size.icon,
                                color: look.ink,
                              ),
                              if (badge case final badge?)
                                PositionedDirectional(
                                  top: -Space.x10,
                                  start: -Space.x10,
                                  child: badge,
                                ),
                            ],
                          ),
                          Expanded(child: _words(context, look.ink, size)),
                          if (faces.isNotEmpty) _faces(),
                        ],
                      ),
                    ),
                  ),
                  if (isLocked)
                    PositionedDirectional(
                      top: Space.x8,
                      end: Space.x10,
                      child: LockMark(color: look.ink),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _words(BuildContext context, Color ink, BigButtonSize size) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GameType.display(TallScript.fit(context, size.title))
            .copyWith(color: ink, height: 1.15),
      ),
      Row(
        spacing: Space.x6,
        children: [
          if (isLive) const PulseDot(color: _live),
          Flexible(
            child: Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GameType.body(
                FontSizes.body,
                weight: GameFonts.extraBold,
              ).copyWith(color: ink),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _faces() {
    const whole = faceSize + _faceEdge * 2;
    return SizedBox(
      width: whole + _faceStep * (faces.length - 1),
      height: whole,
      child: Stack(
        children: [
          for (final (i, face) in faces.indexed)
            PositionedDirectional(
              start: i * _faceStep,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: GameColors.onFelt,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(_faceEdge),
                  child: face,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
