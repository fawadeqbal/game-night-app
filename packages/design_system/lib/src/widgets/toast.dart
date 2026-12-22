import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/form_notes.dart';
import 'package:material_ui/material_ui.dart';

/// The three toast styles.
enum ToastKind { ok, error, info }

/// `.toast`: a pill with a round icon, shown at the top of the screen.
class ToastCard extends StatelessWidget {
  const ToastCard({
    required this.message,
    required this.kind,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String message;
  final ToastKind kind;

  /// `.tundo`: a way to take it back, such as "Undo". Shown when both are set.
  final String? actionLabel;
  final VoidCallback? onAction;

  static const okGreen = Color(0xFF1F9D6B);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final (fill, ink, mark) = switch (kind) {
      ToastKind.ok => (okGreen, GameColors.onFelt, '✓'),
      ToastKind.error => (c.bad, GameColors.onFelt, '!'),
      ToastKind.info => (c.accent, c.accentInk, 'i'),
    };
    final maxWidth = MediaQuery.sizeOf(context).width - 24;
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth),
        padding: const EdgeInsets.fromLTRB(10, 10, 18, 10),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(Radii.pill),
          boxShadow: [cssShadow(0, 8, 20, const Color(0x4D000000))],
        ),
        // `inset 0 0 0 2px var(--bad)`: drawn over the pill, so it takes
        // no room as the web's inset shadow does.
        foregroundDecoration: kind == ToastKind.error
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(Radii.pill),
                border: Shadows.selected(c.bad),
              )
            : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.x10,
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
              child: Text(
                mark,
                style: GameType.body(
                  FontSizes.body,
                  weight: GameFonts.black,
                  height: 1,
                ).copyWith(color: ink),
              ),
            ),
            Flexible(
              child: Text(
                message,
                style: GameType.body(
                  FontSizes.base,
                  weight: GameFonts.extraBold,
                ).copyWith(color: c.ink),
              ),
            ),
            if ((actionLabel, onAction) case (final label?, final onAction?))
              LinkButton(label, onPressed: onAction),
          ],
        ),
      ),
    );
  }
}
