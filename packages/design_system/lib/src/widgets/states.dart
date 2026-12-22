import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/game_button.dart';
import 'package:material_ui/material_ui.dart';

/// `.state`: what a card shows instead of its content when there is
/// nothing yet, something failed or the phone is offline. Every screen
/// uses this one panel.
class StatePanel extends StatelessWidget {
  const StatePanel({
    required this.icon,
    required this.message,
    this.isError = false,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final Widget icon;

  /// What happened, and what to do about it.
  final String message;

  /// Shows [message] in the error colour, and reads it out at once.
  final bool isError;

  /// The way out, such as "Try again". Shown when both are set.
  final String? actionLabel;
  final VoidCallback? onAction;

  static const double iconSize = 34;
  static const double maxTextWidth = 300;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final label = actionLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: Space.x10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x6,
        children: [
          ExcludeSemantics(
            child: IconTheme.merge(
              data: IconThemeData(color: c.muted, size: iconSize),
              child: icon,
            ),
          ),
          Semantics(
            liveRegion: isError,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxTextWidth),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: GameType.body(
                  FontSizes.base,
                  weight: GameFonts.bold,
                ).copyWith(color: isError ? c.bad : c.muted),
              ),
            ),
          ),
          if (label != null && onAction != null)
            Padding(
              padding: const EdgeInsets.only(top: Space.x4),
              child: GameButton(
                label: label,
                onPressed: onAction,
                compact: true,
              ),
            ),
        ],
      ),
    );
  }
}
