import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/rolling_die.dart';
import 'package:material_ui/material_ui.dart';

/// `.sucta`: the panel at the bottom of a screen with its main button. It
/// keeps clear of the phone's gesture bar.
class ActionDock extends StatelessWidget {
  const ActionDock({required this.child, this.note, super.key});

  final Widget child;

  /// A quiet line under the button.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final inset = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Radii.card),
        ),
        boxShadow: [cssShadow(0, -10, 26, const Color(0x47000000))],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          Space.x14,
          Space.x12,
          Space.x14,
          inset > Space.x12 ? inset : Space.x12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x10,
          children: [
            child,
            if (note case final note?)
              Text(
                note,
                textAlign: TextAlign.center,
                style: GameType.body(
                  FontSizes.label,
                  weight: GameFonts.bold,
                ).copyWith(color: c.muted),
              ),
          ],
        ),
      ),
    );
  }
}

/// `.nrgo`: the main button of an [ActionDock], in two lines: what it does,
/// and with what.
class DockButton extends StatelessWidget {
  const DockButton({
    required this.label,
    required this.onPressed,
    this.detail,
    this.detailLabel,
    this.isLocked = false,
    this.busyLabel,
    super.key,
  });

  final String label;
  final Widget? detail;

  /// What a screen reader says for [detail].
  final String? detailLabel;

  /// Grey, but it still answers a tap with what is missing.
  final bool isLocked;

  /// Set while the action runs: the die with these words, and no taps.
  final String? busyLabel;
  final VoidCallback? onPressed;

  static const double _height = 60;
  static const double _labelSize = 21;
  static const _lockedFill = Color(0xFFD8CFC4);
  static const _lockedInk = Color(0xFF3A2A2C);
  static const _lockedEdge = Color(0xFFA8998C);

  @override
  Widget build(BuildContext context) {
    final ink = isLocked ? _lockedInk : GameColors.goldInk;
    final edge = isLocked ? _lockedEdge : GameColors.goldEdge;
    final isBusy = busyLabel != null;
    return Pressable(
      label: busyLabel ?? [label, ?detailLabel].join(', '),
      onTap: isBusy ? null : onPressed,
      builder: (context, {required pressed}) => DisabledLook(
        disabled: onPressed == null || isBusy,
        child: PressShift(
          pressed: pressed,
          depth: Shadows.goldPressDepth,
          child: Container(
            constraints: const BoxConstraints(minHeight: _height),
            padding: const EdgeInsets.symmetric(
              horizontal: Space.x18,
              vertical: Space.x10,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isLocked ? _lockedFill : GameColors.gold,
              borderRadius: BorderRadius.circular(Radii.button),
              boxShadow: [cssShadow(0, pressed ? 2 : 5, 0, edge)],
            ),
            child: DefaultTextStyle.merge(
              textAlign: TextAlign.center,
              style: GameType.display(FontSizes.small)
                  .copyWith(color: ink.withValues(alpha: .85)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: TallScript.gap(context),
                children: [
                  if (isBusy) const RollingDie(size: RollingDie.small),
                  Text(
                    (busyLabel ?? label).toUpperCase(),
                    style: GameType.display(
                      _labelSize,
                      letterSpacing: .03,
                    ).copyWith(color: ink, height: 1.1),
                  ),
                  if (!isBusy) ?detail,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
