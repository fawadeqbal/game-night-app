import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/turn_color.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// How something that just happened jumps out of the board.
enum PopKind {
  /// Points: they rise and fade.
  points(1300),

  /// More points than usual: the same in gold.
  goldPoints(1300),

  /// Something big: it bounces in.
  big(1500),

  /// Something good, in green: it bounces in the same way.
  lift(1500),

  /// Something bad: stamped across the board.
  stamp(1500);

  const PopKind(this._ms);

  final int _ms;

  Duration get time => Duration(milliseconds: _ms);
}

/// What a [BoardPop] says.
@immutable
final class PopText {
  const PopText(this.text, this.kind, {this.detail});

  final String text;
  final PopKind kind;
  final String? detail;
}

/// `.pop`: something that just happened, over the board for a moment. It is
/// for the eyes only: the board says the same in words below. A new [id] plays
/// it again.
class BoardPop extends StatefulWidget {
  const BoardPop({required this.id, required this.pop, super.key});

  final Object? id;

  /// Null shows nothing.
  final PopText? pop;

  @override
  State<BoardPop> createState() => _BoardPopState();
}

class _BoardPopState extends State<BoardPop>
    with SingleTickerProviderStateMixin {
  /// It is the time to read, so it is as long with reduced motion.
  late final _time = AnimationController(
    vsync: this,
    value: 1,
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void initState() {
    super.initState();
    _play();
  }

  @override
  void didUpdateWidget(BoardPop old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id || (old.pop == null && widget.pop != null)) _play();
  }

  void _play() {
    final pop = widget.pop;
    if (pop == null) return;
    _time.duration = pop.kind.time;
    unawaited(_time.forward(from: 0));
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pop = widget.pop;
    if (pop == null) return const SizedBox.shrink();
    final isReduced = Motion.of(context).isReduced;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _time,
          child: Center(child: _PopBox(pop)),
          builder: (context, child) {
            final t = _time.value;
            if (t >= 1) return const SizedBox.shrink();
            final (opacity, scale, turn, up) = isReduced
                ? (1.0, 1.0, 0.0, 0.0)
                : switch (pop.kind) {
                    PopKind.points || PopKind.goldPoints => _rise(t),
                    PopKind.big || PopKind.lift => _boom(t),
                    PopKind.stamp => _stamp(t),
                  };
            return Opacity(
              opacity: opacity.clamp(0, 1),
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.translationValues(0, up, 0)
                  ..rotateZ(turn)
                  ..scaleByDouble(scale, scale, 1, 1),
                child: child,
              ),
            );
          },
        ),
      ),
    );
  }

  static double _part(double t, double from, double to, Curve curve) =>
      curve.transform(((t - from) / (to - from)).clamp(0, 1));

  /// Opacity, scale, turn and the way up, as `@keyframes rise`.
  static (double, double, double, double) _rise(double t) {
    if (t < .2) {
      final p = _part(t, 0, .2, Curves.easeOut);
      return (p, .6 + .5 * p, 0, 20 - 20 * p);
    }
    final p = _part(t, .2, 1, Curves.easeOut);
    // Readable for longer than on the web, where it is half gone at once.
    return (1 - _part(t, .5, 1, Curves.easeIn), 1.1 - .1 * p, 0, -90 * p);
  }

  /// `@keyframes boom`.
  static (double, double, double, double) _boom(double t) {
    const bounce = Cubic(.2, 1.4, .4, 1);
    if (t < .25) {
      final p = _part(t, 0, .25, bounce);
      return (p, .2 + .9 * p, 0, 0);
    }
    if (t < .8) return (1, 1.1 - .1 * _part(t, .25, .8, bounce), 0, 0);
    final p = _part(t, .8, 1, Curves.easeOut);
    return (1 - p, 1 + .05 * p, 0, 0);
  }

  /// `@keyframes stamp`.
  static (double, double, double, double) _stamp(double t) {
    const lean = -12 * math.pi / 180;
    final p = _part(t, 0, .18, Curves.easeOut);
    return (
      t < .8 ? p : 1 - _part(t, .8, 1, Curves.easeOut),
      2.2 - 1.2 * p,
      lean,
      0,
    );
  }
}

class _PopBox extends StatelessWidget {
  const _PopBox(this.pop);

  final PopText pop;

  static const _stampInk = Color(0xFFFF6B5B);
  static const _stampFill = Color(0xB3280509);
  static const _shade = Color(0xFF7A4F0A);
  static const _liftInk = Color(0xFFB9F0A0);
  static const _liftEdge = Color(0xFF6BBF59);
  static const _liftShade = Color(0xFF1F4A1A);

