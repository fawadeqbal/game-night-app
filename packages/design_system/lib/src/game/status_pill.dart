import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/turn_pill.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

enum StatusTone {
  plain,

  /// It is about you, or it is your move.
  mine,
  good,
  bad,
  warning,
}

/// `.skmsg`: one line under a board that says what just happened or what to
/// do. Its room is always kept, so the board never moves. Text between two
/// asterisks is a number that matters.
class StatusPill extends StatelessWidget {
  const StatusPill(this.text, {this.tone = StatusTone.plain, super.key});

  /// Null shows nothing.
  final String? text;
  final StatusTone tone;

  static const _fills = {
    StatusTone.plain: Color(0xD1120C08),
    StatusTone.good: Color(0xFF2F6B3A),
    StatusTone.bad: Color(0xFF8A1F24),
    StatusTone.warning: Color(0xFF7A5212),
  };

  /// How high it is, with the player's text size.
  static double heightIn(BuildContext context) =>
      12 + MediaQuery.textScalerOf(context).scale(20);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final text = this.text;
    final size = (MediaQuery.sizeOf(context).width * .034).clamp(13.0, 16.0);
    final ink = tone == StatusTone.mine ? c.accentInk : GameColors.onFelt;
    return SizedBox(
      height: heightIn(context),
      child: text == null
          ? null
          : Semantics(
              liveRegion: true,
              label: text.replaceAll('*', ''),
              excludeSemantics: true,
              child: AnimatedContainer(
                duration: Motion.of(context).turn,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _fills[tone] ?? c.accent,
                  borderRadius: BorderRadius.circular(99),
                  boxShadow: [cssShadow(0, 6, 16, const Color(0x59000000))],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text.rich(
                    markedText(
                      text,
                      GameType.display(
                        size * 1.12,
                        letterSpacing: .02,
                      ).copyWith(height: 1, color: ink),
                    ),
                    maxLines: 1,
                    style: GameType.body(
                      size,
                      weight: GameFonts.extraBold,
                      height: 20 / size,
                    ).copyWith(color: ink),
                  ),
                ),
              ),
            ),
    );
  }
}
