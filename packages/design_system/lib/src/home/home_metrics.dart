import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/big_button.dart';
import 'package:gn_design_system/src/widgets/menu_tiles.dart';
import 'package:material_ui/material_ui.dart';

/// Home fits one screen, so everything on it is sized from the screen (the
/// web's `.home` rules, in `dvh`).
@immutable
final class HomeMetrics {
  const HomeMetrics(this._screen);

  factory HomeMetrics.of(BuildContext context) =>
      HomeMetrics(MediaQuery.sizeOf(context));

  final Size _screen;

  double _tall(double percent, double least, double most) =>
      (_screen.height * percent / 100).clamp(least, most);

  double get gap => _tall(1.3, 6, 12);
  double get sceneGap => _tall(1, 2, 10);

  double get logo {
    final size = [_screen.height * .056, _screen.width * .12];
    return size.reduce((a, b) => a < b ? a : b).clamp(26, 58);
  }

  double get die {
    final size = [_screen.height * .062, _screen.width * .15];
    return size.reduce((a, b) => a < b ? a : b).clamp(28, 66);
  }

  double get diceGap => _tall(2.4, 10, 22);
  double get diceDrop => _tall(1.6, 6, 14);
  double get diceFoot => _tall(1.6, 8, 16);

  double get liveNumber => _tall(2.3, 15, 19);

  BigButtonSize get play => BigButtonSize(
    height: _tall(8.4, 52, 82),
    title: _tall(4.6, 26, 40),
    icon: _tall(4.6, 28, 42),
    padding: const EdgeInsets.symmetric(
      horizontal: Space.x12,
      vertical: Space.x6,
    ),
    gap: Space.x10,
    radius: 18,
  );

  BigButtonSize get button {
    final title = [_screen.width * .047, _screen.height * .029];
    return BigButtonSize(
      height: _tall(6.8, 44, 66),
      title: title.reduce((a, b) => a < b ? a : b).clamp(15, 24),
      icon: _screen.width <= 520 ? 24 : _tall(3.6, 22, 30),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x10,
        vertical: Space.x6,
      ),
      gap: _screen.width <= 520 ? Space.x8 : Space.x10,
      radius: 18,
    );
  }

  MenuTileSize get dock => MenuTileSize(
    height: _tall(6.4, 42, 64),
    icon: _tall(3, 20, 26),
    label: _screen.width <= Breakpoints.xSmall
        ? FontSizes.chip
        : FontSizes.dock,
    padding: EdgeInsets.symmetric(
      horizontal: Space.x4,
      vertical: _tall(1, 5, 10),
    ),
    gap: Space.x3,
    radius: 14,
  );
}
