import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';

/// `.emotes button`, `.emoe button`, `.emoph button`: one tap sends what is
/// on it.
class TalkKey extends StatelessWidget {
  const TalkKey.emoji(
    String this.emoji, {
    required this.label,
    required this.onPressed,
    this.isLarge = false,
    super.key,
  }) : isOn = false,
       art = null;

  const TalkKey.words(
    this.label, {
    required this.onPressed,
    this.isOn = false,
    this.isLarge = false,
    super.key,
  }) : emoji = null,
       art = null;

  /// Only the [art], such as a sticker.
  const TalkKey.art(
    Widget this.art, {
    required this.label,
    required this.onPressed,
    super.key,
  }) : emoji = null,
       isOn = false,
       isLarge = false;

  final String? emoji;
  final Widget? art;

  /// Shown on a key with words, and read out on the others.
  final String label;
  final VoidCallback onPressed;

  /// A key that has opened something.
  final bool isOn;

  /// In the sheet of quick emotes, where they have the room.
  final bool isLarge;

  static const double _side = 40;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final emoji = this.emoji;
    final art = this.art;
    final face = art != null
        ? FittedBox(fit: BoxFit.scaleDown, child: art)
        : emoji != null
        ? Text(
            emoji,
            style: GameType.body(isLarge ? FontSizes.h1L : FontSizes.h2)
                .copyWith(height: 1.2),
          )
        : Text(
            label,
            textAlign: TextAlign.center,
            style: GameType.body(
              isLarge ? FontSizes.bodyL : FontSizes.body,
              weight: isLarge ? GameFonts.extraBold : GameFonts.black,
            ).copyWith(color: isOn ? GameColors.goldInk : c.ink, height: 1.3),
          );
    final padding = emoji != null || art != null
        ? EdgeInsets.zero
        : EdgeInsets.symmetric(
            horizontal: isLarge ? Space.x8 : Space.x12,
            vertical: isLarge ? Space.x12 : Space.x2,
          );
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => AnimatedScale(
        scale: pressed ? .92 : 1,
        duration: Motion.of(context).press,
        child: Container(
          constraints: BoxConstraints(
            minWidth: emoji == null ? 0 : (isLarge ? 0 : HitTarget.button),
            minHeight: isLarge ? HitTarget.mainButton : HitTarget.button,
          ),
          alignment: Alignment.center,
          padding: isLarge || art != null
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(
                  horizontal: Space.x3,
                  vertical: (HitTarget.button - _side) / 2,
                ),
          child: art != null
              ? face
              : Container(
                  width: isLarge ? double.infinity : null,
                  constraints: BoxConstraints(
                    minWidth: _side,
                    minHeight: isLarge ? HitTarget.button : _side,
                  ),
                  alignment: isLarge ? Alignment.center : null,
                  padding: padding,
                  decoration: BoxDecoration(
                    color: isOn ? GameColors.gold : c.soft,
                    borderRadius: BorderRadius.circular(isLarge ? 15 : 12),
                  ),
                  child: isLarge ? face : Center(widthFactor: 1, child: face),
                ),
        ),
      ),
    );
  }
}

/// [TalkKey]s side by side, all as wide.
class KeyGrid extends StatelessWidget {
  const KeyGrid({required this.inRow, required this.children, super.key});

  final int inRow;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.x4,
    children: [
      for (var at = 0; at < children.length; at += inRow)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.x8,
            children: [
              for (var n = at; n < at + inRow; n++)
                Expanded(
                  child: n < children.length
                      ? children[n]
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
    ],
  );
}

/// `.stkp`: a pack of stickers under its name. One the player doesn't have
/// is dimmed, with a [lockedNote].
class PackSection extends StatelessWidget {
  const PackSection({
    required this.title,
    required this.child,
    this.lockedNote,
    super.key,
  });

  final String title;
  final String? lockedNote;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final note = lockedNote;
    TextStyle text(double size) =>
        GameType.body(size, weight: GameFonts.black).copyWith(color: c.muted);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: Space.x6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x4,
          children: [
            Text(title, style: text(FontSizes.small)),
            if (note == null)
              child
            else
              Row(
                spacing: Space.x8,
                children: [
                  Opacity(opacity: .85, child: child),
                  Expanded(child: Text(note, style: text(FontSizes.label))),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
