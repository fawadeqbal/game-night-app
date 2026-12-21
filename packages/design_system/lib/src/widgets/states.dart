import 'dart:async';

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/game_button.dart';
import 'package:material_ui/material_ui.dart';

/// `.state`: what a card shows instead of its content when there is
/// nothing yet, something failed or the phone is offline. Every screen
/// uses this one panel.
class StatePanel extends StatelessWidget {
  const StatePanel({
    required this.icon,
    required this.message,
    this.isError = false,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final Widget icon;

  /// What happened, and what to do about it.
  final String message;

  /// Shows [message] in the error colour, and reads it out at once.
  final bool isError;

  /// The way out, such as "Try again". Shown when both are set.
  final String? actionLabel;
  final VoidCallback? onAction;

  static const double iconSize = 34;
  static const double maxTextWidth = 300;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final label = actionLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: Space.x10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x6,
        children: [
          ExcludeSemantics(
            child: IconTheme.merge(
              data: IconThemeData(color: c.muted, size: iconSize),
              child: icon,
            ),
          ),
          Semantics(
            liveRegion: isError,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxTextWidth),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: GameType.body(
                  FontSizes.base,
                  weight: GameFonts.bold,
                ).copyWith(color: isError ? c.bad : c.muted),
              ),
            ),
          ),
          if (label != null && onAction != null)
            Padding(
              padding: const EdgeInsets.only(top: Space.x4),
              child: GameButton(
                label: label,
                onPressed: onAction,
                compact: true,
              ),
            ),
        ],
      ),
    );
  }
}

/// `.sk`: a soft block that fades to 45% and back, in the shape of what is
/// still loading.
class Skeleton extends StatefulWidget {
  const Skeleton({required this.height, this.radius = 16, super.key});

  final double height;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Motion.of(context);
    if (motion.isReduced) {
      _pulse
        ..stop()
        ..value = 0;
    } else {
      _pulse.duration = motion.skeleton;
      if (!_pulse.isAnimating) unawaited(_pulse.repeat(reverse: true));
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _pulse
        .drive(CurveTween(curve: Curves.easeInOut))
        .drive(Tween(begin: 1, end: .45)),
    child: Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: GameColors.of(context).soft,
        borderRadius: BorderRadius.circular(widget.radius),
      ),
    ),
  );
}
