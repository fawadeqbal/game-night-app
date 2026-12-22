import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/die.dart';
import 'package:gn_design_system/src/looks/dice_skin.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.ltable`: what each hand pays, with the one on the table lit.
class PayTable extends StatelessWidget {
  const PayTable({required this.rows, this.lit, super.key});

  /// Each hand and what it pays.
  final List<(String hand, String pays)> rows;

  /// The place in [rows] of the hand on the table.
  final int? lit;

  static const double _radius = 12;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    TextStyle style(double size) =>
        GameType.body(size, weight: GameFonts.extraBold);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: Space.x6,
      runSpacing: Space.x6,
      children: [
        for (final (at, (hand, pays)) in rows.indexed)
          Semantics(
            selected: at == lit,
            child: MergeSemantics(
              child: AnimatedContainer(
                duration: Motion.of(context).fade,
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.x12,
                  vertical: Space.x6,
                ),
                decoration: BoxDecoration(
                  color: at == lit ? GameColors.gold : c.card,
                  borderRadius: BorderRadius.circular(_radius),
                ),
                child: Column(
                  children: [
                    Text(
                      hand,
                      style: style(
                        FontSizes.body,
                      ).copyWith(color: at == lit ? GameColors.goldInk : c.ink),
                    ),
                    Text(
                      pays,
                      textAlign: TextAlign.center,
                      style: style(FontSizes.small).copyWith(
                        color: at == lit ? GameColors.goldInk : c.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// One die on the [LuckyTable].
typedef LuckyDie = ({
  int face,

  /// Which throw [face] is from. A die that was kept doesn't turn again.
  int throwId,
  bool isKept,

  /// Read out.
  String label,
});

/// `.lboard`: three dice on the felt. Those that are tapped stay where they
/// are when the rest is rolled.
class LuckyTable extends StatelessWidget {
  const LuckyTable({
    required this.dice,
    required this.keepLabel,
    required this.keptLabel,
    required this.onPressed,
    this.isRolling = false,
    this.skin = DiceSkin.classic,
    super.key,
  });

  final List<LuckyDie> dice;
  final String keepLabel;
  final String keptLabel;

  /// Null when none can be kept.
  final ValueChanged<int>? onPressed;

  /// Those that aren't kept are in the air.
  final bool isRolling;
  final DiceSkin skin;

  static const double _radius = 28;
  static const double _rim = 10;
  static const double _widest = 520;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _widest),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.x12,
          vertical: Space.x26,
        ),
        decoration: BoxDecoration(
          gradient: RadialGradient(radius: .9, colors: [c.felt2, c.felt]),
          border: Border.all(color: c.rim, width: _rim),
          borderRadius: BorderRadius.circular(_radius),
          boxShadow: Shadows.soft,
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final size = (box.maxWidth * .24).clamp(44.0, 96.0);
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final (at, die) in dice.indexed)
                  _TableDie(
                    die,
                    size: size,
                    skin: skin,
                    isRolling: isRolling && !die.isKept,
                    tag: die.isKept ? keptLabel : keepLabel,
                    onTap: onPressed == null ? null : () => onPressed!(at),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TableDie extends StatelessWidget {
  const _TableDie(
    this.die, {
    required this.size,
    required this.skin,
    required this.isRolling,
    required this.tag,
    required this.onTap,
  });

  final LuckyDie die;
  final double size;
  final DiceSkin skin;
  final bool isRolling;
  final String tag;
  final VoidCallback? onTap;

  static const double _lift = 6;
  static const _tagFill = Color(0x59000000);

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: onTap == null ? null : die.isKept,
    child: Pressable(
      label: die.label,
      onTap: onTap,
      builder: (context, {required pressed}) => Column(
        spacing: Space.x26,
        children: [
          AnimatedSlide(
            duration: Motion.of(context).fade,
            offset: Offset(0, die.isKept ? -_lift / size : 0),
            child: Die(
              value: die.face,
              size: size,
              rolling: isRolling,
              throwId: die.throwId,
              skin: skin,
            ),
          ),
          Visibility.maintain(
            visible: onTap != null,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.x12,
                vertical: Space.x4,
              ),
              decoration: BoxDecoration(
                color: die.isKept ? GameColors.gold : _tagFill,
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
              child: Text(
                tag,
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.3),
                style: GameType.body(FontSizes.label, weight: GameFonts.black)
                    .copyWith(
                      color: die.isKept
                          ? GameColors.goldInk
                          : GameColors.onFelt,
                    ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
