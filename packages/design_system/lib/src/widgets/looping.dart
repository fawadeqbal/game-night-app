import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/tokens/motion.dart';

/// Gives [builder] an animation that goes round and round while it is on the
/// screen. It stands still at 0 with reduced motion.
class Looping extends StatefulWidget {
  const Looping({
    required this.period,
    required this.builder,
    this.isExtra = false,
    super.key,
  });

  final Duration period;

  /// Only pretty: it also stands still on a phone that draws less.
  final bool isExtra;
  final Widget Function(BuildContext context, Animation<double> turn) builder;

  @override
  State<Looping> createState() => _LoopingState();
}

class _LoopingState extends State<Looping> with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(vsync: this, duration: widget.period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Motion.of(context);
    if (motion.isReduced || (widget.isExtra && !motion.hasExtras)) {
      _turn
        ..stop()
        ..value = 0;
    } else if (!_turn.isAnimating) {
      unawaited(_turn.repeat());
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(child: widget.builder(context, _turn));
}
