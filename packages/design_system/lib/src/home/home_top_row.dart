import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/home/player_chip.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/count_badge.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

const double _reach = PlayerChip.reach;

/// Home's `.top`: who is playing, what they have, and the menu.
class HomeTopRow extends StatelessWidget {
  const HomeTopRow({
    required this.player,
    required this.menu,
    this.wallet,
    this.bell,
    super.key,
  });

  final Widget player;
  final Widget? wallet;
  final Widget? bell;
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
      minimum: EdgeInsets.symmetric(horizontal: side - _reach),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.x12 - _reach),
        child: Row(
          children: [
            const SizedBox(width: _reach),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: player,
              ),
            ),
            SizedBox(width: isPhone ? Space.x8 : Space.x12),
            if (wallet != null) ...[
              wallet!,
              SizedBox(width: (isPhone ? Space.x6 : Space.x8) - _reach),
            ],
            if (bell != null) ...[
              bell!,
              SizedBox(width: (isPhone ? Space.x6 : Space.x8) - 2 * _reach),
            ],
            menu,
          ],
        ),
      ),
    );
  }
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

/// `.tbtn.bell`: the way to the inbox, with how many lines are unread.
class BellButton extends StatelessWidget {
  const BellButton({
    required this.label,
    required this.count,
    required this.onPressed,
    super.key,
  });

  /// Read out, with the count.
  final String label;
  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      _TopButton(
        label: label,
        onPressed: onPressed,
        depth: .4,
        padding: Space.x10,
        sideReach: _reach,
        child: const GameIcon(
          GameIcons.bell,
          size: 22,
          color: GameColors.onFelt,
        ),
      ),
      if (count > 0)
        PositionedDirectional(
          top: _reach + 2,
          end: 2,
          child: IgnorePointer(
            child: ExcludeSemantics(child: CountBadge.bell(count: count)),
          ),
        ),
    ],
  );
}

/// `.tbtn.mnu`: opens the menu, with how many things in it wait.
class MenuButton extends StatelessWidget {
  const MenuButton({
    required this.label,
    required this.onPressed,
    this.count = 0,
    super.key,
  });

  /// Read out, with the count.
  final String label;
  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      _TopButton(
        label: label,
        onPressed: onPressed,
        depth: .4,
        padding: Space.x10,
        sideReach: _reach,
        child: const CustomPaint(
          size: Size.square(20),
          painter: _BarsPainter(),
        ),
      ),
      if (count > 0)
        PositionedDirectional(
          top: _reach + 2,
          end: 2,
          child: IgnorePointer(
            child: ExcludeSemantics(child: CountBadge.bell(count: count)),
          ),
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
    this.sideReach = 0,
  });

  final String label;
  final VoidCallback onPressed;

  /// How dark it is on the felt.
  final double depth;
  final double padding;

  /// For one that is narrow too.
  final double sideReach;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isPhone = MediaQuery.sizeOf(context).width <= Breakpoints.compact;
    final side = isPhone ? 42.0 : 44.0;
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => Container(
        margin: EdgeInsets.symmetric(vertical: _reach, horizontal: sideReach),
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
