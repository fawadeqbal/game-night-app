import 'dart:async';
import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/results/celebration_art.dart';
import 'package:gn_design_system/src/results/confetti.dart';
import 'package:gn_design_system/src/results/count_up.dart';
import 'package:gn_design_system/src/results/rewards_card.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:gn_design_system/src/widgets/game_button.dart';
import 'package:gn_design_system/src/widgets/looping.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// Fades a [CelebrationMoment] in over everything.
Future<void> showCelebration(
  BuildContext context, {
  required WidgetBuilder builder,
}) => Navigator.of(context, rootNavigator: true).push(
  PageRouteBuilder<void>(
    opaque: false,
    transitionDuration: Motion.of(context).glow,
    reverseTransitionDuration: Motion.of(context).glow,
    pageBuilder: (context, _, _) =>
        Material(type: MaterialType.transparency, child: builder(context)),
    transitionsBuilder: (context, shown, _, child) =>
        FadeTransition(opacity: shown, child: child),
  ),
);

/// The whole screen for something big (`.pwin`): a trophy, a team's win or a
/// new level, with everything it paid. Every game and tournament uses this
/// one. With reduced motion it stands still and says the same.
class CelebrationMoment extends StatefulWidget {
  const CelebrationMoment({
    required this.headline,
    required this.art,
    required this.title,
    required this.action,
    required this.onAction,
    this.subline,
    this.rewards = const [],
    this.balance,
    this.busyLabel,
    this.shareLabel,
    this.onShare,
    this.hasConfetti = true,
    super.key,
  });

  /// The gold words on top ("Champion!").
  final String headline;

  /// A `TrophyArt` or a `LevelArt`.
  final Widget art;

  /// What was won, such as the tournament's name.
  final String title;
  final String? subline;

  /// `RewardTile`s.
  final List<Widget> rewards;

  /// The player's coins, in the corner. A new number runs up from the old one.
  final int? balance;

  /// The gold button, such as "Collect".
  final String action;
  final VoidCallback onAction;

  /// Set while the prizes are being collected.
  final String? busyLabel;
  final String? shareLabel;
  final VoidCallback? onShare;

  /// Only for a win.
  final bool hasConfetti;

  @override
  State<CelebrationMoment> createState() => _CelebrationMomentState();
}

class _CelebrationMomentState extends State<CelebrationMoment>
    with SingleTickerProviderStateMixin {
  late final _entrance = AnimationController(vsync: this);
  bool _started = false;

  static const _light = Color(0xE6522406);
  static const _dark = Color(0xF5080302);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final motion = Motion.of(context);
    if (motion.isReduced) {
      _entrance.value = 1;
    } else {
      _entrance.duration = motion.momentEntrance;
      unawaited(_entrance.forward());
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final page = Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: widget.headline,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -.22),
            radius: 1.1,
            colors: [_light, _dark],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const MomentRays(),
            LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: insets + const EdgeInsets.all(Space.x18),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: box.maxHeight - insets.vertical - 2 * Space.x18,
                  ),
                  child: Center(
                    child: _Pop(
                      _entrance,
                      from: 0,
                      child: _Words(widget, _entrance),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.balance case final balance?)
              PositionedDirectional(
                top: insets.top + Space.x16,
                end: Space.x16 + insets.right,
                child: _Balance(balance),
              ),
          ],
        ),
      ),
    );
    return widget.hasConfetti ? Confetti(child: page) : page;
  }
}

class _Words extends StatelessWidget {
  const _Words(this.moment, this.entrance);

  final CelebrationMoment moment;
  final Animation<double> entrance;

