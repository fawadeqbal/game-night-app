import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/menu/menu_hue.dart';
import 'package:gn_design_system/src/menu/menu_item.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/menu_tiles.dart';
import 'package:material_ui/material_ui.dart';

/// `.mgrp`: a heading over its tiles, all in one colour.
class MenuGroup extends StatelessWidget {
  const MenuGroup({
    required this.title,
    required this.hue,
    required this.items,
    super.key,
  });

  final String title;
  final MenuHue hue;
  final List<MenuItem> items;

  /// Four across, and fewer when large text needs the room.
  static int _columns(BuildContext context) =>
      switch (MediaQuery.textScalerOf(context).scale(1)) {
        <= 1.1 => 4,
        <= 1.5 => 3,
        _ => 2,
      };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Heading(title, hue),
      const SizedBox(height: 9),
      TileGrid(
        columns: _columns(context),
        gap: MenuItem.isCompact(context) ? Space.x6 : 9,
        children: items,
      ),
    ],
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, this.hue);

  final String title;
  final MenuHue hue;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: Space.x2),
      child: Row(
        spacing: Space.x8,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [hue.from(c), hue.to(c)]),
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: const SizedBox(width: 14, height: 6),
          ),
          Semantics(
            header: true,
            child: Text(
              title.toUpperCase(),
              semanticsLabel: title,
              style: GameType.body(
                FontSizes.dock,
                weight: GameFonts.black,
                height: 1.05,
              ).copyWith(color: c.muted, letterSpacing: FontSizes.dock * .1),
            ),
          ),
          Expanded(
            child: SizedBox(height: 1, child: ColoredBox(color: c.line)),
          ),
        ],
      ),
    );
  }
}
