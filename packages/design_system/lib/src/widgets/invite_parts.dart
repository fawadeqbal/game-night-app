import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.codebig`: a room's code, big enough to read across the table. A tap
/// copies it.
class BigCode extends StatelessWidget {
  const BigCode(this.code, {required this.label, this.onTap, super.key});

  final String code;

  /// Read out: the letters one by one.
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final size = (MediaQuery.sizeOf(context).width * .13).clamp(40.0, 60.0);
    return Pressable(
      label: label,
      onTap: onTap,
      builder: (context, {required pressed}) => Padding(
        padding: const EdgeInsets.only(top: Space.x6, bottom: Space.x12),
        // It never breaks into two lines, whatever the text size.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            code,
            maxLines: 1,
            textDirection: TextDirection.ltr,
            style: GameType.display(
              size,
              letterSpacing: .1,
            ).copyWith(color: pressed ? c.muted : c.ink, height: 1),
          ),
        ),
      ),
    );
  }
}

/// `.invite .in`: a link in a box. A tap copies it.
class LinkBox extends StatelessWidget {
  const LinkBox(
    this.link, {
    required this.label,
    required this.actionLabel,
    this.onTap,
    super.key,
  });

  final String link;

  /// Read out.
  final String label;

  /// At the end of the box, such as "Copy".
  final String actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    // The same for every link, so the part that matters fits.
    final shown = link.replaceFirst('https://', '');
    return Pressable(
      label: label,
      onTap: onTap,
      builder: (context, {required pressed}) => Container(
        constraints: const BoxConstraints(minHeight: HitTarget.input),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.x14,
          vertical: Space.x10,
        ),
        alignment: AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: pressed ? c.soft : null,
          borderRadius: BorderRadius.circular(Radii.input),
          border: Border.all(color: c.line, width: 2),
        ),
        child: Row(
          spacing: Space.x10,
          children: [
            Expanded(
              // The code is at the end, so all of it has to fit.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  shown.endsWith('/')
                      ? shown.substring(0, shown.length - 1)
                      : shown,
                  maxLines: 1,
                  textDirection: TextDirection.ltr,
                  style: GameType.body(
                    FontSizes.base,
                    weight: GameFonts.bold,
                  ).copyWith(color: c.muted),
                ),
              ),
            ),
            Text(
              actionLabel,
              style: GameType.body(
                FontSizes.base,
                weight: GameFonts.black,
              ).copyWith(color: c.accentText),
            ),
          ],
        ),
      ),
    );
  }
}
