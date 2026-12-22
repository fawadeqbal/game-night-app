import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/big_button.dart';
import 'package:gn_design_system/src/widgets/chips.dart';
import 'package:gn_design_system/src/widgets/inset_highlight.dart';
import 'package:gn_design_system/src/widgets/long_column.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// How big a [MenuTile] is.
@immutable
final class MenuTileSize {
  const MenuTileSize({
    this.height = 0,
    this.icon = 30,
    this.label = FontSizes.body,
    this.padding = const EdgeInsets.symmetric(
      horizontal: Space.x6,
      vertical: Space.x14,
    ),
    this.gap = Space.x6,
    this.radius = 18,
  });

  /// At least.
  final double height;
  final double icon;
  final double label;
  final EdgeInsets padding;
  final double gap;
  final double radius;
}

/// `.tiles a`: a menu shortcut with an icon over a label.
class MenuTile extends StatelessWidget {
  const MenuTile({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.iconColor,
    this.dock = false,
    this.badge,
    this.size = const MenuTileSize(),
    this.isLocked = false,
    super.key,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;

  /// Tints the icon (the shop is gold on the web); white when null.
  final Color? iconColor;

  /// The home dock's darker, board-tinted tile.
  final bool dock;

  /// A [CountBadge] or [RedDot], pinned top right of the icon.
  final Widget? badge;
  final MenuTileSize size;

  /// Shows a small lock: it opens once the player has an account.
  final bool isLocked;

  static const fill = Color(0x38000000);
  static const shine = Color(0x1AFFFFFF);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) {
        final base = dock ? c.shade.withValues(alpha: .4) : fill;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: pressed && !dock ? const Color(0x52000000) : base,
            borderRadius: BorderRadius.circular(size.radius),
          ),
          child: CustomPaint(
            foregroundPainter: InsetHighlight(
              radius: size.radius,
              color: shine,
              depth: 1,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: size.height,
                    minWidth: double.infinity,
                  ),
                  child: Padding(
                    padding: size.padding,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: size.gap,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            IconTheme.merge(
                              data: IconThemeData(
                                color: iconColor ?? GameColors.onFelt,
                                size: size.icon,
                              ),
                              child: icon,
                            ),
                            if (badge != null && !dock)
                              PositionedDirectional(
                                top: -8,
                                end: -14,
                                child: badge!,
                              ),
                          ],
                        ),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: GameType.body(
                            size.label,
                            weight: GameFonts.extraBold,
                          ).copyWith(color: GameColors.onFelt),
                        ),
                      ],
                    ),
                  ),
                ),
                if (badge case final badge? when dock) _dockBadge(badge),
                if (isLocked)
                  const PositionedDirectional(
                    top: Space.x4,
                    end: Space.x6,
                    child: LockMark(color: GameColors.onFelt, size: 13),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Over the icon's corner, measured from the middle of the tile as on the
  /// web.
  Widget _dockBadge(Widget badge) {
    final (top, reach) = badge is RedDot ? (5.0, 22.0) : (3.0, 26.0);
    return Positioned(
      top: top,
      left: 0,
      right: 0,
      child: Center(
        child: SizedBox(
          width: reach * 2,
          child: Align(
            alignment: AlignmentDirectional.topEnd,
            child: UnconstrainedBox(child: badge),
          ),
        ),
      ),
    );
  }
}

/// `.tiles`: equal columns of [MenuTile]s, 10 px apart (3 in the menu,
/// 4 in the home dock).
class TileGrid extends StatelessWidget {
  const TileGrid({
    required this.children,
    this.columns = 3,
    this.gap = Space.x10,
    this.isLong = false,
    super.key,
  });

  final List<Widget> children;
  final int columns;
  final double gap;

  /// Begins with a screenful, and makes the rest on the way down.
  final bool isLong;

  static const _screenful = 4;

  int get _rows => (children.length / columns).ceil();

  @override
  Widget build(BuildContext context) => LongColumn(
    count: _rows,
    step: isLong ? _screenful : math.max(1, _rows),
    spacing: gap,
    builder: (context, row) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [
          for (var k = row * columns; k < (row + 1) * columns; k++)
            Expanded(
              child: k < children.length ? children[k] : const SizedBox(),
            ),
        ],
      ),
    ),
  );
}
