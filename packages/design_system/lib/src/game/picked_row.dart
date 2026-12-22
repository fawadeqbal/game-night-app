import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/glow.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/game/table_card.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.tpk`: the table or game you picked, on a form, in its own colours. A tap
/// opens the page to pick another.
class PickedRow extends StatelessWidget {
  const PickedRow({
    required this.name,
    required this.detail,
    required this.light,
    required this.dark,
    required this.art,
    required this.label,
    this.isGrand = false,
    this.onPressed,
    super.key,
  });

  final String name;

  /// A line under the name; a row with coins for amounts.
  final Widget detail;
  final Color light;
  final Color dark;

  /// Its small picture, 76 px wide.
  final Widget art;

  /// What a screen reader says.
  final String label;

  /// The grandest tables: a gold rim.
  final bool isGrand;

  /// Null when it can't be changed.
  final VoidCallback? onPressed;

  static const double _radius = 18;
  static const double _artWidth = 76;
  static const double _nameSize = 19;
  static const _chevron = GameIconData(stroke: 'M9 5l7 7-7 7', width: 2.8);

  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onTap: onPressed,
    builder: (context, {required pressed}) => AnimatedScale(
      scale: pressed ? .98 : 1,
      duration: Duration.zero,
      child: CustomPaint(
        painter: OutsideShadows(
          radius: _radius,
          shadows: [cssShadow(0, 8, 18, const Color(0x47000000))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_radius),
          child: CustomPaint(
            painter: _RowBackdrop(light, dark),
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(
                Space.x8,
                Space.x10,
                Space.x12,
                Space.x10,
              ),
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_radius),
                border: Border.all(
                  color: isGrand
                      ? TableCard.grandRim
                      : mixOklab(light, TableCard.clear, .5),
                  width: isGrand ? 2 : 1.5,
                ),
              ),
              child: Row(
                spacing: Space.x12,
                children: [
                  SizedBox(width: _artWidth, child: art),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: Space.x3,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GameType.display(_nameSize, letterSpacing: 0)
                              .copyWith(
                                height: 1.15,
                                color: GameColors.onFelt,
                                shadows: const [
                                  Shadow(
                                    offset: Offset(0, 2),
                                    color: Color(0x4D000000),
                                  ),
                                ],
                              ),
                        ),
                        DefaultTextStyle.merge(
                          style: GameType.body(
                            FontSizes.label,
                            weight: GameFonts.extraBold,
                            height: 1.15,
                          ).copyWith(color: const Color(0xE6FFFFFF)),
                          child: detail,
                        ),
                      ],
                    ),
                  ),
                  if (onPressed != null) const _Arrow(),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Arrow extends StatelessWidget {
  const _Arrow();

  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 34,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: const Color(0x1FFFFFFF),
      shape: BoxShape.circle,
      border: Border.all(color: const Color(0x33FFFFFF), width: 1.5),
    ),
    child: const GameIcon(
      PickedRow._chevron,
      size: 17,
      color: GameColors.onFelt,
      flips: true,
    ),
  );
}

class _RowBackdrop extends CustomPainter {
  const _RowBackdrop(this.light, this.dark);

  final Color light;
  final Color dark;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas.drawRect(
      box,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            mixOklab(dark, TableCard.ink, .55),
            mixOklab(dark, TableCard.deep, .28),
          ],
        ).createShader(box),
    );
    paintGlow(
      canvas,
      size,
      center: const Offset(.12, .5),
      radius: const Size(.8, 1.2),
      color: mixOklab(light, TableCard.clear, .38),
      reach: .7,
    );
  }

  @override
  bool shouldRepaint(_RowBackdrop old) =>
      old.light != light || old.dark != dark;
}
