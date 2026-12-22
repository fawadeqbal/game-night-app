import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/menu_tiles.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.tabs.gtabs`: tabs on the felt, a few in a row.
class GameTabs<T> extends StatelessWidget {
  const GameTabs({
    required this.tabs,
    required this.value,
    required this.onChanged,
    this.columns = 2,
    super.key,
  });

  final Map<T, String> tabs;
  final T value;
  final ValueChanged<T> onChanged;
  final int columns;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: MenuTile.fill,
      borderRadius: BorderRadius.circular(Radii.button),
    ),
    child: Padding(
      padding: const EdgeInsets.all(Space.x4),
      child: TileGrid(
        columns: columns,
        gap: 0,
        children: [
          for (final MapEntry(:key, value: name) in tabs.entries)
            _Tab(
              name,
              isOn: key == value,
              onTap: () => key == value ? null : onChanged(key),
              height: 42,
              radius: 11,
              size: FontSizes.bodyL,
            ),
        ],
      ),
    ),
  );
}

/// `.pills3`: a few short choices on the felt, side by side.
class FeltPills<T> extends StatelessWidget {
  const FeltPills({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Space.x6,
    children: [
      for (final MapEntry(:key, value: name) in options.entries)
        Expanded(
          child: _Tab(
            name,
            isOn: key == value,
            onTap: () => key == value ? null : onChanged(key),
            height: 38,
            radius: Radii.pill,
            size: FontSizes.body,
            fill: const Color(0x1FFFFFFF),
          ),
        ),
    ],
  );
}

class _Tab extends StatelessWidget {
  const _Tab(
    this.name, {
    required this.isOn,
    required this.onTap,
    required this.height,
    required this.radius,
    required this.size,
    this.fill,
  });

  final String name;
  final bool isOn;
  final VoidCallback onTap;
  final double height;
  final double radius;
  final double size;
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      selected: isOn,
      child: Pressable(
        label: name,
        onTap: onTap,
        builder: (context, {required pressed}) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: HitTarget.button),
          child: Center(
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(minHeight: height),
              padding: const EdgeInsets.symmetric(
                horizontal: Space.x6,
                vertical: Space.x4,
              ),
              decoration: BoxDecoration(
                color: isOn
                    ? c.accent
                    : pressed
                    ? const Color(0x2EFFFFFF)
                    : fill,
                borderRadius: BorderRadius.circular(radius),
              ),
              child: Center(
                heightFactor: 1,
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  style: GameType.body(
                    size,
                    weight: GameFonts.extraBold,
                  ).copyWith(color: isOn ? c.accentInk : GameColors.onFelt),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
