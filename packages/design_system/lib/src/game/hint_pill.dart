import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/frame_metrics.dart';
import 'package:gn_design_system/src/game/turn_clock.dart';
import 'package:gn_design_system/src/game/turn_color.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// `.khb`: the one thing to do, in the middle of the bottom bar, with a
/// [picture] of what it is done with. It is in the accent colour when it is up
/// to you. It is not a button: what it says happens on the board.
class HintPill extends StatelessWidget {
  const HintPill({
    required this.title,
    required this.detail,
    required this.isMine,
    this.picture,
    super.key,
  });

  final String title;
  final String detail;
  final bool isMine;
  final Widget? picture;

  static const double radius = 18;
  static const _waiting = Color(0x66000000);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final turn = isMine ? TurnTint.of(context) : null;
    final ink = isMine ? turn?.ink ?? c.accentInk : GameColors.onFelt;
    final width = MediaQuery.sizeOf(context).width;
    final isSmall = width <= 420;
    final room = ClockRoom.of(context);
    final isTall = TallScript.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: room,
        height: FrameMetrics.of(context).hud - 16,
        constraints: BoxConstraints(maxWidth: width * .46 + room.horizontal),
        padding: EdgeInsets.symmetric(horizontal: isSmall ? 10 : 16),
        decoration: BoxDecoration(
          color: isMine ? turn?.color ?? c.accent : _waiting,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            if (isMine) cssShadow(0, 6, 16, const Color(0x4D000000)),
            // The clock says it as well.
            if (room == EdgeInsets.zero) ...?turn?.along,
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            spacing: 10,
            children: [
              if (picture != null)
                SizedBox.square(
                  dimension: isSmall ? 28 : 34,
                  child: FittedBox(child: picture),
                ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GameType.display(
                      isSmall ? 18 : 20,
                      letterSpacing: .02,
                    ).copyWith(height: isTall ? 1.9 : 1.1, color: ink),
                  ),
                  Text(
                    detail,
                    style: GameType.body(
                      12,
                      weight: GameFonts.extraBold,
                      height: isTall ? 1.9 : 1.15,
                    ).copyWith(color: ink),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
