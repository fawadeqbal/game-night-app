import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoSliverRefreshControl, RefreshIndicatorMode;
import 'package:gn_design_system/src/widgets/rolling_dice.dart';
import 'package:material_ui/material_ui.dart';

/// Content that asks again when it is pulled down: the dice come out above it,
/// turn with the finger, and roll until [onRefresh] is done.
class PullToRefresh extends StatelessWidget {
  const PullToRefresh({
    required this.onRefresh,
    required this.sliver,
    this.top = 0,
    this.clipBehavior = Clip.hardEdge,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final Widget sliver;

  /// How much of the top a bar covers.
  final double top;
  final Clip clipBehavior;

  static const double _room = 60;
  static const double _far = 90;

  /// Long enough to be seen, also when the answer is there at once.
  static const _least = Duration(milliseconds: 700);

  Future<void> _refresh() =>
      Future.wait([onRefresh(), Future<void>.delayed(_least)]);

  @override
  Widget build(BuildContext context) => CustomScrollView(
    clipBehavior: clipBehavior,
    // It can always be pulled, also when everything fits.
    physics: const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    ),
    slivers: [
      CupertinoSliverRefreshControl(
        onRefresh: _refresh,
        refreshTriggerPullDistance: _far,
        refreshIndicatorExtent: _room,
        builder: (context, mode, pulled, _, _) =>
            _Dice(mode: mode, pulled: pulled, top: top),
      ),
      sliver,
    ],
  );
}

class _Dice extends StatelessWidget {
  const _Dice({required this.mode, required this.pulled, required this.top});

  final RefreshIndicatorMode mode;
  final double pulled;
  final double top;

  @override
  Widget build(BuildContext context) {
    final isRolling = switch (mode) {
      RefreshIndicatorMode.armed || RefreshIndicatorMode.refresh => true,
      _ => false,
    };
    final share = pulled / PullToRefresh._far;
    return Transform.translate(
      offset: Offset(0, top),
      child: Center(
        child: Opacity(
          opacity: isRolling ? 1 : share.clamp(0, 1),
          child: Transform.scale(
            // They never leave the room there is for them.
            scale: math.min(1, pulled / PullToRefresh._room),
            child: Semantics(
              label: isRolling
                  ? MaterialLocalizations.of(context)
                        .refreshIndicatorSemanticLabel
                  : null,
              liveRegion: isRolling,
              child: RollingDice(turn: isRolling ? null : share % 1),
            ),
          ),
        ),
      ),
    );
  }
}
