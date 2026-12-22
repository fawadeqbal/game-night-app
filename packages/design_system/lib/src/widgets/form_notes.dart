import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.err` and `.ok`: how something in a form went. Read out at once.
class Notice extends StatelessWidget {
  const Notice(this.text, {this.isError = true, super.key});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: Space.x14),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.x14,
          vertical: Space.x10,
        ),
        decoration: BoxDecoration(
          color: isError
              ? c.bad.withValues(alpha: .12)
              : c.accent.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(Radii.chip),
        ),
        child: Text(
          text,
          style: GameType.body(
            FontSizes.base,
            weight: GameFonts.bold,
          ).copyWith(color: isError ? c.bad : c.accentText),
        ),
      ),
    );
  }
}

/// `.orl`: a word between two lines.
class OrLine extends StatelessWidget {
  const OrLine(this.word, {super.key});

  final String word;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final line = Expanded(child: Container(height: 1, color: c.line));
    return Padding(
      padding: const EdgeInsets.only(top: Space.x14, bottom: Space.x10),
      child: Row(
        spacing: Space.x10,
        children: [
          line,
          Text(
            word,
            style: GameType.body(
              FontSizes.label,
              weight: GameFonts.extraBold,
            ).copyWith(color: c.muted),
          ),
          line,
        ],
      ),
    );
  }
}

/// `.link`: a quiet button that looks like a link.
class LinkButton extends StatelessWidget {
  const LinkButton(
    this.label, {
    required this.onPressed,
    this.isSmall = false,
    this.leading,
    super.key,
  });

  /// Before the label, such as a ring that empties.
  final Widget? leading;

  /// A plain link in a line of small text (`.small a`).
  final bool isSmall;

  final String label;

  /// Null while it can't be used.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => Opacity(
        opacity: onPressed == null || pressed ? .7 : 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: HitTarget.button),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isSmall ? 0 : Space.x4,
              vertical: Space.x6,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: Space.x8,
                children: [
                  ?leading,
                  Flexible(
                    child: Text(
                      label,
                      style:
                          GameType.body(
                            isSmall ? FontSizes.body : FontSizes.base,
                            weight: isSmall
                                ? GameFonts.medium
                                : GameFonts.extraBold,
                          ).copyWith(
                            color: isSmall ? c.ink : c.muted,
                            decoration: onPressed == null
                                ? null
                                : TextDecoration.underline,
                            decorationColor: isSmall ? c.ink : c.muted,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `.small.muted`: a quiet line under something.
class SmallNote extends StatelessWidget {
  const SmallNote(this.text, {this.textAlign, super.key});

  final String text;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: textAlign,
    style: GameType.body(FontSizes.body)
        .copyWith(color: GameColors.of(context).muted),
  );
}

/// `.pubtag` and `.stnote`: something that is so, with an icon in front.
class IconNote extends StatelessWidget {
  const IconNote({required this.text, this.icon, super.key});

  final Widget? icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.x8,
      children: [
        if (icon case final icon?)
          ExcludeSemantics(
            child: IconTheme.merge(
              data: IconThemeData(color: c.ink, size: 18),
              child: icon,
            ),
          ),
        Expanded(
          child: Text(
            text,
            style: GameType.body(
              FontSizes.body,
              weight: GameFonts.extraBold,
              height: 1.45,
            ).copyWith(color: c.ink),
          ),
        ),
      ],
    );
  }
}
