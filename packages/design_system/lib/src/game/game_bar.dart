import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/frame_metrics.dart';
import 'package:gn_design_system/src/game/sideways.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/inset_highlight.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// The game's top bar (`.gs.gf .gbar`): a button on each side of the
/// table's name.
class GameBar extends StatelessWidget {
  const GameBar({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final m = FrameMetrics.of(context);
    // In a narrow place the name takes both lines.
    final isNarrow = FramePanel.isRound(context);
    return SizedBox(
      height: m.bar,
      child: Padding(
        // The buttons' tap boxes reach past what is drawn; the drawn part
        // still lines up with the rows below.
        padding: EdgeInsets.symmetric(
          horizontal: isNarrow
              ? 0
              : m.pad - (HitTarget.button - m.barButton) / 2,
        ),
        child: Row(
          spacing: 8,
          children: [
            ?leading,
            Expanded(
              child: Semantics(
                header: true,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: isNarrow ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: GameType.display(
                        isNarrow ? FontSizes.body : m.titleSize,
                        letterSpacing: 0,
                      ).copyWith(height: 1.15, color: GameColors.onFelt),
                    ),
                    if (subtitle != null && !isNarrow)
                      Opacity(
                        opacity: GameColors.onFeltSoft,
                        child: Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GameType.body(
                            m.subtitleSize,
                            weight: GameFonts.extraBold,
                            height: 1.15,
                          ).copyWith(color: GameColors.onFelt),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// `.gb`: a dark see-through button on the table, square with an icon,
/// or wide with a [label] beside it.
class GameBarButton extends StatelessWidget {
  const GameBarButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.showLabel = false,
    this.inHud = false,
    super.key,
  });

  /// Shown when [showLabel], and always read out.
  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final bool showLabel;

  /// In the bottom bar, where buttons are a little smaller.
  final bool inHud;

  static const fill = Color(0x42000000);
  static const shine = Color(0x1FFFFFFF);

  @override
  Widget build(BuildContext context) {
    final m = FrameMetrics.of(context);
    final s = inHud ? m.hudButton : m.barButton;
    final radius = inHud ? 13.0 : 14.0;
    return Pressable(
      label: label,
      onTap: onPressed,
      // Drawn at the web's size inside a 48 px tap box.
      builder: (context, {required pressed}) => ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: HitTarget.button,
          minHeight: HitTarget.button,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            height: s,
            constraints: BoxConstraints(minWidth: s),
            padding: showLabel
                ? const EdgeInsets.symmetric(horizontal: 14)
                : null,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(radius),
            ),
            // inset 0 1px 0 rgba(255,255,255,.12)
            foregroundDecoration: InsetShine(radius: radius, color: shine),
            child: IconTheme.merge(
              data: IconThemeData(
                color: GameColors.onFelt,
                size: inHud ? 20 : 22,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  ?icon,
                  if (showLabel)
                    Text(
                      label,
                      style: GameType.body(
                        15,
                        weight: GameFonts.extraBold,
                      ).copyWith(color: GameColors.onFelt),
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
