import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/glow.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/looks/avatar_frame.dart';
import 'package:gn_design_system/src/menu/menu_item.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/chips.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:gn_design_system/src/widgets/game_avatar.dart';
import 'package:gn_design_system/src/widgets/inset_highlight.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.mhero`: the player on top of the menu, with their level and money.
class MenuPlayer extends StatelessWidget {
  const MenuPlayer({
    required this.name,
    required this.label,
    required this.onPressed,
    this.levelLabel,
    this.progress = 0,
    this.image,
    this.frame = AvatarFrame.none,
    this.coins,
    this.gems,
    super.key,
  });

  final String name;

  /// Read out, with everything on the card.
  final String label;

  /// Such as "Lv 24". Null until it is known.
  final String? levelLabel;

  /// Into the level, 0 to 1.
  final double progress;
  final ImageProvider? image;

  /// The one they wear, in place of the gold ring.
  final AvatarFrame frame;
  final int? coins;
  final int? gems;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    // As bright in the dark as in the light.
    final board = c.board.palette;
    final compact = MenuItem.isCompact(context);
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [board.felt, board.felt2],
          ),
          borderRadius: BorderRadius.circular(Radii.hero),
          boxShadow: [
            cssShadow(0, 10, 22, const Color(0x2E000000)),
            cssShadow(
              0,
              4,
              0,
              mixOklab(board.felt, const Color(0xFF000000), .7),
            ),
          ],
        ),
        foregroundDecoration: const InsetShine(
          radius: Radii.hero,
          color: Color(0x2EFFFFFF),
        ),
        child: CustomPaint(
          foregroundPainter: const _Light(),
          child: Padding(
            padding: const EdgeInsets.all(Space.x12),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.4,
              child: Row(
                spacing: Space.x10,
                children: [
                  RoomForFrame(
                    frame: frame,
                    size: compact ? 40 : 48,
                    builder: (size) => GameAvatar(
                      name: name,
                      color: GameAvatar.colors.first,
                      size: size,
                      fontSize: FontSizes.h2,
                      ring: const AvatarRing(GameColors.gold, 3).unless(frame),
                      frame: frame,
                      image: image,
                    ),
                  ),
                  Expanded(child: _who()),
                  if (coins case final coins?)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      spacing: Space.x3,
                      children: [
                        _Amount(const CoinIcon(size: 17), coins),
                        if (gems case final gems?)
                          _Amount(const GemIcon(size: 17), gems),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _who() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 5,
    children: [
      Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style:
            GameType.body(
              FontSizes.titleL,
              weight: GameFonts.bold,
              height: 1.1,
            ).copyWith(
              color: GameColors.onFelt,
              shadows: [cssTextShadow(1, 0, const Color(0x40000000))],
            ),
      ),
      if (levelLabel case final level?)
        Row(
          spacing: 7,
          children: [
            LevelTag(level),
            Expanded(
              child: XpBar(
                progress: progress,
                gold: true,
                height: 7,
                maxWidth: double.infinity,
              ),
            ),
          ],
        ),
    ],
  );
}

class _Amount extends StatelessWidget {
  const _Amount(this.icon, this.value);

  final Widget icon;
  final int value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(5, 3, 9, 3),
    decoration: BoxDecoration(
      color: const Color(0x47000000),
      borderRadius: BorderRadius.circular(Radii.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        icon,
        Text(
          formatShort(value),
          style: GameType.display(
            FontSizes.bodyL,
            letterSpacing: 0,
          ).copyWith(color: GameColors.onFelt, height: 1.5),
        ),
      ],
    ),
  );
}

class _Light extends CustomPainter {
  const _Light();

  @override
  void paint(Canvas canvas, Size size) => paintGlow(
    canvas,
    size,
    center: Offset.zero,
    radius: const Size(.8, 1.2),
    color: const Color(0x29FFFFFF),
    reach: .55,
  );

  @override
  bool shouldRepaint(_Light old) => false;
}
