import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/home/home_metrics.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/inset_highlight.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/pulse_dot.dart';
import 'package:material_ui/material_ui.dart';

/// One number of a [LiveStrip].
typedef LiveNumber = ({String value, String label});

/// `.livebar`: how many are here now, and the door to the open rooms. The
/// whole strip is one button.
class LiveStrip extends StatelessWidget {
  const LiveStrip({
    required this.numbers,
    required this.roomsLabel,
    required this.label,
    required this.onPressed,
    this.isLive = true,
    super.key,
  });

  /// The first one gets the live dot.
  final List<LiveNumber> numbers;
  final String roomsLabel;

  /// Read out for the strip.
  final String label;
  final VoidCallback onPressed;

  /// False while there is no connection to count with.
  final bool isLive;

  static const double _radius = 16;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Pressable(
      label: [
        label,
        for (final (:value, :label) in numbers) '$value $label',
      ].join(', '),
      onTap: onPressed,
      builder: (context, {required pressed}) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Color.fromRGBO(0, 0, 0, pressed ? .34 : .26),
          borderRadius: BorderRadius.circular(_radius),
        ),
        foregroundDecoration: const InsetShine(
          radius: _radius,
          color: Color(0x14FFFFFF),
        ),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.4,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, number) in numbers.indexed)
                  Expanded(child: _number(context, number, isFirst: i == 0)),
                Container(
                  color: c.accent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.x12,
                    vertical: Space.x4,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 1,
                    children: [
                      GameIcon(GameIcons.doors, size: 20, color: c.accentInk),
                      Text(
                        roomsLabel,
                        style: GameType.body(
                          FontSizes.caption,
                          weight: GameFonts.black,
                          height: 1.4,
                        ).copyWith(color: c.accentInk),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _number(
    BuildContext context,
    LiveNumber number, {
    required bool isFirst,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      border: isFirst
          ? null
          : const BorderDirectional(
              start: BorderSide(color: Color(0x1AFFFFFF)),
            ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x2,
        vertical: Space.x6,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isFirst)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 5),
                  child: PulseDot(
                    color: isLive ? PulseDot.online : PulseDot.off,
                    isStill: !isLive,
                  ),
                ),
              Text(
                number.value,
                style:
                    GameType.body(
                      HomeMetrics.of(context).liveNumber,
                      weight: GameFonts.black,
                      height: 1.1,
                    ).copyWith(
                      color: GameColors.onFelt,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              number.label,
              style: GameType.body(
                FontSizes.chip,
                weight: GameFonts.extraBold,
                height: 1.1,
              ).copyWith(color: GameColors.onFelt.withValues(alpha: .78)),
            ),
          ),
        ],
      ),
    ),
  );
}
