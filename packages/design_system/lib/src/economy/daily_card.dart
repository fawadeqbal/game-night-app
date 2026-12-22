import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.daily`: the reward for coming back each day, and where the week is.
class DailyCard extends StatelessWidget {
  const DailyCard({
    required this.title,
    required this.detail,
    required this.done,
    required this.action,
    this.note,
    super.key,
  });

  final String title;
  final String detail;

  /// Days of this week's seven that were collected.
  final int done;

  /// Collects today's. Null once it was.
  final Widget? action;

  /// Such as that a missed day costs a streak freeze.
  final String? note;

  static const _days = 7;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isReady = action != null;
    final isLarge = isLargeText(context);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: TallScript.gap(context),
      children: [
        Text(
          title,
          style: GameType.display(FontSizes.titleL).copyWith(color: c.ink),
        ),
        Text(
          detail,
          style: GameType.body(
            FontSizes.body,
            weight: GameFonts.bold,
          ).copyWith(color: c.muted),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x16,
        vertical: Space.x14,
      ),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(Radii.hero),
        border: isReady
            ? Border.all(
                color: GameColors.gold,
                width: 3,
                strokeAlign: BorderSide.strokeAlignOutside,
              )
            : null,
        boxShadow: Shadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          if (isLarge || !isReady)
            words
          else
            Row(
              spacing: Space.x12,
              children: [
                Expanded(child: words),
                SizedBox(width: 112, child: action),
              ],
            ),
          ExcludeSemantics(
            child: Row(
              spacing: Space.x6,
              children: [
                for (var day = 0; day < _days; day++)
                  Expanded(
                    child: _Day(
                      isDone: day < done,
                      isNext: isReady && day == done,
                      isLast: day == _days - 1,
                    ),
                  ),
              ],
            ),
          ),
          if (note case final note?)
            Text(
              note,
              style: GameType.body(
                FontSizes.body,
                weight: GameFonts.extraBold,
              ).copyWith(color: c.ink),
            ),
          if (isLarge) ?action,
        ],
      ),
    );
  }
}

/// A day of the seven. The one to collect breathes, unless motion is reduced.
class _Day extends StatefulWidget {
  const _Day({
    required this.isDone,
    required this.isNext,
    required this.isLast,
  });

  final bool isDone;
  final bool isNext;

  /// The day with the big reward.
  final bool isLast;

  @override
  State<_Day> createState() => _DayState();
}

class _DayState extends State<_Day> with SingleTickerProviderStateMixin {
  static const _breath = Duration(milliseconds: 1200);
  static const double _faint = .45;

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: _breath,
  );

  void _run() {
    if (widget.isNext && !Motion.of(context).isReduced) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(_Day old) {
    super.didUpdateWidget(old);
    if (old.isNext != widget.isNext) _run();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return SizedBox(
      height: 26,
      child: Center(
        child: FadeTransition(
          opacity: Tween<double>(begin: 1, end: _faint).animate(_pulse),
          child: Container(
            height: widget.isLast ? 26 : 14,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.isDone
                  ? GameColors.gold
                  : widget.isNext
                  ? c.accent
                  : widget.isLast
                  ? Color.alphaBlend(
                      GameColors.gold.withValues(alpha: .38),
                      c.card,
                    )
                  : c.line,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: widget.isLast
                ? const Text(
                    '🎁',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(fontSize: 16, height: 1),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
