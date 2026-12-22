import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/chips.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

enum PlayCardKind {
  /// `.luckyc`
  lucky(Color(0xFF3D145E), Color(0xFF6A2A9A), Color(0xFFF3DCFF)),

  /// `.calc`
  calendar(Color(0xFF0F3D5E), Color(0xFF1F6F8F), Color(0xFFD6F1FF));

  const PlayCardKind(this._from, this._to, this._quiet);

  final Color _from;
  final Color _to;
  final Color _quiet;
}

/// A coloured card that leads to something to play or open each day.
class PlayCard extends StatelessWidget {
  const PlayCard({
    required this.kind,
    required this.emoji,
    required this.title,
    required this.detail,
    required this.action,
    required this.onPressed,
    this.isReady = true,
    super.key,
  });

  final PlayCardKind kind;
  final String emoji;
  final String title;
  final String detail;

  /// What a tap does, such as "Play", or how far it is.
  final String action;

  /// There is something to do now: [action] is gold.
  final bool isReady;
  final VoidCallback onPressed;

  /// How much of the board is in the web's colours.
  static const double _own = .7;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final tag = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x18,
        vertical: Space.x10,
      ),
      decoration: BoxDecoration(
        color: isReady ? GameColors.gold : XpBar.track,
        borderRadius: BorderRadius.circular(Space.x12),
      ),
      child: Text(
        action,
        textAlign: TextAlign.center,
        style: GameType.body(
          FontSizes.base,
          weight: GameFonts.black,
        ).copyWith(color: isReady ? GameColors.goldInk : GameColors.onFelt),
      ),
    );
    final row = Row(
      spacing: Space.x12,
      children: [
        Text(
          emoji,
          textScaler: TextScaler.noScaling,
          style: const TextStyle(fontSize: 34),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: TallScript.gap(context),
            children: [
              Text(
                title,
                style: GameType.display(
                  FontSizes.titleL,
                  letterSpacing: 0,
                ).copyWith(color: GameColors.onFelt),
              ),
              Text(
                detail,
                style: GameType.body(
                  FontSizes.small,
                  weight: GameFonts.extraBold,
                ).copyWith(color: kind._quiet),
              ),
            ],
          ),
        ),
        if (!isLargeText(context)) tag,
      ],
    );
    return Pressable(
      label: '$title. $detail. $action',
      onTap: onPressed,
      builder: (context, {required pressed}) => PressShift(
        pressed: pressed,
        depth: 1,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.x14,
            vertical: Space.x12,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                mixOklab(kind._from, c.felt, _own),
                mixOklab(kind._to, c.felt2, _own),
              ],
            ),
            borderRadius: BorderRadius.circular(Radii.hero),
            boxShadow: Shadows.soft,
          ),
          child: isLargeText(context)
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Space.x10,
                  children: [row, tag],
                )
              : row,
        ),
      ),
    );
  }
}
