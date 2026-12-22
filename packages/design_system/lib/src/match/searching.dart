import 'dart:math' as math;

import 'package:gn_design_system/src/match/match_face.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/game_avatar.dart';
import 'package:gn_design_system/src/widgets/looping.dart';
import 'package:material_ui/material_ui.dart';

/// `.mmslot`: who it will be isn't known yet, so faces roll by. With reduced
/// motion it is a question mark.
class SearchingFace extends StatelessWidget {
  const SearchingFace({required this.size, super.key});

  final double size;

  static const _letters = 'ADKMRSZBHNTJ';
  static const _still = Color(0x33FFFFFF);

  @override
  Widget build(BuildContext context) {
    final motion = Motion.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: MatchFace.ring.color.withValues(alpha: .75),
            spreadRadius: MatchFace.ring.width,
          ),
        ],
      ),
      child: ClipOval(
        child: motion.isReduced
            ? GameAvatar(name: '?', color: _still, size: size)
            : Looping(
                period: motion.searchReel,
                builder: (context, turn) => AnimatedBuilder(
                  animation: turn,
                  builder: (context, reel) => OverflowBox(
                    maxHeight: double.infinity,
                    alignment: Alignment.topCenter,
                    child: Transform.translate(
                      offset: Offset(0, -turn.value * size * _letters.length),
                      child: reel,
                    ),
                  ),
                  // The first face once more at the end, so it rolls on.
                  child: Column(
                    children: [
                      for (var i = 0; i <= _letters.length; i++) _face(i),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _face(int i) => ColoredBox(
    color:
        GameAvatar.colors[i % _letters.length * 5 % GameAvatar.colors.length],
    child: GameAvatar(
      name: _letters[i % _letters.length],
      color: const Color(0x00000000),
      size: size,
    ),
  );
}

/// A word that fades in and out while something is awaited.
class WaitingWord extends StatelessWidget {
  const WaitingWord(this.text, {this.style, super.key});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Looping(
    period: Motion.of(context).searchPulse,
    builder: (context, turn) => AnimatedBuilder(
      animation: turn,
      builder: (context, child) => Opacity(
        opacity: .7 + .3 * math.cos(turn.value * 2 * math.pi),
        child: child,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          style:
              style ?? GameType.body(FontSizes.bodyL, weight: GameFonts.black),
        ),
      ),
    ),
  );
}
