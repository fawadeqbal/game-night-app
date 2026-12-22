import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.ptag`: a few words on the edge of an offer, such as "Best value".
class CornerTag extends StatelessWidget {
  const CornerTag(this.text, {super.key});

  final String text;

  /// Darker than the web's, so the small white words stand out.
  static const _fill = Color(0xFFD42B3F);
  static const _ink = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _fill,
      borderRadius: BorderRadius.circular(Radii.pill),
      boxShadow: const [
        BoxShadow(
          color: Color(0x40000000),
          offset: Offset(0, 2),
          blurRadius: 6,
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: Space.x2),
      child: Text(
        text,
        maxLines: 1,
        style: GameType.body(
          FontSizes.label,
          weight: GameFonts.black,
        ).copyWith(color: _ink),
      ),
    ),
  );
}

/// [child] with a [CornerTag] over its top edge.
class Tagged extends StatelessWidget {
  const Tagged({
    required this.tag,
    required this.child,
    this.alignment = AlignmentDirectional.topCenter,
    super.key,
  });

  /// Null for none.
  final String? tag;
  final AlignmentDirectional alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => tag == null
      ? child
      : Stack(
          clipBehavior: Clip.none,
          fit: StackFit.passthrough,
          children: [
            child,
            PositionedDirectional(
              top: 0,
              start: Space.x4,
              end: Space.x4,
              child: Align(
                alignment: alignment,
                heightFactor: 1,
                // Half of it above the edge, however large the words are.
                child: FractionalTranslation(
                  translation: const Offset(0, -.5),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: CornerTag(tag!),
                  ),
                ),
              ),
            ),
          ],
        );
}
