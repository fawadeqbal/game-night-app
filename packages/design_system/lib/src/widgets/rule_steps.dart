import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/die_face.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// One rule of a game: what it looks like beside what it means.
class RuleStep extends StatelessWidget {
  const RuleStep({
    required this.picture,
    required this.title,
    required this.text,
    super.key,
  });

  /// Small enough for [pictureSize], or it is made smaller. It says nothing
  /// that [title] and [text] don't.
  final Widget picture;
  final String title;
  final String text;

  static const pictureSize = Size(76, 64);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.x12,
        children: [
          ExcludeSemantics(
            child: Container(
              width: pictureSize.width,
              height: pictureSize.height,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(Space.x6),
              decoration: BoxDecoration(
                color: c.felt,
                borderRadius: BorderRadius.circular(Radii.input),
              ),
              child: IconTheme.merge(
                data: const IconThemeData(color: GameColors.onFelt, size: 34),
                child: FittedBox(fit: BoxFit.scaleDown, child: picture),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.x2,
              children: [
                Text(
                  title,
                  style: GameType.body(
                    FontSizes.base,
                    weight: GameFonts.black,
                  ).copyWith(color: c.ink),
                ),
                Text(
                  text,
                  style: GameType.body(FontSizes.body).copyWith(color: c.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Throws of the dice, for a [RuleStep]: side by side. Sixes are lit.
class RuleDice extends StatelessWidget {
  const RuleDice(this.throws, {this.isCancelled = false, super.key});

  final List<List<int>> throws;

  /// Crossed out: it came to nothing.
  final bool isCancelled;

  static const _large = 28.0;
  static const _small = 19.0;

  @override
  Widget build(BuildContext context) {
    final isAlone = throws.length == 1;
    final dice = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x4,
      children: [
        for (final thrown in throws)
          Flex(
            direction: isAlone ? Axis.horizontal : Axis.vertical,
            mainAxisSize: MainAxisSize.min,
            spacing: Space.x4,
            children: [
              for (final value in thrown)
                DieFace(
                  value: value,
                  size: isAlone ? _large : _small,
                  lucky: value == 6,
                ),
            ],
          ),
      ],
    );
    return isCancelled
        ? CustomPaint(foregroundPainter: const _Cross(), child: dice)
        : dice;
  }
}

class _Cross extends CustomPainter {
  const _Cross();

  static const _edge = Color(0xFFFFFFFF);
  static const _ink = Color(0xFFD32F3D);

  @override
  void paint(Canvas canvas, Size size) {
    for (final (color, width) in const [(_edge, 7.0), (_ink, 4.0)]) {
      canvas.drawLine(
        Offset(0, size.height),
        Offset(size.width, 0),
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_Cross oldDelegate) => false;
}

/// `.clipsteps`: what to do, in order, each with a note on how.
class NumberedSteps extends StatelessWidget {
  const NumberedSteps(this.steps, {super.key});

  final List<(String, String)> steps;

  static const double _numberWidth = 18;

  @override
  Widget build(BuildContext context) {
    final style = GameType.body(
      FontSizes.base,
      height: 1.4,
    ).copyWith(color: GameColors.of(context).ink);
    const strong = TextStyle(fontWeight: GameFonts.extraBold);
    return Column(
      spacing: Space.x10,
      children: [
        for (final (at, (title, note)) in steps.indexed)
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.x4,
              children: [
                SizedBox(
                  width: _numberWidth,
                  child: Text(
                    '${at + 1}.',
                    textAlign: TextAlign.end,
                    style: style,
                  ),
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '$title\n', style: strong),
                        TextSpan(text: note),
                      ],
                    ),
                    style: style,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// `.steps`: how something works, in order, each step with a big number.
class GuideSteps extends StatelessWidget {
  const GuideSteps(this.steps, {super.key});

  /// A title and a note each.
  final List<(String, String)> steps;

  static const double _box = 40;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Column(
      spacing: Space.x10,
      children: [
        for (final (at, (title, note)) in steps.indexed)
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.x12,
              children: [
                Container(
                  width: _box,
                  height: _box,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: GameColors.gold,
                    borderRadius: BorderRadius.circular(Radii.chip),
                  ),
                  child: Text(
                    '${at + 1}',
                    textScaler: TextScaler.noScaling,
                    style: GameType.display(
                      FontSizes.h3,
                      letterSpacing: 0,
                    ).copyWith(color: GameColors.goldInk),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: Space.x2,
                    children: [
                      Text(
                        title,
                        style: GameType.body(
                          FontSizes.base,
                          weight: GameFonts.bold,
                        ).copyWith(color: c.ink),
                      ),
                      Text(
                        note,
                        style: GameType.body(FontSizes.bodyL)
                            .copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
