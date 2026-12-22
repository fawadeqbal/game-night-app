import 'dart:async';

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/glow.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/results/podium.dart';
import 'package:gn_design_system/src/results/podium_player.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// How the game went for whoever is looking.
enum ResultTone {
  /// Victory: a gold headline and glow.
  win,

  /// A tie: an accent glow.
  tie,

  /// Defeat or a lower place: dimmer.
  lose,

  /// Someone else's game: plain.
  watch,
}

/// The results banner (`.schero`): the game, the result in big letters, a
/// line under it and the podium.
class ResultHero extends StatefulWidget {
  const ResultHero({
    required this.tone,
    required this.headline,
    required this.gameName,
    required this.players,
    this.subline,
    this.gameArt,
    this.place,
    this.tag,
    this.chips = const [],
    this.footer,
    this.enter = false,
    super.key,
  });

  final ResultTone tone;
  final String headline;
  final String? subline;
  final String gameName;
  final Widget? gameArt;

  /// The room or tournament's name.
  final String? place;

  /// What kind of game it was, a `ResultTag`.
  final Widget? tag;

  /// In finishing order.
  final List<PodiumPlayer> players;

  /// `ResultChip`s under the podium.
  final List<Widget> chips;

  /// Under the chips, such as the pot.
  final Widget? footer;

  /// Plays the entrance: the title pops, the podium rises, avatars drop.
  final bool enter;

  @override
  State<ResultHero> createState() => _ResultHeroState();
}

