import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/results/celebration_art.dart';
import 'package:gn_design_system/src/results/crown.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.thero`: the tournament on its wood, with the cup.
class TournamentHero extends StatelessWidget {
  const TournamentHero({
    required this.name,
    required this.about,
    required this.tags,
    required this.note,
    super.key,
  });

  final String name;

  /// The game and its rules.
  final String about;
  final List<Widget> tags;

  /// How many are in it, and who runs it.
  final String note;

  static const _ink = Color(0xFFF7E2B5);

  static TextStyle _text(double size) => GameType.body(
    size,
    weight: GameFonts.extraBold,
    height: 1.35,
  ).copyWith(color: _ink);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x16,
        vertical: Space.x14,
      ),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topLeft,
          radius: 1.4,
          colors: [c.trophyHi, c.trophy],
          stops: const [0, .6],
        ),
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: GameColors.goldEdge, width: 2),
        boxShadow: Shadows.card,
      ),
      child: Row(
        spacing: Space.x14,
        children: [
          if (!isLargeText(context)) const CupArt(64),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.x4,
              children: [
                Text(about, style: _text(FontSizes.label)),
                Semantics(
                  header: true,
                  child: Text(
                    name,
                    style: GameType.display(FontSizes.h1L, letterSpacing: 0)
                        .copyWith(
                          color: GameColors.gold,
                          shadows: const [
                            Shadow(
                              color: Color(0x59000000),
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                  ),
                ),
                Wrap(
                  spacing: Space.x8,
                  runSpacing: Space.x4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ...tags,
                    Text(note, style: _text(FontSizes.label)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// `.stages`: the stages of a tournament from sign-up to the champion, on the
/// felt. The ones before [now] are done.
class StageTrack extends StatelessWidget {
  const StageTrack(this.stages, {required this.now, super.key});

  final List<String> stages;

  /// Which one it is at, from 0.
  final int now;

  static const double _dot = 20;
  static const double _line = 3;
  static const double _least = 66;
  static const double _soft = .75;

  @override
  Widget build(BuildContext context) {
    final least = MediaQuery.textScalerOf(context).scale(_least);
    return Semantics(
      container: true,
      label: stages[now],
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, box) {
            final each = (box.maxWidth / stages.length)
                .clamp(least, double.infinity)
                .floorToDouble();
            final hidden = (each * stages.length - box.maxWidth).clamp(
              0.0,
              double.infinity,
            );
            // The one it is at in the middle, and again when that changes.
            return _FromHere(
              (each * (now + .5) - box.maxWidth / 2).clamp(0.0, hidden),
              key: ValueKey(now),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (at, name) in stages.indexed)
                    SizedBox(width: each, child: _stage(name, at)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _stage(String name, int at) {
    final isNow = at == now;
    final isDone = at < now;
    Widget half({required bool isShown}) => Expanded(
      child: Container(
        height: _line,
        color: isShown ? const Color(0x40FFFFFF) : null,
      ),
    );
    return Column(
      spacing: Space.x6,
      children: [
        Row(
          children: [
            half(isShown: at > 0),
            Container(
              width: _dot,
              height: _dot,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone
                    ? GameColors.gold
                    : isNow
                    ? GameColors.onFelt
                    : const Color(0x59000000),
                border: Border.all(
                  color: isDone || isNow
                      ? GameColors.gold
                      : const Color(0x66FFFFFF),
                  width: _line,
                ),
              ),
              child: isDone
                  ? const CustomPaint(size: Size(9, 7), painter: _TickPainter())
                  : null,
            ),
            half(isShown: at < stages.length - 1),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.x2),
          child: Text(
            name,
            textAlign: TextAlign.center,
            style:
                GameType.body(
                  FontSizes.small,
                  weight: GameFonts.extraBold,
                  height: 1.25,
                ).copyWith(
                  color: isNow
                      ? GameColors.gold
                      : GameColors.onFelt.withValues(alpha: isDone ? 1 : _soft),
                ),
          ),
        ),
      ],
    );
  }
}

/// A row that opens [start] along.
class _FromHere extends StatefulWidget {
  const _FromHere(this.start, {required this.child, super.key});

  final double start;
  final Widget child;

  @override
  State<_FromHere> createState() => _FromHereState();
}

class _FromHereState extends State<_FromHere> {
  late final _scroll = ScrollController(initialScrollOffset: widget.start);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _scroll,
    scrollDirection: Axis.horizontal,
    child: widget.child,
  );
}

class _TickPainter extends CustomPainter {
  const _TickPainter();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(0, size.height * .5)
      ..lineTo(size.width * .36, size.height)
      ..lineTo(size.width, 0),
    Paint()
      ..color = GameColors.goldInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round,
  );

  @override
  bool shouldRepaint(_TickPainter old) => false;
}

/// `.champban`: who won the tournament, on gold.
class ChampionBanner extends StatelessWidget {
  const ChampionBanner({
    required this.kicker,
    required this.name,
    required this.note,
    super.key,
  });

  final String kicker;
  final String name;
  final String note;

  static const _light = Color(0xFFFFF3C4);
  static const _dark = Color(0xFFE0A92C);

  @override
  Widget build(BuildContext context) {
    TextStyle text(double size, FontWeight weight) =>
        GameType.body(size, weight: weight).copyWith(color: GameColors.goldInk);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(Space.x18),
        decoration: BoxDecoration(
          gradient: const RadialGradient(
            center: Alignment.topCenter,
            radius: 1.2,
            colors: [_light, GameColors.gold, _dark],
            stops: [0, .55, 1],
          ),
          borderRadius: BorderRadius.circular(Radii.card),
          boxShadow: Shadows.card,
        ),
        child: Column(
          children: [
            const CustomPaint(size: Size(104, 74), painter: CrownPainter()),
            Text(
              kicker.toUpperCase(),
              semanticsLabel: kicker,
              style: text(
                FontSizes.label,
                GameFonts.black,
              ).copyWith(letterSpacing: 1),
            ),
            Text(
              name,
              textAlign: TextAlign.center,
              style: GameType.display(
                36,
                letterSpacing: 0,
              ).copyWith(color: GameColors.goldInk),
            ),
            const SizedBox(height: Space.x6),
            Text(
              note,
              textAlign: TextAlign.center,
              style: text(FontSizes.base, GameFonts.extraBold),
            ),
          ],
        ),
      ),
    );
  }
}