  static const _gold = Color(0xFFFFD666);
  static const _goldDark = Color(0xFF8A5A12);
  static const _drop = Color(0x80000000);
  static const double _maxWidth = 330;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isBusy = moment.busyLabel != null;
    final button = GameButton(
      label: moment.action,
      kind: GameButtonKind.gold,
      busyLabel: moment.busyLabel,
      onPressed: isBusy ? null : moment.onAction,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x6,
        children: [
          _Pop(
            entrance,
            from: .14,
            child: Text(
              moment.headline,
              textAlign: TextAlign.center,
              style:
                  GameType.display(
                    (width * .08).clamp(28.0, 40.0),
                    letterSpacing: 0,
                  ).copyWith(
                    height: 1.05,
                    color: _gold,
                    shadows: [
                      cssTextShadow(10, 24, _drop),
                      cssTextShadow(3, 0, _goldDark),
                    ],
                  ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: Space.x6, bottom: 2),
            child: ExcludeSemantics(child: moment.art),
          ),
          Text(
            moment.title,
            textAlign: TextAlign.center,
            style: GameType.display(
              24,
              letterSpacing: 0,
            ).copyWith(height: 1.15, color: GameColors.onFelt),
          ),
          if (moment.subline case final subline?)
            Opacity(
              opacity: GameColors.onFeltSoft,
              child: Text(
                subline,
                textAlign: TextAlign.center,
                style: GameType.body(
                  15,
                  weight: GameFonts.black,
                ).copyWith(color: GameColors.onFelt),
              ),
            ),
          if (moment.rewards.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: Space.x10),
              child: RewardGrid(moment.rewards),
            ),
          Padding(
            padding: const EdgeInsets.only(top: Space.x12),
            child: SizedBox(
              width: 220,
              child: isBusy ? button : _Beat(child: button),
            ),
          ),
          if (moment.shareLabel case final label?)
            _Link(label, onTap: moment.onShare),
        ],
      ),
    );
  }
}

/// `pwpop`: in from small and low, a little too far, and back.
class _Pop extends StatelessWidget {
  const _Pop(this.entrance, {required this.from, required this.child});

  final Animation<double> entrance;

  /// The part of the entrance to wait.
  final double from;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final at = entrance.drive(
      CurveTween(
        curve: Interval(
          from,
          math.min(1, from + .86),
          curve: Motion.of(context).momentCurve,
        ),
      ),
    );
    return AnimatedBuilder(
      animation: at,
      builder: (context, child) => Opacity(
        opacity: at.value.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, 30 * (1 - at.value)),
          child: Transform.scale(scale: .4 + .6 * at.value, child: child),
        ),
      ),
      child: child,
    );
  }
}

/// The button asks to be tapped (`pwpulse`).
class _Beat extends StatelessWidget {
  const _Beat({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Looping(
    period: Motion.of(context).momentBeat,
    builder: (context, turn) => AnimatedBuilder(
      animation: turn,
      builder: (context, child) => Transform.scale(
        scale: 1 + .03 * (1 - math.cos(turn.value * 2 * math.pi)),
        child: child,
      ),
      child: child,
    ),
  );
}

class _Link extends StatelessWidget {
  const _Link(this.label, {this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onTap: onTap,
    builder: (context, {required pressed}) => Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: Space.x18),
      alignment: Alignment.center,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: GameType.body(FontSizes.base, weight: GameFonts.black).copyWith(
          color: GameColors.onFelt,
          decoration: TextDecoration.underline,
          decorationColor: GameColors.onFelt,
        ),
      ),
    ),
  );
}

/// The player's coins in the corner (`.pwbal`).
class _Balance extends StatelessWidget {
  const _Balance(this.coins);

  final int coins;

  static const _fill = Color(0x73000000);
  static const _ring = Color(0x80FFD666);

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _fill,
      borderRadius: BorderRadius.circular(Radii.pill),
      border: Border.all(color: _ring, width: 2),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 14, 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x6,
        children: [
          const CoinIcon(size: 28),
          CountUp(
            coins,
            from: coins,
            style: GameType.display(
              20,
              letterSpacing: 0,
            ).copyWith(color: GameColors.onFelt),
          ),
        ],
      ),
    ),
  );
}
