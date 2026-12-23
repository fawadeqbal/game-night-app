import 'dart:math' as math;

import 'package:gn_design_system/src/brand/title_mark.dart';
import 'package:gn_design_system/src/color/glow.dart';
import 'package:gn_design_system/src/game/die.dart';
import 'package:gn_design_system/src/home/home_metrics.dart';
import 'package:gn_design_system/src/looks/worn_dice.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.home .scene`: the name over two dice, in whatever room is left. A tap
/// rolls the dice for fun.
class HomeScene extends StatelessWidget {
  const HomeScene({required this.diceLabel, this.onRoll, super.key});

  /// Read out for the dice.
  final String diceLabel;

  /// For the sound and buzz of a roll.
  final VoidCallback? onRoll;

  /// Under this the dice are too small to see and to tap.
  static const double _least = 110;

  @override
  Widget build(BuildContext context) {
    final m = HomeMetrics.of(context);
    return LayoutBuilder(
      builder: (context, box) => box.maxHeight < _least
          ? const SizedBox.shrink()
          : CustomPaint(
              painter: const _ScenePainter(),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: m.sceneGap,
                    children: [
                      GameLogo(size: m.logo, isSmall: true),
                      _FunDice(metrics: m, label: diceLabel, onRoll: onRoll),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

/// `.scene::before`: warm light behind the dice.
class _ScenePainter extends CustomPainter {
  const _ScenePainter();

  @override
  void paint(Canvas canvas, Size size) => paintGlow(
    canvas,
    size,
    center: const Offset(.5, .55),
    radius: const Size(.5, .6),
    color: const Color(0x47FFDC96),
    reach: .7,
  );

  @override
  bool shouldRepaint(_ScenePainter old) => false;
}

class _FunDice extends StatefulWidget {
  const _FunDice({required this.metrics, required this.label, this.onRoll});

  final HomeMetrics metrics;
  final String label;
  final VoidCallback? onRoll;

  @override
  State<_FunDice> createState() => _FunDiceState();
}

class _FunDiceState extends State<_FunDice> {
  static final _random = math.Random();

  /// What was rolled. Null while the dice idle.
  (int, int)? _faces;

  int _throw() => 1 + _random.nextInt(6);

  void _roll() {
    widget.onRoll?.call();
    if (_faces == null) {
      // Lands from a face it shows, so there is something to roll from.
      setState(() => _faces = (1, 1));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _faces = (_throw(), _throw()));
      });
      return;
    }
    setState(() => _faces = (_throw(), _throw()));
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.metrics;
    final faces = _faces;
    final skin = WornDice.of(context);
    return Pressable(
      label: widget.label,
      onTap: _roll,
      builder: (context, {required pressed}) => Container(
        // Easy to hit on the smallest screens too.
        constraints: const BoxConstraints(minHeight: 48),
        padding: EdgeInsets.fromLTRB(Space.x8, Space.x2, Space.x8, m.diceFoot),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: m.diceGap,
          children: [
            if (faces == null)
              IdleDie(size: m.die)
            else
              Die(value: faces.$1, size: m.die, skin: skin),
            Padding(
              padding: EdgeInsets.only(top: m.diceDrop),
              child: faces == null
                  ? IdleDie(size: m.die, isSecond: true)
                  : Die(value: faces.$2, size: m.die, skin: skin),
            ),
          ],
        ),
      ),
    );
  }
}
