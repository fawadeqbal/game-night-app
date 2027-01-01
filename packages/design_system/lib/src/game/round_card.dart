import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// `.cmwon`: a part of a game that is won, such as one board of several, over
/// the board for a moment. The end of a whole game has the Results screen.
class RoundCard extends StatelessWidget {
  const RoundCard({
    required this.round,
    required this.title,
    required this.why,
    this.points,
    this.picture,
    this.next,
    this.isMine = false,
    this.isOnCloth = false,
    super.key,
  });

  /// Which one it was.
  final String round;
  final String title;
  final String? points;

  /// In place of the [points], such as stars.
  final Widget? picture;

  /// Where that comes from.
  final String why;

  /// What comes now. Null when that was the last one.
  final String? next;
  final bool isMine;

  /// The game lies on the cloth of the whole screen, and has no edge of its own
  /// where the dark could end.
  final bool isOnCloth;

  static const _veil = Color(0x8C0A1410);
  static const _top = Color(0xFF24463B);
  static const _bottom = Color(0xFF13291F);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    Text line(String text, double size, double alpha) => Text(
      text,
      textAlign: TextAlign.center,
      style: GameType.body(
        size,
        weight: GameFonts.extraBold,
        height: 1.3,
      ).copyWith(color: GameColors.onFelt.withValues(alpha: alpha)),
    );
    final card = Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_top, _bottom],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isMine ? c.accent : GameColors.gold,
          width: 3,
        ),
        boxShadow: [
          if (isMine) cssShadow(0, 0, 40, c.accent.withValues(alpha: .55)),
          cssShadow(0, 18, 40, const Color(0x99000000)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          line(round, FontSizes.small, .7),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GameType.display(
              FontSizes.h2,
              letterSpacing: 0,
            ).copyWith(color: GameColors.onFelt),
          ),
          if (points case final points?)
            Text(
              points,
              textScaler: TextScaler.noScaling,
              style: GameType.display(44, letterSpacing: 0).copyWith(
                color: GameColors.gold,
                height: 1.1,
                shadows: [cssTextShadow(4, 0, const Color(0x59000000))],
              ),
            ),
          ?picture,
          line(why, FontSizes.small, .85),
          if (next case final next?) line(next, FontSizes.small, .7),
        ],
      ),
    );
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isOnCloth ? null : _veil,
          gradient: isOnCloth
              ? RadialGradient(
                  radius: .5,
                  colors: [_veil, _veil, _veil.withValues(alpha: 0)],
                  stops: const [0, .4, 1],
                )
              : null,
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Motion.of(context).isReduced
                ? card
                : TweenAnimationBuilder(
                    tween: Tween(begin: .6, end: 1.0),
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutBack,
                    builder: (context, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: card,
                  ),
          ),
        ),
      ),
    );
  }
}