  @override
  Widget build(BuildContext context) {
    final shade = GameColors.of(context).shade;
    final width = MediaQuery.sizeOf(context).width;
    final isStamp = pop.kind == PopKind.stamp;
    final isLift = pop.kind == PopKind.lift;
    final isBig = isLift || pop.kind == PopKind.big;
    final size = switch (pop.kind) {
      PopKind.points || PopKind.goldPoints => (width * .12).clamp(56.0, 84.0),
      PopKind.big ||
      PopKind.lift when pop.text.length > 11 => (width * .08).clamp(34.0, 54.0),
      PopKind.big || PopKind.lift => (width * .09).clamp(40.0, 64.0),
      PopKind.stamp => (width * .09).clamp(38.0, 58.0),
    };
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: switch (pop.kind) {
        PopKind.stamp => const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 6,
        ),
        PopKind.big ||
        PopKind.lift => const EdgeInsets.fromLTRB(26, 14, 26, 12),
        _ => const EdgeInsets.fromLTRB(26, 8, 26, 12),
      },
      decoration: BoxDecoration(
        color: isStamp ? _stampFill : shade.withValues(alpha: isBig ? .9 : .8),
        borderRadius: BorderRadius.circular(isStamp ? 16 : 24),
        border: isStamp
            ? Border.all(color: _stampInk, width: 6)
            : isBig
            ? Border.all(color: isLift ? _liftEdge : GameColors.gold, width: 3)
            : null,
        boxShadow: isStamp
            ? null
            : [cssShadow(0, 10, 30, const Color(0x59000000))],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              pop.text,
              textScaler: TextScaler.noScaling,
              style: GameType.display(size, letterSpacing: 0).copyWith(
                height: 1.05,
                color: switch (pop.kind) {
                  PopKind.points => GameColors.onFelt,
                  PopKind.stamp => _stampInk,
                  PopKind.lift => _liftInk,
                  _ => GameColors.gold,
                },
                shadows: [
                  if (!isStamp)
                    Shadow(
                      offset: const Offset(0, 4),
                      color: isLift
                          ? _liftShade
                          : isBig
                          ? _shade
                          : const Color(0x4D000000),
                    ),
                ],
              ),
            ),
            if (pop.detail case final detail?)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  detail,
                  textScaler: TextScaler.noScaling,
                  style: GameType.body(
                    size * .34,
                    weight: GameFonts.black,
                    height: 1.2,
                  ).copyWith(color: GameColors.onFelt),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// `.tb`: whose turn it is now, across the board for a moment. A new [id]
/// shows it again.
class TurnBanner extends StatefulWidget {
  const TurnBanner({
    required this.id,
    required this.title,
    this.detail,
    this.isMine = false,
    this.turn,
    super.key,
  });

  /// Null shows nothing.
  final Object? id;
  final String title;
  final String? detail;
  final bool isMine;
  final TurnColor? turn;

  static const time = Duration(milliseconds: 1700);

  @override
  State<TurnBanner> createState() => _TurnBannerState();
}

class _TurnBannerState extends State<TurnBanner>
    with SingleTickerProviderStateMixin {
  late final _time = AnimationController(
    vsync: this,
    duration: TurnBanner.time,
    value: 1,
  );
  late TurnBanner _shown = widget;

  @override
  void initState() {
    super.initState();
    if (widget.id != null) unawaited(_time.forward(from: 0));
  }

  @override
  void didUpdateWidget(TurnBanner old) {
    super.didUpdateWidget(old);
    if (old.id == widget.id || widget.id == null) return;
    // What it said when it came up stays, whatever the board does meanwhile.
    _shown = widget;
    unawaited(_time.forward(from: 0));
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _time,
        child: _BannerBox(_shown),
        builder: (context, child) {
          final t = _time.value;
          if (t >= 1 || Motion.of(context).isReduced) {
            return const SizedBox.shrink();
          }
          final opacity = t < .15
              ? t / .15
              : t > .8
              ? (1 - t) / .2
              : 1.0;
          return Opacity(
            opacity: Curves.easeInOut.transform(opacity.clamp(0, 1)),
            child: child,
          );
        },
      ),
    ),
  );
}

class _BannerBox extends StatelessWidget {
  const _BannerBox(this.banner);

  final TurnBanner banner;

  @override
  Widget build(BuildContext context) {
    final shade = GameColors.of(context).shade;
    final width = MediaQuery.sizeOf(context).width;
    final fill = shade.withValues(alpha: .85);
    final none = shade.withValues(alpha: 0);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [none, fill, fill, none],
          stops: const [0, .15, .85, 1],
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            Text(
              banner.title,
              textScaler: TextScaler.noScaling,
              style:
                  GameType.display(
                    (width * .08).clamp(34.0, 52.0),
                    letterSpacing: 0,
                  ).copyWith(
                    height: 1.05,
                    color: banner.turn?.light ?? GameColors.onFelt,
                  ),
            ),
            if (banner.detail case final detail?)
              Text(
                detail,
                style: GameType.body(
                  FontSizes.base,
                  weight: GameFonts.extraBold,
                ).copyWith(color: GameColors.onFelt),
              ),
          ],
        ),
      ),
    );
  }
}
