import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.tiles a`: a menu shortcut with an icon over a label.
class MenuTile extends StatelessWidget {
  const MenuTile({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.iconColor,
    this.dock = false,
    this.badge,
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
            borderRadius: BorderRadius.circular(18),
          ),
          child: CustomPaint(
            foregroundPainter: const _TopShine(),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.x6,
                vertical: Space.x14,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: Space.x6,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconTheme.merge(
                        data: IconThemeData(
                          color: iconColor ?? GameColors.onFelt,
                          size: 30,
                        ),
                        child: icon,
                      ),
                      if (badge != null)
                        PositionedDirectional(top: -8, end: -14, child: badge!),
                    ],
                  ),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: GameType.body(
                      FontSizes.body,
                      weight: GameFonts.extraBold,
                    ).copyWith(color: GameColors.onFelt),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// `inset 0 1px 0 rgba(255,255,255,.1)` on an 18 px tile.
class _TopShine extends CustomPainter {
  const _TopShine();

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(18),
    );
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRRect(box),
        Path()..addRRect(box.shift(const Offset(0, 1))),
      ),
      Paint()..color = MenuTile.shine,
    );
  }

  @override
  bool shouldRepaint(_TopShine old) => false;
}

/// `.tiles`: equal columns of [MenuTile]s, 10 px apart (3 in the menu,
/// 4 in the home dock).
class TileGrid extends StatelessWidget {
  const TileGrid({required this.children, this.columns = 3, super.key});

  final List<Widget> children;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.x10,
            children: [
              for (var k = i; k < i + columns; k++)
                Expanded(
                  child: k < children.length ? children[k] : const SizedBox(),
                ),
            ],
          ),
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x10,
      children: rows,
    );
  }
}
