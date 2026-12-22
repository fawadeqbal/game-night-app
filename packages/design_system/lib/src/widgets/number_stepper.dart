import 'dart:async';

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.stepper`: a number with a button either side. Holding one keeps going.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    super.key,
  });

  /// What is counted, read out with the number.
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  static const double _numberSize = 42;
  static const double _numberWidth = 90;

  @override
  Widget build(BuildContext context) {
    void step(int by) => onChanged((value + by).clamp(min, max));
    return Semantics(
      container: true,
      label: label,
      value: '$value',
      increasedValue: '${(value + 1).clamp(min, max)}',
      decreasedValue: '${(value - 1).clamp(min, max)}',
      onIncrease: value < max ? () => step(1) : null,
      onDecrease: value > min ? () => step(-1) : null,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x12,
        children: [
          _Step('−', onStep: value > min ? () => step(-1) : null),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _numberWidth),
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: GameType.display(
                _numberSize,
                letterSpacing: 0,
              ).copyWith(color: GameColors.of(context).ink),
            ),
          ),
          _Step('+', onStep: value < max ? () => step(1) : null),
        ],
      ),
    );
  }
}

class _Step extends StatefulWidget {
  const _Step(this.sign, {required this.onStep});

  final String sign;

  /// Null at the end of the range.
  final VoidCallback? onStep;

  @override
  State<_Step> createState() => _StepState();
}

class _StepState extends State<_Step> {
  static const double _size = 52;
  static const double _signSize = 26;
  static const _repeat = Duration(milliseconds: 90);

  Timer? _held;

  void _stop() {
    _held?.cancel();
    _held = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onStep,
      onLongPressStart: (_) =>
          _held = Timer.periodic(_repeat, (_) => widget.onStep?.call()),
      onLongPressEnd: (_) => _stop(),
      onLongPressCancel: _stop,
      child: Opacity(
        opacity: widget.onStep == null ? .5 : 1,
        child: Container(
          width: _size,
          height: _size,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.line, shape: BoxShape.circle),
          child: Text(
            widget.sign,
            textScaler: TextScaler.noScaling,
            style: GameType.body(
              _signSize,
              weight: GameFonts.extraBold,
              height: 1,
            ).copyWith(color: c.ink),
          ),
        ),
      ),
    );
  }
}
