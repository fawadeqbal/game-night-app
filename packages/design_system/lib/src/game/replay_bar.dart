import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/sideways.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/inset_highlight.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.rpprog`: how far a replay is.
class ReplayProgress extends StatelessWidget {
  const ReplayProgress({
    required this.played,
    required this.total,
    this.label,
    super.key,
  });

  final int played;
  final int total;

  /// Null when it only shows and needn't be read out.
  final String? label;

  static const _track = Color(0x29FFFFFF);
  static const double _height = 5;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    value: label == null ? null : '$played/$total',
    child: Container(
      height: _height,
      decoration: const ShapeDecoration(shape: StadiumBorder(), color: _track),
      clipBehavior: Clip.antiAlias,
      alignment: AlignmentDirectional.centerStart,
      child: AnimatedFractionallySizedBox(
        duration: Motion.of(context).turn,
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        widthFactor: total == 0 ? 0 : played / total,
        child: const DecoratedBox(
          decoration: ShapeDecoration(
            shape: StadiumBorder(),
            color: GameColors.gold,
          ),
        ),
      ),
    ),
  );
}

/// `.rpb`: a button of the replay, with a word or only its icon.
class ReplayButton extends StatelessWidget {
  const ReplayButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isMain = false,
    this.showLabel = false,
    super.key,
  });

  final String label;
  final GameIconData? icon;
  final VoidCallback onPressed;
  final bool isMain;
  final bool showLabel;

  static const double height = HitTarget.button;
  static const double _iconSize = 22;
  static const _plain = Color(0x24FFFFFF);
  static const _plainEdge = Color(0x2E000000);

  @override
  Widget build(BuildContext context) {
    final ink = isMain ? GameColors.goldInk : Colors.white;
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => PressShift(
        pressed: pressed,
        depth: 2,
        child: Container(
          constraints: BoxConstraints(minWidth: isMain ? 52 : height),
          padding: const EdgeInsets.symmetric(horizontal: Space.x10),
          decoration: BoxDecoration(
            color: isMain ? GameColors.gold : _plain,
            borderRadius: BorderRadius.circular(Radii.button),
          ),
          foregroundDecoration: InsetShine(
            color: isMain ? GameColors.goldEdge : _plainEdge,
            radius: Radii.button,
            // Below 0 it is the bottom edge.
            depth: -3,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: Space.x6,
            children: [
              if (icon case final icon?)
                GameIcon(icon, size: _iconSize, color: ink),
              if (showLabel)
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: GameType.body(
                        FontSizes.base,
                        weight: GameFonts.extraBold,
                      ).copyWith(color: ink),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.rpbar`: plays a finished game back, stops it, starts over and changes how
/// fast it goes.
class ReplayBar<T> extends StatelessWidget {
  const ReplayBar({
    required this.played,
    required this.total,
    required this.isPaused,
    required this.words,
    required this.speeds,
    required this.speed,
    required this.onSpeed,
    required this.onToggle,
    required this.onRestart,
    super.key,
  });

  final int played;
  final int total;
  final bool isPaused;
  final ({String progress, String restart, String play, String pause}) words;
  final Map<T, String> speeds;
  final T speed;
  final ValueChanged<T> onSpeed;
  final VoidCallback onToggle;
  final VoidCallback onRestart;

