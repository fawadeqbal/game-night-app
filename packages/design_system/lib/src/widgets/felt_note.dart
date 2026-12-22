import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.tpnote`: a quiet line on the felt.
class FeltNote extends StatelessWidget {
  const FeltNote(this.text, {super.key});

  final String text;

  static const _ink = Color(0xD9FFFFFF);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: GameType.body(
      FontSizes.label,
      weight: GameFonts.bold,
    ).copyWith(color: _ink),
  );
}

/// `.tlh`: what the cards under it are, on the felt.
class FeltHeading extends StatelessWidget {
  const FeltHeading(
    this.text, {
    this.count,
    this.detail,
    this.icon,
    this.trailing,
    super.key,
  });

  final String text;
  final int? count;

  /// Longer than a [count], such as "2 of 13".
  final String? detail;
  final GameIconData? icon;

  /// Such as a [FeltPill] that leads to more of it.
  final Widget? trailing;

  static const double _size = 19;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail ?? (count == null ? null : '$count');
    final parts = [
      Text(
        text,
        style: GameType.display(
          _size,
          letterSpacing: 0,
        ).copyWith(color: GameColors.onFelt),
      ),
      if (detail != null)
        Text(
          detail,
          style: GameType.body(
            FontSizes.label,
            weight: GameFonts.black,
          ).copyWith(color: FeltNote._ink),
        ),
    ];
    final heading = Semantics(
      header: true,
      // Large words need the line for themselves.
      child: trailing != null && isLargeText(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: parts,
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: Space.x8,
              children: [
                Flexible(child: parts.first),
                ...parts.skip(1),
              ],
            ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: Space.x6),
      child: icon == null && trailing == null
          ? heading
          : Row(
              spacing: Space.x8,
              children: [
                if (icon case final icon?)
                  GameIcon(icon, size: 22, color: GameColors.onFelt),
                Expanded(child: heading),
                ?trailing,
              ],
            ),
    );
  }
}

/// `.acth .pill`: a short word on the felt that doesn't do anything.
class FeltTag extends StatelessWidget {
  const FeltTag(this.text, {super.key});

  final String text;

  static const _fill = Color(0x40000000);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: Space.x12,
      vertical: Space.x4,
    ),
    decoration: BoxDecoration(
      color: _fill,
      borderRadius: BorderRadius.circular(Radii.pill),
    ),
    child: Text(
      text,
      style: GameType.body(
        FontSizes.label,
        weight: GameFonts.black,
      ).copyWith(color: GameColors.onFelt),
    ),
  );
}
