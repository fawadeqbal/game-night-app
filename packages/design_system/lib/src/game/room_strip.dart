import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/game/sideways.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/count_badge.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';

/// `.rstrip`: the slim row between the players and the board. What has to do
/// with the others is at the start, the phone's own switches at the end, and
/// what people send shows up in the [middle] for a moment. In a [FramePanel]
/// it is narrow, so that comes under it.
class RoomStrip extends StatelessWidget {
  const RoomStrip({
    this.start = const [],
    this.middle,
    this.end = const [],
    super.key,
  }) : _isOnPage = false;

  /// `.rstrip.page`: under the bar of the lobby and the results, where no
  /// frame gives it a height.
  const RoomStrip.page({
    this.start = const [],
    this.middle,
    this.end = const [],
    super.key,
  }) : _isOnPage = true;

  final bool _isOnPage;

  final List<Widget> start;
  final Widget? middle;
  final List<Widget> end;

  static const _fill = Color(0x38000000);
  static const double _reach = 5;

  @override
  Widget build(BuildContext context) {
    final strip = _strip(
      GameColors.of(context),
      isNarrow: FramePanel.isRound(context),
    );
    return _isOnPage ? SizedBox(height: HitTarget.button, child: strip) : strip;
  }

  /// Buttons that get smaller where they don't all fit.
  static Widget _group(List<Widget> buttons) => Flexible(
    flex: buttons.length,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(children: buttons),
    ),
  );

  Widget _strip(GameColors c, {required bool isNarrow}) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _isOnPage ? mixOklab(c.shade, c.felt, .92) : _fill,
            borderRadius: BorderRadius.circular(_isOnPage ? 16 : 14),
          ),
        ),
      ),
      // The buttons' tap boxes reach past the strip.
      Positioned.fill(
        left: _isOnPage ? 0 : -_reach,
        right: _isOnPage ? 0 : -_reach,
        child: OverflowBox(
          minHeight: HitTarget.button,
          maxHeight: HitTarget.button,
          child: isNarrow
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (start.isNotEmpty) _group(start),
                    if (end.isNotEmpty) _group(end),
                  ],
                )
              : Row(
                  children: [
                    ...start,
                    Expanded(child: Center(child: middle)),
                    ...end,
                  ],
                ),
        ),
      ),
      if (isNarrow && middle != null)
        Positioned.fill(
          top: HitTarget.button,
          bottom: -HitTarget.button,
          child: Center(child: middle),
        ),
    ],
  );
}

/// What a [RoomStripButton] says with its colour.
enum StripTone {
  plain(Color(0x1FFFFFFF), GameColors.onFelt),

  /// `.rb.live`: the microphone is on.
  live(Color(0x2E39E07A), Color(0xFF5EF095)),

  /// `.rb.off`: it is off.
  off(Color(0x1FFFFFFF), Color(0xFFFF8F86)),

  /// `.rb.hang`: ends a call.
  hang(Color(0xFFD93C31), GameColors.onFelt);

  const StripTone(this.fill, this.ink);

  final Color fill;
  final Color ink;
}

/// `.rb`: a button in the [RoomStrip].
class RoomStripButton extends StatelessWidget {
  const RoomStripButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.showLabel = false,
    this.isOff = false,
    this.count = 0,
    this.tone = StripTone.plain,
    this.spokenLabel,
    this.isWaiting = false,
    super.key,
  });

  final StripTone tone;

  /// Read out in place of [label], when that says too little by itself.
  final String? spokenLabel;

  /// Something it began isn't done yet.
  final bool isWaiting;

  /// How many are waiting behind it, in its corner.
  final int count;
  final GameIconData icon;

  /// Shown when [showLabel], and always read out.
  final String label;
  final VoidCallback onPressed;
  final bool showLabel;

  /// A switch that is off: dimmed, with a line through it.
  final bool isOff;

  static const double _side = 32;

  @override
  Widget build(BuildContext context) => Pressable(
    label: spokenLabel ?? label,
    onTap: onPressed,
    builder: (context, {required pressed}) => Container(
      height: HitTarget.button,
      constraints: const BoxConstraints(minWidth: HitTarget.button),
      alignment: Alignment.center,
      // Without a label the tap box is that much wider by itself.
      padding: showLabel
          ? const EdgeInsets.symmetric(
              horizontal: (HitTarget.button - _side) / 2,
            )
          : null,
      child: _Counted(
        count: count,
        child: Opacity(
          opacity: isOff || isWaiting ? .75 : 1,
          child: Container(
            height: _side,
            constraints: const BoxConstraints(minWidth: _side),
            padding: showLabel
                ? const EdgeInsetsDirectional.only(start: 9, end: 11)
                : null,
            decoration: BoxDecoration(
              color: tone.fill,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                CustomPaint(
                  foregroundPainter: isOff ? const _OffPainter() : null,
                  child: GameIcon(icon, size: 18, color: tone.ink),
                ),
                if (showLabel)
                  Text(
                    label,
                    style: GameType.body(
                      FontSizes.label,
                      weight: GameFonts.extraBold,
                    ).copyWith(color: GameColors.onFelt),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Counted extends StatelessWidget {
  const _Counted({required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) => count == 0
      ? child
      : Stack(
          clipBehavior: Clip.none,
          children: [
            child,
            PositionedDirectional(
              top: -4,
              end: -4,
              child: MediaQuery.withNoTextScaling(
                child: CountBadge(count: count, size: 18),
              ),
            ),
          ],
        );
}

class _OffPainter extends CustomPainter {
  const _OffPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (final (width, color) in [
      (5.0, const Color(0x59000000)),
      (2.0, GameColors.onFelt),
    ]) {
      canvas.drawLine(
        size.bottomLeft(const Offset(2, -2)),
        size.topRight(const Offset(-2, 2)),
        paint
          ..strokeWidth = width
          ..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_OffPainter old) => false;
}
