import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/ludo_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/game/player_seat.dart';
import 'package:gn_design_system/src/game/seat_ring.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// A player beside their own corner of a Ludo board: their name, and a dot for
/// each piece that is filled when it gets home.
class CornerSeat extends StatelessWidget {
  const CornerSeat(
    this.info, {
    required this.home,
    required this.pieces,
    required this.color,
    this.tag,
    this.isRight = false,
    super.key,
  });

  final SeatInfo info;

  /// How many of their [pieces] are home.
  final int home;
  final int pieces;

  /// Of their corner.
  final Color color;

  /// What they are to this player, such as their partner.
  final String? tag;

  /// On the right side of the board, with the photo at its edge.
  final bool isRight;

  static const double _dot = 9;
  static const double _tagSize = 10;

  /// How high it is, with the player's text size.
  static double heightIn(BuildContext context) =>
      30 + MediaQuery.textScalerOf(context).scale(16);

  @override
  Widget build(BuildContext context) {
    final height = heightIn(context);
    final isActive = info.state == SeatState.active;
    final name = Flexible(
      child: Text(
        info.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GameType.body(
          14,
          weight: GameFonts.bold,
          height: 1.2,
        ).copyWith(color: info.me ? GameColors.gold : GameColors.onFelt),
      ),
    );
    final text = Flexible(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: isRight
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [name, if (tag case final tag?) _Tag(tag)],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              for (var at = 0; at < pieces; at++)
                _Dot(at < home ? color : null),
            ],
          ),
        ],
      ),
    );
    final avatar = SeatRing(info: info, size: height - 4);
    return Semantics(
      label: [info.name, ?tag, ?info.line].join(', '),
      selected: isActive,
      excludeSemantics: true,
      child: Opacity(
        opacity: info.state == SeatState.out ? .6 : 1,
        child: CustomPaint(
          painter: isActive
              ? OutsideShadows(
                  radius: height / 2,
                  shadows: [cssShadow(0, 0, 18, PlayerSeat.activeGlow)],
                )
              : null,
          child: AnimatedContainer(
            duration: Motion.of(context).glow,
            height: height,
            padding: EdgeInsets.only(
              left: isRight ? 14 : 2,
              right: isRight ? 2 : 14,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(height / 2),
              color: isActive
                  ? mixSrgb(GameColors.gold, const Color(0x4D000000), .16)
                  : PlayerSeat.fill,
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(
                color: isActive ? GameColors.gold : PlayerSeat.edge,
                width: isActive ? 2 : 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              // The board's left is left in every language.
              textDirection: TextDirection.ltr,
              spacing: 7,
              children: isRight ? [text, avatar] : [avatar, text],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);

  /// Null until the piece is home.
  final Color? color;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: Motion.of(context).glow,
    width: CornerSeat._dot,
    height: CornerSeat._dot,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color ?? LudoColors.waiting,
      border: color == null
          ? null
          : Border.all(color: LudoColors.edge, width: 1.5),
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    decoration: BoxDecoration(
      color: LudoColors.partner,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      text,
      maxLines: 1,
      style: GameType.body(
        CornerSeat._tagSize,
        weight: GameFonts.extraBold,
        height: 1.4,
      ).copyWith(color: LudoColors.partnerInk),
    ),
  );
}
