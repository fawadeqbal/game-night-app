import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/game/frame_metrics.dart';
import 'package:gn_design_system/src/game/seat_ring.dart';
import 'package:gn_design_system/src/game/sideways.dart';
import 'package:gn_design_system/src/game/turn_color.dart';
import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/kept_paint.dart';
import 'package:material_ui/material_ui.dart';

/// Where a player is in the game.
enum SeatState {
  waiting,

  /// Their turn: a card in the colour of their pieces, with a breathing halo
  /// round the avatar.
  active,

  /// Finished: dimmed, with a tick on the avatar.
  done,

  /// Knocked out: dimmed.
  out,
}

/// What a [PlayerSeat] shows.
@immutable
final class SeatInfo {
  const SeatInfo({
    required this.name,
    required this.color,
    this.line,
    this.progress = 0,
    this.state = SeatState.waiting,
    this.me = false,
    this.turn,
    this.marker,
    this.gap,
    this.image,
    this.initialOf,
    this.isTalking = false,
    this.partner,
  });

  final String name;
  final Color color;

  /// The second line, such as their score or "3 left".
  final String? line;

  /// How far round the ring goes, 0 to 1.
  final double progress;
  final SeatState state;

  /// The local player: their name is gold.
  final bool me;

  /// Of their pieces: the edge of the card on their turn, and the ring. Gold
  /// without one.
  final TurnColor? turn;

  Color get light => turn?.light ?? GameColors.gold;

  /// The piece they play with, beside the second line.
  final Widget? marker;

  /// Between the avatar and the ring, the colour of what is behind them.
  /// Without it, the felt's.
  final Color? gap;

  /// Their photo, when they have one.
  final ImageProvider? image;

  /// Whose initial stands in for a photo, when [name] says "You".
  final String? initialOf;

  /// In voice, now.
  final bool isTalking;

  /// Who shares this card with them, for a team on one card.
  final SeatInfo? partner;
}

/// The players' row (`.gs.gf .strip`): two cards with VS between them, or
/// a row of smaller cards for three or more that scrolls if it must. In a
/// [FramePanel] they stand under each other.
class PlayerStrip extends StatelessWidget {
  const PlayerStrip({required this.seats, super.key});

  final List<SeatInfo> seats;

  /// A narrower card needs the room of its ring for the name.
  static const double _tight = 96;

  static const vsShadow = Shadow(
    offset: Offset(0, 2),
    color: Color(0x4D000000),
  );

  Widget _stacked(BuildContext context) {
    final isPair = seats.length == 2;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: isPair ? 8 : 5,
      children: [
        for (final seat in seats)
          Flexible(
            child: SizedBox(
              height: isPair ? FrameMetrics.of(context).players + 6 : 42,
              child: PlayerSeat(seat, compact: !isPair),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (FramePanel.isRound(context)) return _stacked(context);
    if (seats.length == 2) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Expanded(child: PlayerSeat(seats[0])),
          SizedBox(
            width: 30,
            child: Center(
              child: Text(
                'VS',
                softWrap: false,
                textScaler: TextScaler.noScaling,
                style: GameType.display(
                  17,
                  letterSpacing: .04,
                ).copyWith(color: GameColors.onFelt, shadows: const [vsShadow]),
              ),
            ),
          ),
          Expanded(child: PlayerSeat(seats[1], mirrored: true)),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 6.0;
        final fit = (box.maxWidth - gap * (seats.length - 1)) / seats.length;
        final width = math.max(76.0, fit);
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: seats.length,
          separatorBuilder: (_, _) => const SizedBox(width: gap),
          itemBuilder: (context, i) => SizedBox(
            width: width,
            child: PlayerSeat(
              seats[i],
              compact: true,
              isTight: seats.length > 3 && width < _tight,
            ),
          ),
        );
      },
    );
  }
}

/// A player's card (`.gs.gf .sp`): avatar in a progress ring, name over a
/// second line.
class PlayerSeat extends StatelessWidget {
  const PlayerSeat(
    this.info, {
    this.compact = false,
    this.isTight = false,
    this.mirrored = false,
    super.key,
  });

  final SeatInfo info;

  /// Three or more players: a smaller ring and type.
  final bool compact;

  /// Four or more: smaller still.
  final bool isTight;

  /// The right-hand card of two: ring on the right, text right-aligned.
  final bool mirrored;

