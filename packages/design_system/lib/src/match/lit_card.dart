import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/table_card.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// The two colours of a step around a match.
typedef StepColors = ({Color light, Color dark});

/// `.mm` and `.gscard`: a card in the colours of a table, lit from above. All
/// the steps before and after a match are drawn on one.
class LitCard extends StatelessWidget {
  const LitCard({
    required this.colors,
    required this.child,
    this.isGrand = false,
    super.key,
  });

  final StepColors colors;
  final Widget child;

  /// The grandest tables: a gold rim.
  final bool isGrand;

  static const double maxWidth = 440;
  static const double _radius = 26;
  static const _light = Color(0x14FFFFFF);
  static const _unlit = Color(0x00FFFFFF);
  static const _rim = Color(0x24FFFFFF);

  /// Ranked without a table, a game among friends, and a tournament.
  static const StepColors ranked = (
    light: Color(0xFF7B5CFF),
    dark: Color(0xFF2A1A6E),
  );
  static const StepColors friendly = (
    light: Color(0xFF4F8F6B),
    dark: Color(0xFF1F3F30),
  );

  /// [color], as much darker as the small white words on it need to stand out.
  static Color _readable(Color color) {
    var shade = color;
    while (Color.alphaBlend(_light, shade).computeLuminance() > _mostLight) {
      shade = Color.lerp(shade, const Color(0xFF000000), .04)!;
    }
    return shade;
  }

  /// White stands out 4.5 to 1 against anything darker than this.
  static const double _mostLight = 1.05 / 4.5 - .05;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: maxWidth),
    child: Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        gradient: LinearGradient(
          begin: const Alignment(-.26, -1),
          end: const Alignment(.26, 1),
          colors: [_readable(colors.light), colors.dark],
        ),
        boxShadow: [cssShadow(0, 14, 30, const Color(0x4D000000))],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(
          color: isGrand ? TableCard.grandRim : _rim,
          width: 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -1),
            radius: 1.1,
            colors: [_light, _unlit],
            stops: [0, .6],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.x14,
            Space.x18,
            Space.x14,
            Space.x16,
          ),
          child: DefaultTextStyle.merge(
            textAlign: TextAlign.center,
            style: GameType.body(
              FontSizes.label,
              weight: GameFonts.extraBold,
            ).copyWith(color: GameColors.onFelt),
            child: child,
          ),
        ),
      ),
    ),
  );
}

/// The large words on a [LitCard].
class LitTitle extends StatelessWidget {
  const LitTitle(this.text, {this.isGold = false, super.key});

  final String text;

  /// The news of the step, bigger: "Get ready!".
  final bool isGold;

  static const gold = Color(0xFFFFE08A);

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: GameType.display(isGold ? 38 : 28).copyWith(
      height: 1.05,
      color: isGold ? gold : GameColors.onFelt,
      shadows: [cssTextShadow(3, 0, const Color(0x40000000))],
    ),
  );
}

/// A dark well on a [LitCard], with a thin ring.
class LitWell extends StatelessWidget {
  const LitWell({
    required this.child,
    this.isGold = false,
    this.padding = const EdgeInsets.fromLTRB(8, 14, 8, 12),
    super.key,
  });

  final Widget child;
  final bool isGold;
  final EdgeInsets padding;

  static const _fill = Color(0x42000000);
  static const _ring = Color(0x1FFFFFFF);
  static const _goldRing = Color(0x8CFFC94D);

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: _fill,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: isGold ? _goldRing : _ring, width: 2),
    ),
    child: child,
  );
}
