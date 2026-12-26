import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The colours the logo comes in. [red] is the game's own, with its gold moon.
/// In the others the moon and the name's second word take the colour too.
enum LogoColor {
  red(
    dot: Color(0xFFC8283D),
    moon: Color(0xFFFFD35C),
    word: GameColors.gold,
  ),
  orange(dot: Color(0xFFC2500A), moon: Color(0xFFFFB680)),
  green(dot: Color(0xFF23793A), moon: Color(0xFF9BE37F)),
  teal(dot: Color(0xFF0A7A74), moon: Color(0xFF6FE6D6)),
  blue(dot: Color(0xFF1F62C4), moon: Color(0xFF9FCDFF)),
  purple(dot: Color(0xFF7038C0), moon: Color(0xFFD6BCFF)),
  pink(dot: Color(0xFFC22570), moon: Color(0xFFFFB3D6)),
  silver(dot: Color(0xFF5B6678), moon: Color(0xFFDDE4F0));

  const LogoColor({required this.dot, required this.moon, Color? word})
    : word = word ?? moon;

  /// Until the player picks another, and wherever their choice isn't known.
  static const LogoColor standard = red;

  /// The dot in the middle of the die, dark enough for its light face.
  final Color dot;

  /// Behind the die. This and [word] are on the board's felt, so they are light
  /// enough for every board.
  final Color moon;

  /// "Night" in the name.
  final Color word;
}

/// The colour the player chose for the logo, for every logo under it.
class WornLogo extends InheritedWidget {
  const WornLogo({required this.color, required super.child, super.key});

  final LogoColor color;

  static LogoColor of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WornLogo>()?.color ??
      LogoColor.standard;

  @override
  bool updateShouldNotify(WornLogo old) => old.color != color;
}