  /// Below this there is no room for the count.
  static const double _narrow = 320;
  static const double _speedGap = 3;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Padding(
          padding: EdgeInsets.only(top: box.maxHeight > 60 ? 8 : 0),
          child: ReplayProgress(
            played: played,
            total: total,
            label: words.progress,
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: ReplayButton.height),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.x8,
            children: [
              ReplayButton(
                label: words.restart,
                icon: GameIcons.replayAgain,
                onPressed: onRestart,
              ),
              ReplayButton(
                label: isPaused ? words.play : words.pause,
                icon: isPaused ? GameIcons.replayPlay : GameIcons.replayPause,
                isMain: true,
                onPressed: onToggle,
              ),
              if (!FramePanel.isRound(context)) Flexible(child: _speeds()),
              if (box.maxWidth >= _narrow) Center(child: _count()),
            ],
          ),
        ),
        if (FramePanel.isRound(context))
          SizedBox(height: ReplayButton.height, child: _speeds()),
      ],
    ),
  );

  Widget _count() => ExcludeSemantics(
    child: ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 44),
      child: Text(
        '$played/$total',
        textAlign: TextAlign.end,
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
        style: GameType.body(FontSizes.label, weight: GameFonts.extraBold)
            .copyWith(
              color: Colors.white.withValues(alpha: .8),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
      ),
    ),
  );

  Widget _speeds() => Container(
    padding: const EdgeInsets.symmetric(horizontal: _speedGap),
    decoration: BoxDecoration(
      color: const Color(0x40000000),
      borderRadius: BorderRadius.circular(Radii.button),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        spacing: Space.x2,
        children: [
          for (final MapEntry(key: value, value: name) in speeds.entries)
            Semantics(
              inMutuallyExclusiveGroup: true,
              checked: value == speed,
              child: Pressable(
                label: name,
                onTap: () => value == speed ? null : onSpeed(value),
                builder: (context, {required pressed}) => Container(
                  // All of the bar's height takes the tap.
                  margin: const EdgeInsets.symmetric(vertical: _speedGap),
                  constraints: const BoxConstraints(
                    minWidth: HitTarget.button + Space.x2,
                    minHeight: ReplayButton.height - 2 * _speedGap,
                    maxHeight: ReplayButton.height - 2 * _speedGap,
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: Space.x10),
                  decoration: BoxDecoration(
                    color: value == speed ? Colors.white : null,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    name,
                    textScaler: TextScaler.noScaling,
                    style:
                        GameType.body(
                          FontSizes.body,
                          weight: GameFonts.extraBold,
                        ).copyWith(
                          color: value == speed
                              ? GameColors.goldInk
                              : Colors.white.withValues(alpha: .8),
                        ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// `.rpend`: the replay is over, who won and what there is to do now.
class ReplayEnd extends StatelessWidget {
  const ReplayEnd({
    required this.title,
    required this.detail,
    required this.actions,
    super.key,
  });

  final String title;
  final String detail;

  /// Two buttons with their words.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final isLow = box.maxHeight < ReplayButton.height + 20;
      final texts = Semantics(
        liveRegion: true,
        child: Text.rich(
          TextSpan(
            text: title,
            style: GameType.display(19),
            children: [
              TextSpan(
                text: isLow ? '\n$detail' : '  $detail',
                style: GameType.body(FontSizes.base, weight: GameFonts.bold),
              ),
            ],
          ),
          maxLines: isLow ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          textScaler: TextScaler.noScaling,
          style: const TextStyle(color: Colors.white),
        ),
      );
      final buttons = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [for (final action in actions) Expanded(child: action)],
      );
      return isLow
          ? Row(
              spacing: Space.x8,
              children: [
                Expanded(
                  flex: 2,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: texts,
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: SizedBox(height: ReplayButton.height, child: buttons),
                ),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(height: 22, child: FittedBox(child: texts)),
                SizedBox(height: ReplayButton.height, child: buttons),
              ],
            );
    },
  );
}

/// `.rpwm`: whose video it is, in place of the buttons. At the end who won.
class ReplayMark extends StatelessWidget {
  const ReplayMark({
    required this.title,
    required this.detail,
    this.progress,
    super.key,
  });

  final String title;
  final String detail;

  /// Null at the end.
  final ReplayProgress? progress;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: SizedBox(
      width: MediaQuery.sizeOf(context).width - 2 * Space.x12,
      child: Column(
        children: [
          if (progress case final progress?)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.x8),
              child: progress,
            ),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                GameType.display(progress == null ? FontSizes.h2 : FontSizes.h3)
                    .copyWith(
                      color: progress == null ? GameColors.gold : Colors.white,
                    ),
          ),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GameType.body(
              FontSizes.label,
              weight: GameFonts.bold,
            ).copyWith(color: Colors.white.withValues(alpha: .8)),
          ),
        ],
      ),
    ),
  );
}
