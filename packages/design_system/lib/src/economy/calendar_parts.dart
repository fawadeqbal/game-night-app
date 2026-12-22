import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

enum CalendarTileState { taken, now, later }

/// `.cday`: one day of the month and what it gives.
class CalendarTile extends StatelessWidget {
  const CalendarTile({
    required this.day,
    required this.picture,
    required this.label,
    required this.spokenLabel,
    required this.state,
    this.rareLabel,
    this.note,
    super.key,
  });

  final String day;
  final Widget picture;
  final String label;

  /// All of it, read out.
  final String spokenLabel;
  final CalendarTileState state;

  /// Only on a day that is rare.
  final String? rareLabel;

  /// Such as that the player has it already.
  final String? note;

  static const double _radius = 16;
  static const double _picture = 38;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isTaken = state == CalendarTileState.taken;
    final isRare = rareLabel != null;
    TextStyle small(double size, Color color) =>
        GameType.body(size, weight: GameFonts.extraBold).copyWith(color: color);
    return Semantics(
      label: spokenLabel,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 104),
        padding: const EdgeInsets.fromLTRB(
          Space.x6,
          Space.x8,
          Space.x6,
          Space.x10,
        ),
        decoration: BoxDecoration(
          color: isTaken ? c.soft : c.card,
          gradient: isRare && !isTaken
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.alphaBlend(
                      GameColors.gold.withValues(alpha: .4),
                      c.card,
                    ),
                    c.card,
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(_radius),
          border: state == CalendarTileState.now
              ? Border.all(color: c.accent, width: 3)
              : isRare
              ? Border.all(color: GameColors.gold, width: 2)
              : Border.all(color: c.line, width: 1.5),
        ),
        child: Column(
          spacing: Space.x3,
          children: [
            Row(
              children: [
                Text(day, style: small(FontSizes.small, c.muted)),
                const Spacer(),
                if (isTaken)
                  GameIcon(GameIcons.resultCheck, size: 16, color: c.accentText)
                else if (rareLabel case final rare?)
                  _Rare(rare),
              ],
            ),
            Opacity(
              opacity: isTaken ? .5 : 1,
              child: SizedBox(
                height: _picture,
                width: double.infinity,
                child: FittedBox(child: picture),
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: small(FontSizes.small, isTaken ? c.muted : c.ink),
            ),
            if (note case final note?)
              Text(
                note,
                textAlign: TextAlign.center,
                style: small(FontSizes.caption, c.muted),
              ),
          ],
        ),
      ),
    );
  }
}

class _Rare extends StatelessWidget {
  const _Rare(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: Space.x4),
    decoration: BoxDecoration(
      color: GameColors.gold,
      borderRadius: BorderRadius.circular(Space.x6),
    ),
    child: Text(
      text,
      textScaler: TextScaler.noScaling,
      style: GameType.body(
        FontSizes.caption,
        weight: GameFonts.black,
      ).copyWith(color: GameColors.goldInk),
    ),
  );
}

/// `.calhero`: today's reward, or how the month goes.
class CalendarHero extends StatelessWidget {
  const CalendarHero({
    required this.title,
    required this.detail,
    this.reward,
    this.action,
    this.isRare = false,
    super.key,
  });

  final String title;
  final String detail;

  /// Such as `RewardChips`, when there is one to take.
  final Widget? reward;

  /// Takes it.
  final Widget? action;

  /// In its own colours.
  final bool isRare;

  static const _rare = [Color(0xFF3D145E), Color(0xFF7A2FB0)];
  static const _rareQuiet = Color(0xFFF3DCFF);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isLarge = isLargeText(context);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.x4,
      children: [
        Text(
          title,
          style: GameType.display(FontSizes.h1)
              .copyWith(color: isRare ? GameColors.onFelt : c.ink),
        ),
        Text(
          detail,
          style: GameType.body(
            FontSizes.body,
            weight: GameFonts.extraBold,
          ).copyWith(color: isRare ? _rareQuiet : c.muted),
        ),
        ?reward,
      ],
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x18,
        vertical: Space.x16,
      ),
      decoration: BoxDecoration(
        color: c.card,
        gradient: isRare ? const LinearGradient(colors: _rare) : null,
        borderRadius: BorderRadius.circular(Radii.card),
        border: action != null
            ? Border.all(
                color: GameColors.gold,
                width: 3,
                strokeAlign: BorderSide.strokeAlignOutside,
              )
            : null,
        boxShadow: Shadows.soft,
      ),
      child: isLarge
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.x12,
              children: [words, ?action],
            )
          : Row(
              spacing: Space.x14,
              children: [
                Expanded(child: words),
                if (action case final action?)
                  SizedBox(width: 116, child: action),
              ],
            ),
    );
  }
}
