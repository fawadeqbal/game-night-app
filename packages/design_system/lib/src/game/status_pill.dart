import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/turn_color.dart';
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
  const StatusPill(this.text, {this.tone = StatusTone.plain, super.key})
    : _wraps = false;

  /// In a narrow place: on more lines, as high as they are.
  const StatusPill.card(this.text, {this.tone = StatusTone.plain, super.key})
    : _wraps = true;

  /// Null shows nothing.
  final String? text;
  final StatusTone tone;
  final bool _wraps;

  static const _fills = {
    StatusTone.plain: Color(0xD1120C08),
    StatusTone.good: Color(0xFF2F6B3A),
    StatusTone.bad: Color(0xFF8A1F24),
    StatusTone.warning: Color(0xFF7A5212),
  };

  /// How high it is, with the player's text size.
  static double heightIn(BuildContext context) =>
      12 + MediaQuery.textScalerOf(context).scale(20);

  Widget _fitted(Widget text) =>
      _wraps ? text : FittedBox(fit: BoxFit.scaleDown, child: text);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final text = this.text;
    final size = (MediaQuery.sizeOf(context).width * .034).clamp(13.0, 16.0);
    final isMine = tone == StatusTone.mine;
    final turn = isMine ? TurnTint.of(context) : null;
    final ink = isMine ? turn?.ink ?? c.accentInk : GameColors.onFelt;
    return SizedBox(
      height: _wraps ? null : heightIn(context),
      child: text == null
          ? null
          : Semantics(
              liveRegion: true,
              label: text.replaceAll('*', ''),
              excludeSemantics: true,
              child: AnimatedContainer(
                duration: Motion.of(context).turn,
                padding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: _wraps ? 9 : 6,
                ),
                decoration: BoxDecoration(
                  color: _fills[tone] ?? turn?.color ?? c.accent,
                  borderRadius: BorderRadius.circular(_wraps ? 18 : 99),
                  boxShadow: [
                    cssShadow(0, 6, 16, const Color(0x59000000)),
                    ...?turn?.along,
                  ],
                ),
                child: _fitted(
                  Text.rich(
                    markedText(
                      text,
                      GameType.display(
                        size * 1.12,
                        letterSpacing: .02,
                      ).copyWith(height: 1, color: ink),
                    ),
                    maxLines: _wraps ? null : 1,
                    textAlign: _wraps ? TextAlign.center : null,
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
