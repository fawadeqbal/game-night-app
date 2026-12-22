import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

void _nothing() {}

/// The menu's parts on its own sheet.
Widget menuUseCase(BuildContext context) => Padding(
  padding: const EdgeInsets.all(Space.x12),
  child: GameSheet(
    isMenu: true,
    title: 'Menu',
    child: Column(
      spacing: Space.x16,
      children: [
        const MenuPlayer(
          name: 'Ali',
          label: 'Ali, Lv 24',
          levelLabel: 'Lv 24',
          progress: .5,
          coins: 12450,
          gems: 36,
          onPressed: _nothing,
        ),
        for (final hue in MenuHue.values)
          MenuGroup(
            title: hue.name,
            hue: hue,
            items: [
              MenuItem(
                icon: GameIcons.play,
                label: 'Play',
                hue: hue,
                onPressed: _nothing,
              ),
              MenuItem(
                icon: GameIcons.bell,
                label: 'Inbox',
                hue: hue,
                count: 3,
                onPressed: _nothing,
              ),
              MenuItem(
                icon: GameIcons.ecoicCart,
                label: 'Shop',
                hue: hue,
                hasNews: true,
                onPressed: _nothing,
              ),
              MenuItem(
                icon: GameIcons.medal,
                label: 'Ranked',
                hue: hue,
                isLocked: true,
                onPressed: _nothing,
              ),
            ],
          ),
        const Row(
          spacing: Space.x8,
          children: [
            Expanded(
              child: MenuSwitch(
                icon: GameIcons.menuMoon,
                label: 'Light mode',
                isOn: true,
                onPressed: _nothing,
              ),
            ),
            Expanded(
              child: MenuSwitch(
                icon: GameIcons.spkoff,
                label: 'Sound off',
                isOn: false,
                onPressed: _nothing,
              ),
            ),
          ],
        ),
      ],
    ),
  ),
);
