import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.sus`: one numbered step of setting something up.
class StepCard extends StatelessWidget {
  const StepCard({
    required this.number,
    required this.title,
    required this.children,
    super.key,
  });

  final int number;
  final String title;
  final List<Widget> children;

  static const double _titleSize = 21;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(
        Space.x14,
        Space.x14,
        Space.x14,
        Space.x16,
      ),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(Radii.card),
        boxShadow: [cssShadow(0, 10, 24, const Color(0x40000000))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          Row(
            spacing: Space.x10,
            children: [
              _NumberDisc(number),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: GameType.display(
                      _titleSize,
                      letterSpacing: 0,
                    ).copyWith(color: c.ink, height: 1.5),
                  ),
                ),
              ),
            ],
          ),
          ...children,
        ],
      ),
    );
  }
}

/// `.nrg` and `.rrow`: something that is chosen, with a button to change it.
class ChosenRow extends StatelessWidget {
  const ChosenRow({
    required this.picture,
    required this.title,
    required this.detail,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : isSetting = false;

  /// A small [title] over what is set, as [detail].
  const ChosenRow.setting({
    required this.picture,
    required this.title,
    required this.detail,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : isSetting = true;

  /// A picture or an icon.
  final Widget picture;
  final String title;
  final String detail;
  final bool isSetting;

  /// Without it there is nothing to change.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final side = isSetting ? 36.0 : 52.0;
    final action = switch (actionLabel) {
      null => null,
      final label => _Change(label, onPressed: onAction),
    };
    final isLarge = isLargeText(context);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.x10,
        Space.x8,
        Space.x8,
        Space.x8,
      ),
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(isSetting ? 16 : 18),
      ),
      child: Row(
        spacing: isSetting ? Space.x10 : Space.x12,
        children: [
          if (isSetting || !isLarge)
            Container(
              width: side,
              height: side,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(Space.x2),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(isSetting ? 12 : 14),
              ),
              child: IconTheme.merge(
                data: IconThemeData(color: c.ink, size: 20),
                child: picture,
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: TallScript.gap(context),
              children: [
                Text(
                  title,
                  style: isSetting
                      ? GameType.body(
                          FontSizes.small,
                          weight: GameFonts.extraBold,
                        ).copyWith(color: c.muted)
                      : GameType.body(
                          FontSizes.base,
                          weight: GameFonts.black,
                          height: 1.2,
                        ).copyWith(color: c.ink),
                ),
                if (!isSetting) const SizedBox(height: Space.x2),
                Text(
                  detail,
                  maxLines: isSetting ? null : 2,
                  overflow: isSetting ? null : TextOverflow.ellipsis,
                  style: isSetting
                      ? GameType.body(
                          13.5,
                          weight: GameFonts.black,
                          height: 1.3,
                        ).copyWith(color: c.ink)
                      : GameType.body(
                          FontSizes.dock,
                          weight: GameFonts.bold,
                          height: 1.3,
                        ).copyWith(color: c.muted),
                ),
                if (isLarge) ?action,
              ],
            ),
          ),
          if (!isLarge) ?action,
        ],
      ),
    );
  }
}

class _Change extends StatelessWidget {
  const _Change(this.label, {required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  static const double _height = 38;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Pressable(
      label: label,
      onTap: onPressed,
      // The web's 38 px, inside a 48 px tap box.
      builder: (context, {required pressed}) => Padding(
        padding: const EdgeInsets.symmetric(
          vertical: (HitTarget.button - _height) / 2,
        ),
        child: Container(
          constraints: const BoxConstraints(minHeight: _height),
          padding: const EdgeInsets.symmetric(
            horizontal: Space.x14,
            vertical: Space.x6,
          ),
          decoration: BoxDecoration(
            color: pressed ? c.line : c.accentSoft,
            borderRadius: BorderRadius.circular(Radii.chip),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              style: GameType.body(
                FontSizes.body,
                weight: GameFonts.black,
              ).copyWith(color: c.accentText),
            ),
          ),
        ),
      ),
    );
  }
}

/// `.nrm`: one of a few ways to do something, with a picture and a line.
class ModeTile extends StatelessWidget {
  const ModeTile({
    required this.picture,
    required this.title,
    required this.detail,
    required this.isChosen,
    required this.onPressed,
    this.isLocked = false,
    super.key,
  });

  final Widget picture;
  final String title;
  final String detail;
  final bool isChosen;

  /// Faded, but it still answers a tap with what is missing.
  final bool isLocked;

  /// Null when it can't be chosen.
  final VoidCallback? onPressed;

  static const double _height = 62;
  static const double _picture = 30;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      child: Pressable(
        label: '$title, $detail',
        onTap: onPressed,
        builder: (context, {required pressed}) => Opacity(
          opacity: onPressed == null
              ? .5
              : isLocked || pressed
              ? .8
              : 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: _height),
            padding: const EdgeInsets.symmetric(
              horizontal: Space.x12,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: isChosen ? Color.lerp(c.card, c.accent, .14) : c.soft,
              borderRadius: BorderRadius.circular(18),
            ),
            // A ring on the web, so it takes no room.
            foregroundDecoration: isChosen
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: c.accent, width: Space.x3),
                  )
                : null,
            child: Row(
              spacing: Space.x10,
              children: [
                SizedBox.square(
                  dimension: _picture,
                  child: Center(
                    child: DefaultTextStyle.merge(
                      style: GameType.body(FontSizes.h2, height: 1),
                      child: IconTheme.merge(
                        data: IconThemeData(color: c.ink, size: 22),
                        child: picture,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: TallScript.gap(context, 1),
                    children: [
                      Text(
                        title,
                        style: GameType.body(
                          FontSizes.bodyL,
                          weight: GameFonts.black,
                          height: 1.15,
                        ).copyWith(color: c.ink),
                      ),
                      Text(
                        detail,
                        style: GameType.body(
                          FontSizes.small,
                          weight: GameFonts.bold,
                          height: 1.25,
                        ).copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A gold disc with a number, for the eye only.
class _NumberDisc extends StatelessWidget {
  const _NumberDisc(this.number, {this.size = 28, this.fontSize});

  final int number;
  final double size;
  final double? fontSize;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: GameColors.gold,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$number',
        textScaler: TextScaler.noScaling,
        style: GameType.display(
          fontSize ?? FontSizes.base,
          letterSpacing: 0,
        ).copyWith(color: GameColors.goldInk),
      ),
    ),
  );
}

/// `.ofname`: one of a few numbered things to fill in, such as the players on
/// one phone.
class NumberedRow extends StatelessWidget {
  const NumberedRow({required this.number, required this.child, super.key});

  final int number;
  final Widget child;

  static const double _disc = 36;
  static const double _numberSize = 17;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Space.x10,
    children: [
      _NumberDisc(number, size: _disc, fontSize: _numberSize),
      Expanded(child: child),
    ],
  );
}
