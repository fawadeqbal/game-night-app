import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/game/die.dart';
import 'package:gn_design_system/src/looks/worn_dice.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.logo`: the game's name as its title. The name stays as it is in every
/// language.
class GameLogo extends StatelessWidget {
  const GameLogo({required this.size, this.isSmall = false, super.key});

  final double size;

  /// With the thinner shadow of the home screen.
  final bool isSmall;

  static const _black = Color(0xFF000000);

  @override
  Widget build(BuildContext context) {
    final felt = GameColors.of(context).felt;
    final style = GameType.display(size).copyWith(
      height: .88,
      color: GameColors.onFelt,
      shadows: isSmall
          ? [
              cssTextShadow(10, 20, const Color(0x40000000)),
              cssTextShadow(6, 0, const Color(0x38000000)),
              cssTextShadow(3, 0, mixOklab(felt, _black, .6)),
            ]
          : [
              cssTextShadow(14, 30, const Color(0x4D000000)),
              cssTextShadow(8, 0, const Color(0x40000000)),
              cssTextShadow(4, 0, mixOklab(felt, _black, .6)),
            ],
    );
    return Semantics(
      header: true,
      label: 'Game Night',
      excludeSemantics: true,
      child: Transform.rotate(
        angle: -3 * math.pi / 180,
        child: IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Game',
                textAlign: TextAlign.center,
                textScaler: TextScaler.noScaling,
                style: style,
              ),
              Padding(
                padding: EdgeInsets.only(left: size * .6),
                child: Text(
                  'Night',
                  textAlign: TextAlign.center,
                  textScaler: TextScaler.noScaling,
                  style: style.copyWith(color: GameColors.gold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.cube.idle` in `.dice2`: a die that turns slowly and bobs. It stands
/// still with reduced motion.
class IdleDie extends StatefulWidget {
  const IdleDie({required this.size, this.isSecond = false, super.key});

  final double size;

  /// Turns the other way and slower, half a bob behind.
  final bool isSecond;

  @override
  State<IdleDie> createState() => _IdleDieState();
}

class _IdleDieState extends State<IdleDie> with TickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: Duration(seconds: widget.isSecond ? 11 : 9),
  );
  late final _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
    value: widget.isSecond ? .5 : 0,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!Motion.of(context).hasExtras) {
      _turn
        ..stop()
        ..value = .12;
      _bob
        ..stop()
        ..value = 0;
    } else if (!_turn.isAnimating) {
      _turn.repeat();
      _bob.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    _bob.dispose();
    super.dispose();
  }

  /// `@keyframes bob`: 10 px up halfway, each half on ease-in-out.
  double get _height {
    final t = _bob.value;
    return -10 * Curves.easeInOut.transform(t < .5 ? t * 2 : 2 - t * 2);
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_turn, _bob]),
        builder: (context, _) => Transform.translate(
          offset: Offset(0, _height),
          child: CustomPaint(
            painter: DiePainter(
              sharpness: MediaQuery.devicePixelRatioOf(context),
              skin: WornDice.of(context),
              turn: dieTurn(
                -22,
                360 * (widget.isSecond ? -1 : 1) * _turn.value,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// `.titlescr`: the name, two dice and a line under them.
class TitleScreen extends StatelessWidget {
  const TitleScreen({required this.line, super.key});

  final String line;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Column(
      children: [
        GameLogo(size: (width * .1).clamp(44, 64)),
        const Padding(
          padding: EdgeInsets.fromLTRB(14, 22, 14, 20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IdleDie(size: 64),
              SizedBox(width: 22),
              Padding(
                padding: EdgeInsets.only(top: 12),
                child: IdleDie(size: 64, isSecond: true),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            line,
            textAlign: TextAlign.center,
            style: GameType.body(
              FontSizes.base,
              weight: GameFonts.extraBold,
            ).copyWith(color: GameColors.onFelt.withValues(alpha: .9)),
          ),
        ),
      ],
    );
  }
}
