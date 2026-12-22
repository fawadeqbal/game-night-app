import 'package:flutter/widgets.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/src/tokens/motion.dart';

/// A number that runs up to [value], from [from] at first and from the old
/// number when [value] changes. A screen reader hears only where it ends.
class CountUp extends StatelessWidget {
  const CountUp(
    this.value, {
    this.from = 0,
    this.format = formatShort,
    this.style,
    super.key,
  });

  final int value;
  final int from;
  final String Function(int value) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final motion = Motion.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: (motion.isReduced ? value : from).toDouble(),
        end: value.toDouble(),
      ),
      duration: motion.countUp,
      curve: motion.countUpCurve,
      builder: (context, now, _) => Text(
        format(now.round()),
        semanticsLabel: format(value),
        textAlign: TextAlign.center,
        // The sign stays in front in every language.
        textDirection: TextDirection.ltr,
        style: style,
      ),
    );
  }
}
