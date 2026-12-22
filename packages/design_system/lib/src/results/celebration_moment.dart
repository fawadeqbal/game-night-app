import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/match/coin_flights.dart';
import 'package:gn_design_system/src/results/celebration_art.dart';
import 'package:gn_design_system/src/results/confetti.dart';
import 'package:gn_design_system/src/results/count_up.dart';
import 'package:gn_design_system/src/results/moment_parts.dart';
import 'package:gn_design_system/src/results/rewards_card.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/game_button.dart';
import 'package:material_ui/material_ui.dart';

/// Fades a [CelebrationMoment] in over everything.
Future<T?> showCelebration<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => Navigator.of(context, rootNavigator: true).push(
  PageRouteBuilder<T>(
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
    this.winnings,
    this.onCollect,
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

  /// Coins to collect: the button sends them flying to the [balance], and
  /// only then is [onAction] called.
  final int? winnings;

  /// The gold button, such as "Collect".
  final String action;
  final VoidCallback onAction;

  /// Collects the prizes, before any coin flies. When it answers false the
  /// button can be tried again.
  final Future<bool> Function()? onCollect;

  /// On the button while [onCollect] runs.
  final String? busyLabel;
  final String? shareLabel;
  final VoidCallback? onShare;

  /// Only for a win.
  final bool hasConfetti;

  @override
  State<CelebrationMoment> createState() => _CelebrationMomentState();
}

class _CelebrationMomentState extends State<CelebrationMoment>
    with TickerProviderStateMixin {
  late final _entrance = AnimationController(vsync: this);

  final _art = GlobalKey();
  final _corner = GlobalKey();
  late final List<CoinFlight> _flights = CoinFlight.waves(
    [_art],
    _corner,
    coins: 14,
    gap: const Duration(milliseconds: 55),
  );
  late final Duration _toFly = CoinFlight.endOf(_flights) + _rest;
  late final _flying = AnimationController(vsync: this, duration: _toFly)
    ..addStatusListener((status) => status.isCompleted ? _done() : null);

  /// To see the new balance.
  static const _rest = Duration(milliseconds: 700);
  bool _started = false;
  bool _isBusy = false;
  bool _isCollected = false;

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
    _flying.dispose();
    super.dispose();
  }

  void _done() => widget.onAction();

  Future<void> _act() async {
    if (_isBusy || _flying.isAnimating) return;
    if (widget.onCollect case final collect? when !_isCollected) {
      setState(() => _isBusy = true);
      final isCollected = await collect();
      if (!mounted) return;
      setState(() => _isBusy = false);
      if (!isCollected) return;
      _isCollected = true;
    }
    if (widget.winnings == null || widget.balance == null) return _done();
    Motion.of(context).isReduced ? _done() : unawaited(_flying.forward());
  }

  /// The coins that are there already count.
  int _balance(int before) {
    final landed = CoinFlight.landed(_flights, _toFly * _flying.value);
    return before + (widget.winnings ?? 0) * landed ~/ _flights.length;
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    // Large words would run into the balance.
    final isLarge = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final padding =
        insets +
        const EdgeInsets.all(Space.x18) +
        EdgeInsets.only(
          top: isLarge && widget.balance != null ? HitTarget.button : 0,
        );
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
                padding: padding,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: box.maxHeight - padding.vertical,
                  ),
                  child: Center(
                    child: MomentPop(
                      _entrance,
                      from: 0,
                      child: _Words(
                        widget,
                        _entrance,
                        art: _art,
                        isBusy: _isBusy,
                        onAct: () => unawaited(_act()),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.balance case final balance?)
              PositionedDirectional(
                top: insets.top + Space.x16,
                end: Space.x16 + insets.right,
                child: AnimatedBuilder(
                  key: _corner,
                  animation: _flying,
                  builder: (context, _) => MomentBalance(
                    _balance(balance),
                    runs: widget.winnings == null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    final moment = widget.winnings == null
        ? page
        : CoinFlights(
            animation: _flying,
            time: _toFly,
            flights: _flights,
            child: page,
          );
    return widget.hasConfetti ? Confetti(child: moment) : moment;
  }
}

class _Words extends StatelessWidget {
  const _Words(
    this.moment,
    this.entrance, {
    required this.art,
    required this.isBusy,
    required this.onAct,
  });

  final CelebrationMoment moment;
  final Animation<double> entrance;
  final GlobalKey art;
  final bool isBusy;
  final VoidCallback onAct;

  static const _gold = Color(0xFFFFD666);
  static const _goldDark = Color(0xFF8A5A12);
  static const _drop = Color(0x80000000);
  static const double _maxWidth = 330;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final button = GameButton(
      label: moment.action,
      kind: GameButtonKind.gold,
      busyLabel: isBusy ? moment.busyLabel ?? moment.action : null,
      onPressed: isBusy ? null : onAct,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x6,
        children: [
          MomentPop(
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
            child: ExcludeSemantics(key: art, child: moment.art),
          ),
          if (moment.winnings case final coins?)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: CountUp(
                coins,
                format: (now) => '+${formatFull(now)}',
                style:
                    GameType.display(
                      (width * .15).clamp(44.0, 64.0),
                      letterSpacing: 0,
                    ).copyWith(
                      height: 1,
                      color: GameColors.onFelt,
                      shadows: [cssTextShadow(4, 0, GameColors.goldEdge)],
                    ),
              ),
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
              child: isBusy ? button : MomentBeat(child: button),
            ),
          ),
          if (moment.shareLabel case final label?)
            MomentLink(label, onTap: moment.onShare),
        ],
      ),
    );
  }
}
