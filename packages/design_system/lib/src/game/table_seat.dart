import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/ludo_colors.dart';
import 'package:gn_design_system/src/game/player_seat.dart';
import 'package:gn_design_system/src/game/seat_ring.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// A player at a round table: their face, their name, and one line under it
/// such as what they called.
class TableSeat extends StatelessWidget {
  const TableSeat(this.info, {this.badge, this.tag, super.key});

  final SeatInfo info;

  /// Over the corner of their face, such as the suit they called.
  final Widget? badge;

  /// What they are to this player, such as their partner.
  final String? tag;

  static const double width = 80;
  static const double _face = 42;
  static const double _badge = 20;
  static const double _radius = 15;

  /// How high it is, with the player's text size.
  static double heightIn(BuildContext context) =>
      _face + 10 + MediaQuery.textScalerOf(context).scale(30);

  @override
  Widget build(BuildContext context) {
    final isActive = info.state == SeatState.active;
    Text text(String words, TextStyle style) => Text(
      words,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    return Semantics(
      label: [info.name, ?tag, ?info.line].join(', '),
      selected: isActive,
      excludeSemantics: true,
      child: AnimatedOpacity(
        duration: Motion.of(context).fade,
        opacity: info.state == SeatState.out ? .5 : 1,
        child: CustomPaint(
          painter: isActive
              ? OutsideShadows(
                  radius: _radius,
                  shadows: PlayerSeat.glowOf(info),
                )
              : null,
          child: AnimatedContainer(
            duration: Motion.of(context).glow,
            width: width,
            height: heightIn(context),
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_radius),
              color: isActive ? PlayerSeat.fillOf(info) : PlayerSeat.fill,
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_radius),
              border: Border.all(
                color: isActive ? info.light : PlayerSeat.edge,
                width: isActive ? 2 : 1.5,
              ),
            ),
            child: Column(
              children: [
                SizedBox.square(
                  dimension: _face,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      SeatRing(info: info, size: _face),
                      if (badge case final badge?)
                        PositionedDirectional(
                          end: -_badge * .55,
                          top: -2,
                          child: SizedBox.square(
                            dimension: _badge,
                            child: FittedBox(child: badge),
                          ),
                        ),
                      if (tag case final tag?)
                        Positioned(
                          left: -10,
                          right: -10,
                          bottom: 0,
                          child: Center(child: _Tag(tag)),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: width - 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          text(
                            info.name,
                            GameType.body(
                              FontSizes.small,
                              weight: GameFonts.extraBold,
                              height: 1.25,
                            ).copyWith(
                              color: info.me
                                  ? GameColors.gold
                                  : GameColors.onFelt,
                            ),
                          ),
                          if (info.line case final line? when line.isNotEmpty)
                            text(
                              line,
                              GameType.body(
                                FontSizes.caption,
                                weight: GameFonts.extraBold,
                                height: 1.25,
                              ).copyWith(
                                color: GameColors.onFelt.withValues(alpha: .8),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    height: 14,
    padding: const EdgeInsets.symmetric(horizontal: 6),
    decoration: BoxDecoration(
      color: LudoColors.partner,
      borderRadius: BorderRadius.circular(99),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        textScaler: TextScaler.noScaling,
        style: GameType.body(
          10,
          weight: GameFonts.extraBold,
          height: 1.4,
        ).copyWith(color: LudoColors.partnerInk),
      ),
    ),
  );
}