class _ResultHeroState extends State<ResultHero>
    with SingleTickerProviderStateMixin {
  late final _entrance = AnimationController(vsync: this);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final motion = Motion.of(context);
    if (widget.enter && !motion.isReduced) {
      _entrance.duration = motion.resultEntrance;
      unawaited(_entrance.forward());
    } else {
      _entrance.value = 1;
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return CustomPaint(
      painter: OutsideShadows(
        radius: _HeroPainter.radius,
        shadows: [
          cssShadow(0, 14, 30, const Color(0x40000000)),
          cssShadow(0, 4, 0, mixOklab(c.felt, _HeroPainter.black, .6)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_HeroPainter.radius),
        child: CustomPaint(
          painter: _HeroPainter(widget.tone, c),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Top(widget),
                const SizedBox(height: 10),
                _Headline(
                  widget.headline,
                  tone: widget.tone,
                  entrance: _entrance,
                ),
                // 2 px, less what Flutter's whole-pixel line height adds.
                const SizedBox(height: 1),
                if (widget.subline != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 3.5),
                    child: Opacity(
                      opacity: GameColors.onFeltSoft,
                      child: Center(
                        child: Text(
                          widget.subline!,
                          textAlign: TextAlign.center,
                          style: GameType.body(
                            15,
                            weight: GameFonts.extraBold,
                          ).copyWith(color: GameColors.onFelt),
                        ),
                      ),
                    ),
                  ),
                // The web's margins above the podium collapse to the larger.
                SizedBox(height: widget.subline == null ? 6 : 4),
                Podium(players: widget.players, entrance: _entrance),
                if (widget.chips.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: widget.chips,
                  ),
                ],
                if (widget.footer != null) ...[
                  const SizedBox(height: 12),
                  Center(child: widget.footer),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Top extends StatelessWidget {
  const _Top(this.hero);

  final ResultHero hero;

  @override
  Widget build(BuildContext context) {
    final shade = GameColors.of(context).shade;
    // Beside large words the tag would leave no room for them.
    final isLarge = MediaQuery.textScalerOf(context).scale(10) > 14;
    final names = Row(
      spacing: 10,
      children: [
        if (hero.gameArt != null)
          Container(
            width: 52,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: shade.withValues(alpha: .45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: hero.gameArt,
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hero.gameName,
                style: GameType.body(
                  15,
                  weight: GameFonts.black,
                  height: 1.2,
                ).copyWith(color: GameColors.onFelt),
              ),
              if (hero.place != null)
                Opacity(
                  opacity: GameColors.onFeltSoft,
                  child: Text(
                    hero.place!,
                    maxLines: isLarge ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: GameType.body(
                      13,
                      weight: GameFonts.extraBold,
                    ).copyWith(color: GameColors.onFelt),
                  ),
                ),
            ],
          ),
        ),
        if (!isLarge) ?hero.tag,
      ],
    );
    if (!isLarge || hero.tag == null) return names;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [names, hero.tag!],
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline(this.text, {required this.tone, required this.entrance});

  final String text;
  final ResultTone tone;
  final Animation<double> entrance;

  @override
  Widget build(BuildContext context) {
    final win = tone == ResultTone.win;
    final width = MediaQuery.sizeOf(context).width;
    // `rspop`: .5 s of the .95 s entrance, with a little overshoot.
    final pop = entrance.drive(
      CurveTween(
        curve: const Interval(0, .5 / .95, curve: Cubic(.2, 1.4, .4, 1)),
      ),
    );
    return AnimatedBuilder(
      animation: pop,
      builder: (context, child) => Opacity(
        opacity: pop.value.clamp(0, 1),
        child: Transform.scale(scale: .4 + .6 * pop.value, child: child),
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: GameType.display((width * .11).clamp(38.0, 56.0)).copyWith(
            color: switch (tone) {
              ResultTone.win => GameColors.gold,
              ResultTone.lose => GameColors.onFelt.withValues(alpha: .88),
              _ => GameColors.onFelt,
            },
            shadows: [
              if (win)
                Shadow(
                  offset: const Offset(0, 6),
                  blurRadius: cssShadow(0, 6, 18, _soft).blurRadius,
                  color: _soft,
                ),
              Shadow(
                offset: const Offset(0, 3),
                color: win ? GameColors.goldEdge : _hard,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _soft = Color(0x4D000000);
  static const _hard = Color(0x40000000);
}

/// The banner's background for each tone, in the board's own colours.
class _HeroPainter extends CustomPainter {
  const _HeroPainter(this.tone, this.colors);

  final ResultTone tone;
  final GameColors colors;

  static const double radius = 26;
  static const black = Color(0xFF000000);
  static const _rim = Color(0x1AFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final GameColors(:felt, :felt2, :accent) = colors;
    final lose = tone == ResultTone.lose;
    canvas.drawRect(
      box,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: lose
              ? [mixOklab(felt2, black, .85), mixOklab(felt, black, .85)]
              : [mixOklab(felt2, black, .62), felt],
        ).createShader(box),
    );
    if (lose) {
      // The light from the top. The web's percentages add up to less than 100,
      // which CSS scales up and makes that much see-through.
      paintGlow(
        canvas,
        size,
        center: const Offset(.5, 0),
        radius: const Size(.9, .7),
        color: _partial(felt2, .7, black, .1),
        reach: .7,
      );
    }
    final glow = switch (tone) {
      ResultTone.win => (GameColors.gold, .26),
      ResultTone.tie => (accent, .26),
      _ => null,
    };
    if (glow != null) {
      paintGlow(
        canvas,
        size,
        center: const Offset(.5, .18),
        radius: const Size(.8, .6),
        color: glow.$1.withValues(alpha: glow.$2),
        reach: .7,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        box.deflate(.5),
        const Radius.circular(radius - .5),
      ),
      Paint()
        ..color = _rim
        ..style = PaintingStyle.stroke,
    );
  }

  /// `color-mix(in oklab, a X%, b Y%)` with X + Y under 100%.
  static Color _partial(Color a, double x, Color b, double y) {
    final sum = x + y;
    return mixOklab(a, b, x / sum).withValues(alpha: sum);
  }

  @override
  bool shouldRepaint(_HeroPainter old) =>
      old.tone != tone || old.colors != colors;
}
