import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/chips.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:gn_design_system/src/widgets/inset_highlight.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// Home's `.top`: who is playing, what they have, and the menu.
class HomeTopRow extends StatelessWidget {
  const HomeTopRow({
    required this.player,
    required this.menu,
    this.wallet,
    super.key,
  });

  final Widget player;
  final Widget? wallet;
  final Widget menu;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isPhone = width <= Breakpoints.compact;
    final side = isPhone
        ? Space.x12
        : (width * .04).clamp(Space.x16, double.infinity);
    return SafeArea(
      bottom: false,
      minimum: EdgeInsets.symmetric(horizontal: side),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.x12),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: player,
              ),
            ),
            SizedBox(width: isPhone ? Space.x8 : Space.x12),
            if (wallet != null) ...[
              wallet!,
              SizedBox(width: isPhone ? Space.x6 : Space.x8),
            ],
            menu,
          ],
        ),
      ),
    );
  }
}

/// `.pchip`: the player's face, name, level and how far to the next.
class PlayerChip extends StatelessWidget {
  const PlayerChip({
    required this.name,
    required this.onPressed,
    this.levelLabel,
    this.progress = 0,
    this.image,
    super.key,
  });

  final String name;

  /// Such as "Lv 24". Null until it is known.
  final String? levelLabel;

  /// Into the level, 0 to 1.
  final double progress;
  final ImageProvider? image;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isPhone = width <= Breakpoints.compact;
    final isTiny = width <= Breakpoints.tiny;
    return Pressable(
      label: levelLabel == null ? name : '$name, $levelLabel',
      onTap: onPressed,
      builder: (context, {required pressed}) => Container(
        constraints: isTiny ? null : const BoxConstraints(maxWidth: 260),
        padding: isTiny
            ? const EdgeInsets.all(Space.x4)
            : EdgeInsetsDirectional.fromSTEB(
                Space.x4,
                Space.x4,
                isPhone ? Space.x8 : Space.x12,
                Space.x4,
              ),
        decoration: BoxDecoration(
          color: c.shade.withValues(alpha: pressed ? .7 : .46),
          borderRadius: BorderRadius.circular(Radii.pill),
        ),
        foregroundDecoration: const InsetShine(
          radius: Radii.pill,
          color: Color(0x1AFFFFFF),
        ),
        child: Row(
          mainAxisSize: isTiny ? MainAxisSize.min : MainAxisSize.max,
          spacing: Space.x8,
          children: [
            GameAvatar(
              name: name,
              color: GameAvatar.colors.first,
              size: isPhone ? 34 : 38,
              fontSize: FontSizes.title,
              ring: const AvatarRing(GameColors.gold, 2.5),
              image: image,
            ),
            if (!isTiny)
              Expanded(
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: _details(isPhone: isPhone),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _details({required bool isPhone}) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Space.x3,
    children: [
      Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GameType.body(
          isPhone ? FontSizes.body : FontSizes.bodyL,
          weight: GameFonts.bold,
          height: 1.1,
        ).copyWith(color: GameColors.onFelt),
      ),
      if (levelLabel case final level?)
        Row(
          spacing: Space.x6,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.x6,
                vertical: Space.x2,
              ),
              decoration: BoxDecoration(
                color: GameColors.gold,
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
              child: Text(
                level,
                style: GameType.body(
                  FontSizes.chip,
                  weight: GameFonts.black,
                  height: 1,
                ).copyWith(color: GameColors.goldInk),
              ),
            ),
            Expanded(
              child: XpBar(
                progress: progress,
                height: 5,
                maxWidth: double.infinity,
              ),
            ),
          ],
        ),
    ],
  );
}

/// `.tbtn.wal`: coins and gems, the way to the wallet.
class WalletButton extends StatelessWidget {
  const WalletButton({
    required this.coins,
    required this.gems,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final int coins;
  final int gems;

  /// Read out, with the whole amounts.
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isPhone = width <= Breakpoints.compact;
    Widget amount(Widget icon, int value) => Padding(
      padding: EdgeInsets.symmetric(horizontal: isPhone ? Space.x2 : Space.x4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x3,
        children: [
          icon,
          Text(
            formatShort(value),
            style: GameType.display(
              isPhone ? FontSizes.body : FontSizes.base,
              letterSpacing: 0,
            ).copyWith(color: GameColors.onFelt),
          ),
        ],
      ),
    );
    return _TopButton(
      label: label,
      onPressed: onPressed,
      depth: .55,
      padding: Space.x6,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.x4,
          children: [
            amount(const CoinIcon(size: 17), coins),
            if (width > Breakpoints.tiny) amount(const GemIcon(size: 17), gems),
          ],
        ),
      ),
    );
  }
}

/// `.tbtn.mnu`: opens the menu. The dot says something in it waits.
class MenuButton extends StatelessWidget {
  const MenuButton({
    required this.label,
    required this.onPressed,
    this.hasNews = false,
    super.key,
  });

  final String label;
  final bool hasNews;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      _TopButton(
        label: label,
        onPressed: onPressed,
        depth: .4,
        padding: Space.x10,
        child: const CustomPaint(
          size: Size.square(20),
          painter: _BarsPainter(),
        ),
      ),
      if (hasNews)
        const PositionedDirectional(
          top: Space.x4,
          end: Space.x4,
          child: IgnorePointer(child: RedDot()),
        ),
    ],
  );
}

class _TopButton extends StatelessWidget {
  const _TopButton({
    required this.label,
    required this.onPressed,
    required this.depth,
    required this.padding,
    required this.child,
  });

  final String label;
  final VoidCallback onPressed;

  /// How dark it is on the felt.
  final double depth;
  final double padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isPhone = MediaQuery.sizeOf(context).width <= Breakpoints.compact;
    final side = isPhone ? 42.0 : 44.0;
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => Container(
        constraints: BoxConstraints(minWidth: side, minHeight: side),
        padding: EdgeInsets.symmetric(horizontal: padding),
        decoration: BoxDecoration(
          color: GameColors.of(context).shade
              .withValues(alpha: pressed ? depth + .2 : depth),
          borderRadius: BorderRadius.circular(Radii.button),
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: child),
      ),
    );
  }
}

/// The three lines of the menu.
class _BarsPainter extends CustomPainter {
  const _BarsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final line = Paint()
      ..color = GameColors.onFelt
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (final y in const [7.0, 12.0, 17.0]) {
      canvas.drawLine(Offset(4, y), Offset(20, y), line);
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => false;
}
