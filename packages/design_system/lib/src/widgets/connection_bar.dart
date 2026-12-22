import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/game_button.dart';
import 'package:material_ui/material_ui.dart';

/// The web's `.net`: a strip along the top that says the phone is offline, or
/// that it's back. It fills the space behind the status bar.
class ConnectionBar extends StatelessWidget {
  const ConnectionBar({required this.text, this.isBack = false, super.key});

  final String text;
  final bool isBack;

  static const _off = Color(0xFF3B2A2C);

  /// The web's green, darker so white reads well on it.
  static const _back = Color(0xFF17784F);

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    // Above every screen, so it brings its own text style.
    child: Material(
      color: isBack ? _back : _off,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.x14,
            vertical: Space.x8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: Space.x8,
            children: [
              ExcludeSemantics(
                child: isBack
                    ? const GameIcon(
                        GameIcons.resultCheck,
                        size: 18,
                        color: GameColors.onFelt,
                      )
                    : const SizedBox.square(
                        dimension: 16,
                        child: FittedBox(
                          child: ButtonSpinner(color: GameColors.onFelt),
                        ),
                      ),
              ),
              Flexible(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: GameType.body(
                    FontSizes.bodyL,
                    weight: GameFonts.extraBold,
                  ).copyWith(color: GameColors.onFelt),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