  static const fill = Color(0x47000000);
  static const edge = Color(0x17FFFFFF);

  /// Of the card of who is on turn: what it is filled with, and what is round
  /// it.
  static Color fillOf(SeatInfo info) =>
      mixSrgb(info.light, const Color(0x4D000000), .16);
  static List<BoxShadow> glowOf(SeatInfo info) => [
    cssShadow(0, 0, 18, info.light.withValues(alpha: .25)),
    ...?info.turn?.along,
  ];

  /// Between two rings beside each other.
  static const double _pairGap = 2;

  /// How big each of the two is, so that their name still fits.
  static const _pairRing = .66;

  /// Between the piece and what is said beside it.
  static const double _markGap = 3;

  Widget _pair(SeatInfo partner, double size) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: _pairGap,
    children: [
      SeatRing(info: info, size: size),
      SeatRing(info: partner, size: size),
    ],
  );

  /// The second line, with their piece before it.
  Widget _line(double size) {
    final line = Text(
      info.line ?? '',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: GameType.body(
        size,
        weight: GameFonts.extraBold,
        height: 1.3,
      ).copyWith(color: GameColors.onFelt),
    );
    if (!SeatMark.isIn(info)) return line;
    // On a narrow card both get a little smaller, so the number stays whole.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _markGap,
        children: [
          SeatMark(info, size: size * 1.25),
          line,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final m = FrameMetrics.of(context);
    final narrow = isTight || size.width <= Breakpoints.small;
    final active = info.state == SeatState.active;
    final ring = compact ? (narrow ? 30.0 : 36.0) : m.ring;
    final gap = compact ? (narrow ? 5.0 : 6.0) : 8.0;
    final padding = compact
        ? EdgeInsetsDirectional.fromSTEB(4, 4, narrow ? 6 : 8, 4)
        : mirrored
        ? const EdgeInsetsDirectional.fromSTEB(10, 5, 5, 5)
        : const EdgeInsetsDirectional.fromSTEB(5, 5, 10, 5);
    final align = mirrored ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final text = Expanded(
      child: Column(
        crossAxisAlignment: align,
        children: [
          Expanded(
            child: Align(
              alignment: mirrored
                  ? AlignmentDirectional.bottomEnd
                  : AlignmentDirectional.bottomStart,
              child: Text(
                info.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    GameType.body(
                      compact ? 13 : m.nameSize,
                      weight: GameFonts.bold,
                      height: 1.2,
                    ).copyWith(
                      color: info.me ? GameColors.gold : GameColors.onFelt,
                    ),
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: mirrored
                  ? AlignmentDirectional.topEnd
                  : AlignmentDirectional.topStart,
              child: info.line == null && !SeatMark.isIn(info)
                  ? null
                  : Opacity(
                      opacity: active ? 1 : GameColors.onFeltSoft,
                      child: _line(compact ? 11 : m.lineSize),
                    ),
            ),
          ),
        ],
      ),
    );
    final avatar = switch (info.partner) {
      null => SeatRing(info: info, size: ring),
      final partner => _pair(partner, ring * _pairRing),
    };
    return Semantics(
      label: [info.name, ?info.line].join(', '),
      selected: active,
      excludeSemantics: true,
      child: Opacity(
        opacity: switch (info.state) {
          SeatState.done || SeatState.out => .72,
          _ => 1,
        },
        // The glow only outside the card, as CSS draws it; the edge is
        // CSS's inset ring, so it is painted over and takes no room.
        child: CustomPaint(
          painter: active
              // Safari would work out its outline again for every picture of
              // a game that moves all the time.
              ? KeptPaint.painterOf(
                  context,
                  id: (PlayerSeat, info.light, info.turn?.rim),
                  painter: OutsideShadows(radius: 16, shadows: glowOf(info)),
                  reach: 30,
                )
              : null,
          child: AnimatedContainer(
            duration: Motion.of(context).glow,
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: active ? fillOf(info) : fill,
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: active ? info.turn?.color ?? GameColors.gold : edge,
                width: active ? 2 : 1.5,
                strokeAlign: BorderSide.strokeAlignInside,
              ),
            ),
            child: Row(
              spacing: gap,
              children: mirrored ? [text, avatar] : [avatar, text],
            ),
          ),
        ),
      ),
    );
  }
}
