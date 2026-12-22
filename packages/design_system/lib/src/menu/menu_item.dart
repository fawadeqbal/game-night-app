import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/menu/menu_hue.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/big_button.dart';
import 'package:gn_design_system/src/widgets/count_badge.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.mi`: a place in the game, as a glossy icon over its name.
class MenuItem extends StatelessWidget {
  const MenuItem({
    required this.icon,
    required this.label,
    required this.hue,
    required this.onPressed,
    this.count = 0,
    this.hasNews = false,
    this.isLocked = false,
    super.key,
  });

  final GameIconData icon;
  final String label;
  final MenuHue hue;
  final VoidCallback onPressed;

  /// How many things wait there.
  final int count;

  /// A dot, when something waits that has no number.
  final bool hasNews;

  /// Opens once the player has an account.
  final bool isLocked;

  /// Smaller tiles on the narrowest phones.
  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width <= 370;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final (from, to) = (hue.from(c), hue.to(c));
    final edge = mixOklab(to, c.line, .22);
    final compact = isCompact(context);
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => PressShift(
        pressed: pressed,
        depth: 2,
        child: Opacity(
          // .6 on the web, where the name is too faint to read.
          opacity: isLocked ? .7 : 1,
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                constraints: BoxConstraints(minHeight: compact ? 84 : 92),
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      mixOklab(from, c.card, .12),
                      mixOklab(to, c.card, .07),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(compact ? 15 : 18),
                  border: Border.all(color: mixOklab(to, c.line, .2)),
                  boxShadow: [cssShadow(0, pressed ? 1 : 3, 0, edge)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: Space.x6,
                  children: [
                    _GlossyIcon(
                      icon,
                      from: from,
                      to: to,
                      isFaded: isLocked,
                      isCompact: compact,
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        softWrap: false,
                        style: GameType.body(
                          compact ? FontSizes.caption : FontSizes.small,
                          weight: GameFonts.extraBold,
                          height: 1.15,
                        ).copyWith(color: c.ink, letterSpacing: -.12),
                      ),
                    ),
                  ],
                ),
              ),
              if (isLocked)
                PositionedDirectional(
                  top: 6,
                  end: 8,
                  child: LockMark(color: c.ink),
                )
              else if (count > 0)
                PositionedDirectional(
                  top: Space.x4,
                  end: Space.x4,
                  child: CountBadge.alert(count: count),
                )
              else if (hasNews)
                const PositionedDirectional(top: 7, end: 8, child: _News()),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.mi.can::after`.
class _News extends StatelessWidget {
  const _News();

  @override
  Widget build(BuildContext context) => Container(
    width: 11,
    height: 11,
    decoration: BoxDecoration(
      color: CountBadge.alertFill,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(color: GameColors.of(context).card, spreadRadius: 2.5),
      ],
    ),
  );
}

/// `.mic`: a white icon on a shiny tile.
class _GlossyIcon extends StatelessWidget {
  const _GlossyIcon(
    this.icon, {
    required this.from,
    required this.to,
    required this.isFaded,
    required this.isCompact,
  });

  final GameIconData icon;
  final Color from;
  final Color to;
  final bool isFaded;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final tile = CustomPaint(
      painter: _GlossPainter(from, to, radius: isCompact ? 13 : 15),
      child: SizedBox.square(
        dimension: isCompact ? 40 : 48,
        child: Center(
          child: GameIcon(
            icon,
            size: isCompact ? 21 : 24,
            color: GameColors.onFelt,
          ),
        ),
      ),
    );
    return isFaded
        ? ColorFiltered(
            colorFilter: ColorFilter.matrix(DisabledLook.saturate(.45)),
            child: tile,
          )
        : tile;
  }
}

class _GlossPainter extends CustomPainter {
  const _GlossPainter(this.from, this.to, {required this.radius});

  final Color from;
  final Color to;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    void band(double dy, Color color) => canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRRect(shape),
        Path()..addRRect(shape.shift(Offset(0, dy))),
      ),
      Paint()..color = color,
    );

    canvas
      ..drawRRect(
        shape.shift(const Offset(0, 3)),
        Paint()
          ..color = to.withValues(alpha: .4)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, cssBlurSigma(8)),
      )
      ..drawRRect(
        shape,
        Paint()
          ..shader = LinearGradient(
            begin: const Alignment(-.34, -.94),
            end: const Alignment(.34, .94),
            colors: [from, to],
          ).createShader(rect),
      );
    band(2, const Color(0x59FFFFFF));
    band(-3, const Color(0x29000000));

    // `.mic::before`: light on the upper half.
    final gloss = Rect.fromLTRB(
      size.width * .08,
      3,
      size.width * .92,
      3 + size.height * .45,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        gloss,
        topLeft: const Radius.circular(12),
        topRight: const Radius.circular(12),
        bottomLeft: Radius.elliptical(gloss.width * .4, gloss.height * .4),
        bottomRight: Radius.elliptical(gloss.width * .4, gloss.height * .4),
      ),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x57FFFFFF), Color(0x00FFFFFF)],
        ).createShader(gloss),
    );
  }

  @override
  bool shouldRepaint(_GlossPainter old) =>
      old.from != from || old.to != to || old.radius != radius;
}
