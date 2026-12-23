import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:gn_design_system/src/widgets/swipe_actions.dart';
import 'package:material_ui/material_ui.dart';

/// What a [NoticeRow] is about, with the colour and the icon of `.nic`.
enum NoticeKind {
  friends(Color(0xFF2E8BFF), GameIcons.friends),
  games(Color(0xFF2EC4B6), GameIcons.noticeGames),
  rewards(Color(0xFFE0A92C), GameIcons.noticeRewards),
  news(Color(0xFF9B5CF6), GameIcons.noticeNews);

  const NoticeKind(this.color, this.icon);

  final Color color;
  final GameIconData icon;
}

/// `.nrow`: a line of the inbox. One that is new has a gold edge, a red dot and
/// a heavier title.
class NoticeRow extends StatelessWidget {
  const NoticeRow({
    required this.kind,
    required this.title,
    required this.when,
    required this.onPressed,
    this.body,
    this.unreadLabel,
    super.key,
  });

  final NoticeKind kind;
  final String title;
  final String? body;

  /// Such as "5 min ago".
  final String when;

  /// Read out for one that is new. Null once it was read.
  final String? unreadLabel;
  final VoidCallback onPressed;

  static const double _icon = 40;
  static const double _dot = 10;
  static const double _edge = 3;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isUnread = unreadLabel != null;
    final isLarge = isLargeText(context);
    final radius = SwipeActions.radiusOf(context, Radii.button);
    final time = Text(
      when,
      style: GameType.body(
        FontSizes.small,
        weight: GameFonts.bold,
      ).copyWith(color: c.muted),
    );
    final dot = Container(
      width: _dot,
      height: _dot,
      decoration: BoxDecoration(
        color: isUnread ? GameColors.redDot : null,
        shape: BoxShape.circle,
      ),
    );
    return Pressable(
      label: [?unreadLabel, title, ?body, when].join('. '),
      onTap: onPressed,
      builder: (context, {required pressed}) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.x14,
          vertical: Space.x12,
        ),
        decoration: BoxDecoration(
          color: pressed ? c.line : c.soft,
          borderRadius: BorderRadius.circular(radius),
        ),
        foregroundDecoration: isUnread ? _GoldEdge(_edge, radius) : null,
        child: Row(
          spacing: Space.x12,
          children: [
            Container(
              width: _icon,
              height: _icon,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: kind.color,
                borderRadius: BorderRadius.circular(Radii.chip),
              ),
              child: GameIcon(kind.icon, size: 22, color: GameColors.onFelt),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: TallScript.gap(context, Space.x2),
                children: [
                  Text(
                    title,
                    style: GameType.body(
                      FontSizes.base,
                      weight: isUnread ? GameFonts.black : GameFonts.bold,
                    ).copyWith(color: c.ink),
                  ),
                  if (body case final body?)
                    Text(
                      body,
                      style: GameType.body(
                        FontSizes.label,
                        weight: GameFonts.bold,
                      ).copyWith(color: c.muted),
                    ),
                  // Large text leaves no room for it at the end.
                  if (isLarge) time,
                ],
              ),
            ),
            if (isLarge)
              dot
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: Space.x6,
                children: [time, dot],
              ),
          ],
        ),
      ),
    );
  }
}

/// `inset 3px 0 0 var(--gold)`: gold along the side where a line begins.
class _GoldEdge extends Decoration {
  const _GoldEdge(this.width, this.radius);

  final double width;
  final double radius;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _GoldEdgePainter(width, radius);
}

class _GoldEdgePainter extends BoxPainter {
  _GoldEdgePainter(this.width, this.radius);

  final double width;
  final double radius;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final box = offset & configuration.size!;
    final row = RRect.fromRectAndRadius(box, Radius.circular(radius));
    final isRtl = configuration.textDirection == TextDirection.rtl;
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRRect(row),
        Path()..addRRect(row.shift(Offset(isRtl ? -width : width, 0))),
      ),
      Paint()..color = GameColors.gold,
    );
  }
}
